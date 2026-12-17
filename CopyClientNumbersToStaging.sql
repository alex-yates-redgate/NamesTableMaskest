/*
    Copies every ClientNumber from the source databases into DataMaskDemo_Staging.

    Humans    -> dbo.NAMES
        DataMaskDemo_SourceA.dbo.Users
        DataMaskDemo_SourceA.dbo.Clients   (Name_Type = 'P')
        DataMaskDemo_SourceB.dbo.People

    Companies -> dbo.COMPANY
        DataMaskDemo_SourceA.dbo.Clients   (Name_Type = 'O')
        DataMaskDemo_SourceB.dbo.Suppliers

    Safe to re-run: only ClientNumbers not already in staging are inserted,
    so existing masked values are preserved.
*/
USE [DataMaskDemo_Staging];
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;

/* ---------- Humans ---------- */
INSERT INTO dbo.NAMES (ClientNumber)
SELECT src.ClientNumber
FROM
(
    SELECT ClientNumber FROM DataMaskDemo_SourceA.dbo.Users
    UNION
    SELECT ClientNumber FROM DataMaskDemo_SourceA.dbo.Clients WHERE Name_Type = 'P'
    UNION
    SELECT ClientNumber FROM DataMaskDemo_SourceB.dbo.People
) AS src
WHERE NOT EXISTS (SELECT 1 FROM dbo.NAMES AS n WHERE n.ClientNumber = src.ClientNumber);

PRINT CONCAT(@@ROWCOUNT, ' ClientNumber(s) added to dbo.NAMES');

/* ---------- Companies ---------- */
INSERT INTO dbo.COMPANY (ClientNumber)
SELECT src.ClientNumber
FROM
(
    SELECT ClientNumber FROM DataMaskDemo_SourceA.dbo.Clients WHERE Name_Type = 'O'
    UNION
    SELECT ClientNumber FROM DataMaskDemo_SourceB.dbo.Suppliers
) AS src
WHERE NOT EXISTS (SELECT 1 FROM dbo.COMPANY AS c WHERE c.ClientNumber = src.ClientNumber);

PRINT CONCAT(@@ROWCOUNT, ' ClientNumber(s) added to dbo.COMPANY');

COMMIT TRANSACTION;
GO
