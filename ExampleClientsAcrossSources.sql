/*
    Shows example clients and how each person and company is represented
    in every table. One row per person / company; NULL means "not in that table".

    A ClientNumber identifies exactly one client: either a person or a company.

        SourceA.dbo.Users       FirstName / LastName in separate columns
        SourceA.dbo.Clients     'P' = 'First Last'  |  'O' = company name
        SourceB.dbo.People      'F. M. Surname' (initials + surname)
        SourceB.dbo.Suppliers   company name

    Example people:
        108453  Victoria Webb          SourceA only
        138946  Ava Foster             SourceB only
        149678  Joseph Dunn            SourceA and SourceB

    Example companies:
        106814  Harvest Moon Catering  SourceA only
        126225  Willow Creek Design    SourceB only
        127824  Ironwood Manufacturing SourceA and SourceB

    The staging column shows the ClientNumber if it has been copied to staging
    (run CopyClientNumbersToStaging.sql first).
*/

DECLARE @ExamplePeople TABLE (ClientNumber int PRIMARY KEY);
DECLARE @ExampleCompanies TABLE (ClientNumber int PRIMARY KEY);

INSERT INTO @ExamplePeople (ClientNumber)
VALUES (108453), (138946), (149678);

INSERT INTO @ExampleCompanies (ClientNumber)
VALUES (106814), (126225), (127824);

/* ---------- People: one row per person ---------- */
SELECT
    e.ClientNumber,
    u.FirstName      AS SourceA_Users_FirstName,
    u.LastName       AS SourceA_Users_LastName,
    c.ClientName     AS SourceA_Clients_ClientName_P,
    p.Name           AS SourceB_People_Name
FROM @ExamplePeople AS e
LEFT JOIN DataMaskDemo_SourceA.dbo.Users   AS u ON u.ClientNumber = e.ClientNumber
LEFT JOIN DataMaskDemo_SourceA.dbo.Clients AS c ON c.ClientNumber = e.ClientNumber AND c.Name_Type = 'P'
LEFT JOIN DataMaskDemo_SourceB.dbo.People  AS p ON p.ClientNumber = e.ClientNumber
LEFT JOIN DataMaskDemo_Staging.dbo.NAMES   AS n ON n.ClientNumber = e.ClientNumber
ORDER BY e.ClientNumber;

/* ---------- Companies: one row per company ---------- */
SELECT
    e.ClientNumber,
    c.ClientName     AS SourceA_Clients_ClientName_O,
    s.CompanyName    AS SourceB_Suppliers_CompanyName
FROM @ExampleCompanies AS e
LEFT JOIN DataMaskDemo_SourceA.dbo.Clients   AS c  ON c.ClientNumber = e.ClientNumber AND c.Name_Type = 'O'
LEFT JOIN DataMaskDemo_SourceB.dbo.Suppliers AS s  ON s.ClientNumber = e.ClientNumber
LEFT JOIN DataMaskDemo_Staging.dbo.COMPANY   AS co ON co.ClientNumber = e.ClientNumber
ORDER BY e.ClientNumber;
