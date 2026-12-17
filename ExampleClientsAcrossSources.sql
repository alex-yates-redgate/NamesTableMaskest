/*
    Shows six example clients and how each person and company is represented
    in every table. One row per person / company; NULL means "not in that table".

        SourceA.dbo.Users       FirstName / LastName in separate columns
        SourceA.dbo.Clients     'P' = 'First Last'  |  'O' = company name
        SourceB.dbo.People      'F. M. Surname' (initials + surname)
        SourceB.dbo.Suppliers   company name

    Examples (person placement / company placement):
        483729  Olivia Bennett   person in A+B  | company in A+B
        267951  Mason Fisher     person in A+B  | company in B
        204765  Benjamin Powell  person in A+B  | company in A
        245903  Grace Hart       person in A    | company in B
        295817  Emma Collins     person in B    | company in A+B
        406983  Jacob Patterson  person in B    | company in B

    The staging columns show the ClientNumber if it has been copied to staging
    (run CopyClientNumbersToStaging.sql first).
*/

DECLARE @Examples TABLE (ClientNumber int PRIMARY KEY);

INSERT INTO @Examples (ClientNumber)
VALUES (483729), (267951), (204765), (245903), (295817), (406983);

/* ---------- People: one row per person ---------- */
SELECT
    e.ClientNumber,
    u.FirstName      AS SourceA_Users_FirstName,
    u.LastName       AS SourceA_Users_LastName,
    c.ClientName     AS SourceA_Clients_ClientName_P,
    p.Name           AS SourceB_People_Name
FROM @Examples AS e
LEFT JOIN DataMaskDemo_SourceA.dbo.Users   AS u ON u.ClientNumber = e.ClientNumber
LEFT JOIN DataMaskDemo_SourceA.dbo.Clients AS c ON c.ClientNumber = e.ClientNumber AND c.Name_Type = 'P'
LEFT JOIN DataMaskDemo_SourceB.dbo.People  AS p ON p.ClientNumber = e.ClientNumber
LEFT JOIN DataMaskDemo_Staging.dbo.NAMES   AS n ON n.ClientNumber = e.ClientNumber
ORDER BY e.ClientNumber;

/* ---------- Companies: one row per company ---------- */
SELECT
    e.ClientNumber,
    c.ClientName     AS SourceA_Clients_ClientName_O,
    s.CompanyName    AS SourceB_Suppliers_CompanyName,
    co.ClientNumber  AS Staging_COMPANY_ClientNumber
FROM @Examples AS e
LEFT JOIN DataMaskDemo_SourceA.dbo.Clients   AS c  ON c.ClientNumber = e.ClientNumber AND c.Name_Type = 'O'
LEFT JOIN DataMaskDemo_SourceB.dbo.Suppliers AS s  ON s.ClientNumber = e.ClientNumber
LEFT JOIN DataMaskDemo_Staging.dbo.COMPANY   AS co ON co.ClientNumber = e.ClientNumber
ORDER BY e.ClientNumber;
