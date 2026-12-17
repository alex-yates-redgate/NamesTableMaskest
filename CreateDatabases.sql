USE [master];
GO

IF DB_ID(N'DataMaskDemo_Staging') IS NOT NULL
BEGIN
    ALTER DATABASE [DataMaskDemo_Staging] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [DataMaskDemo_Staging];
END;

IF DB_ID(N'DataMaskDemo_SourceA') IS NOT NULL
BEGIN
    ALTER DATABASE [DataMaskDemo_SourceA] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [DataMaskDemo_SourceA];
END;

IF DB_ID(N'DataMaskDemo_SourceB') IS NOT NULL
BEGIN
    ALTER DATABASE [DataMaskDemo_SourceB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [DataMaskDemo_SourceB];
END;
GO

CREATE DATABASE [DataMaskDemo_Staging];
CREATE DATABASE [DataMaskDemo_SourceA];
CREATE DATABASE [DataMaskDemo_SourceB];
GO

/* ---------- DataMaskDemo_SourceA ---------- */
USE [DataMaskDemo_SourceA];
GO

CREATE TABLE dbo.Users
(
    ClientNumber int NOT NULL,
    FirstName nvarchar(100) NULL,
    LastName nvarchar(100) NULL,
    CONSTRAINT PK_Users PRIMARY KEY CLUSTERED (ClientNumber)
);

-- Name_Type: 'O' = Organization (ClientName is a company), 'P' = Person (ClientName is a human)
CREATE TABLE dbo.Clients
(
    ClientNumber int NOT NULL,
    Name_Type char(1) NOT NULL,
    ClientName nvarchar(300) NULL,
    CONSTRAINT PK_Clients PRIMARY KEY CLUSTERED (ClientNumber),
    CONSTRAINT CK_Clients_Name_Type CHECK (Name_Type IN ('O', 'P'))
);
GO

/* ---------- DataMaskDemo_SourceB ---------- */
USE [DataMaskDemo_SourceB];
GO

CREATE TABLE dbo.Suppliers
(
    ClientNumber int NOT NULL,
    CompanyName nvarchar(200) NULL,
    CONSTRAINT PK_Suppliers PRIMARY KEY CLUSTERED (ClientNumber)
);

-- Name format: first initial, middle initial, surname (e.g. 'O. R. Bennett')
CREATE TABLE dbo.People
(
    ClientNumber int NOT NULL,
    Name nvarchar(200) NULL,
    CONSTRAINT PK_People PRIMARY KEY CLUSTERED (ClientNumber)
);
GO

/* ---------- DataMaskDemo_Staging ---------- */
USE [DataMaskDemo_Staging];
GO

CREATE TABLE dbo.NAMES
(
    ClientNumber int NOT NULL,
    Masked_First_Name nvarchar(100) NULL,
    Masked_Middle_Name nvarchar(100) NULL,
    Masked_Last_Name nvarchar(100) NULL,
    Masked_Title nvarchar(100) NULL,
    Masked_First_Initial nvarchar(10) NULL,
    Masked_Middle_Initial nvarchar(10) NULL,
    Masked_Initials_And_Surname nvarchar(300) NULL,
    Masked_Surname_Initials nvarchar(300) NULL,
    Masked_Surname_FirstName nvarchar(300) NULL,
    Masked_FirstName_MiddleInitial_Surname nvarchar(300) NULL,
    Masked_FirstName_LastName nvarchar(300) NULL,
    CONSTRAINT PK_NAMES PRIMARY KEY CLUSTERED (ClientNumber)
);

CREATE TABLE dbo.COMPANY
(
    ClientNumber int NOT NULL,
    Masked_Company_Name nvarchar(200) NULL,
    CONSTRAINT PK_COMPANY PRIMARY KEY CLUSTERED (ClientNumber)
);

/*
    Business rule: a ClientNumber uniquely identifies ONE client, which is EITHER
    a person OR a company - never both. People and companies therefore have
    separate, non-overlapping ClientNumbers.
*/
CREATE TABLE #SeedPeople
(
    ClientNumber int NOT NULL PRIMARY KEY,
    FirstName nvarchar(100) NOT NULL,
    MiddleName nvarchar(100) NOT NULL,
    LastName nvarchar(100) NOT NULL
);

CREATE TABLE #SeedCompanies
(
    ClientNumber int NOT NULL PRIMARY KEY,
    CompanyName nvarchar(200) NOT NULL
);

INSERT INTO #SeedPeople (ClientNumber, FirstName, MiddleName, LastName)
VALUES
    (483729, N'Olivia', N'Rose', N'Bennett'),
    (712604, N'Liam', N'James', N'Parker'),
    (295817, N'Emma', N'Grace', N'Collins'),
    (864153, N'Noah', N'Alexander', N'Reed'),
    (138946, N'Ava', N'Marie', N'Foster'),
    (557208, N'Elijah', N'Daniel', N'Brooks'),
    (920471, N'Sophia', N'Jane', N'Hayes'),
    (346582, N'James', N'William', N'Price'),
    (671934, N'Isabella', N'Ruth', N'Ward'),
    (204765, N'Benjamin', N'Lee', N'Powell'),
    (795310, N'Mia', N'Claire', N'Long'),
    (419826, N'Lucas', N'Henry', N'Perry'),
    (583104, N'Charlotte', N'Louise', N'Hughes'),
    (267951, N'Mason', N'Joseph', N'Fisher'),
    (901638, N'Amelia', N'Kate', N'Simmons'),
    (654782, N'Logan', N'Charles', N'Butler'),
    (312495, N'Harper', N'Anne', N'Barnes'),
    (847206, N'Alexander', N'Robert', N'Ross'),
    (176839, N'Evelyn', N'Pearl', N'Henderson'),
    (528714, N'Ethan', N'Michael', N'Coleman'),
    (739152, N'Abigail', N'Faith', N'Jenkins'),
    (406983, N'Jacob', N'Thomas', N'Patterson'),
    (852467, N'Emily', N'Mae', N'Russell'),
    (193625, N'Michael', N'Edward', N'Griffin'),
    (614308, N'Ella', N'Hope', N'Diaz'),
    (975241, N'Daniel', N'Andrew', N'Howard'),
    (358176, N'Scarlett', N'June', N'Knight'),
    (721849, N'Henry', N'Arthur', N'Wells'),
    (245903, N'Grace', N'Elizabeth', N'Hart'),
    (896154, N'Jackson', N'George', N'West'),
    (430267, N'Chloe', N'Victoria', N'Porter'),
    (567891, N'Sebastian', N'Paul', N'Fields'),
    (108453, N'Victoria', N'Alice', N'Webb'),
    (783620, N'Aiden', N'Patrick', N'Ford'),
    (694175, N'Lily', N'Florence', N'Palmer'),
    (251386, N'Matthew', N'Jude', N'Stone'),
    (937512, N'Aria', N'Nicole', N'Lane'),
    (468029, N'Samuel', N'David', N'Grant'),
    (815746, N'Zoey', N'Caroline', N'Richards'),
    (326590, N'David', N'Anthony', N'Warren'),
    (572834, N'Nora', N'Paige', N'Black'),
    (149678, N'Joseph', N'Francis', N'Dunn'),
    (688203, N'Hannah', N'Brooke', N'Bryant'),
    (954316, N'Carter', N'Peter', N'Holland'),
    (287469, N'Layla', N'Joy', N'Spencer'),
    (503982, N'Owen', N'Richard', N'Fleming'),
    (764125, N'Zoe', N'Lauren', N'Miles'),
    (391847, N'Wyatt', N'Scott', N'Bishop'),
    (826051, N'Audrey', N'Noelle', N'Graham'),
    (635794, N'Julian', N'Isaac', N'Fuller');

INSERT INTO #SeedCompanies (ClientNumber, CompanyName)
VALUES
    (770487, N'Blue Oak Consulting'),
    (216739, N'Northstar Supplies'),
    (126225, N'Willow Creek Design'),
    (877572, N'Silver Pine Logistics'),
    (388389, N'Harbor Ridge Trading'),
    (356787, N'Meadow Lane Foods'),
    (334053, N'Cedar Grove Services'),
    (246316, N'Bright Horizon Media'),
    (872246, N'Riverbend Analytics'),
    (207473, N'Golden Field Retail'),
    (809570, N'Elm Street Studios'),
    (876646, N'Granite Peak Systems'),
    (671858, N'Green Valley Partners'),
    (191161, N'Coastal Bridge Group'),
    (719176, N'Copper Leaf Goods'),
    (542417, N'Summit View Finance'),
    (133326, N'Westward Travel'),
    (131244, N'Autumn Hill Produce'),
    (198246, N'Clearwater Research'),
    (329258, N'Juniper Bay Events'),
    (343962, N'Highland Forge'),
    (629903, N'Morning Tide Books'),
    (731262, N'Foxglove Gardens'),
    (127824, N'Ironwood Manufacturing'),
    (688508, N'Open Sky Learning'),
    (308496, N'Maple Ridge Furniture'),
    (850800, N'Lakeside Textiles'),
    (781453, N'Beacon Point Marketing'),
    (835392, N'Stonebrook Construction'),
    (671412, N'Wildflower Bakery'),
    (539898, N'Prairie Wind Energy'),
    (331148, N'Moonstone Creative'),
    (571029, N'Pinecrest Hardware'),
    (717889, N'Blue Heron Shipping'),
    (391704, N'Rosewood Publishing'),
    (948749, N'Eastgate Technologies'),
    (106814, N'Harvest Moon Catering'),
    (895667, N'Birchwood Interiors'),
    (944962, N'Redwood Office Supply'),
    (267414, N'Riverstone Engineering'),
    (832052, N'Sunrise Community Markets'),
    (543143, N'Cloudberry Software'),
    (456778, N'Windward Marine'),
    (391369, N'Millbrook Ceramics'),
    (263032, N'Fairview Printing'),
    (325772, N'Bluebell Photography'),
    (900581, N'Northfield Packaging'),
    (452944, N'Greenhill Workshops'),
    (207175, N'Starlight Properties'),
    (197251, N'Oakfield Distribution');

IF EXISTS (SELECT 1 FROM #SeedPeople AS p JOIN #SeedCompanies AS c ON c.ClientNumber = p.ClientNumber)
    THROW 50000, 'Seed data error: a ClientNumber is used by both a person and a company.', 1;

/*
    Decide which source database(s) each client appears in.
    'A' = DataMaskDemo_SourceA only, 'B' = DataMaskDemo_SourceB only, 'AB' = both.
*/
SELECT ClientNumber, FirstName, MiddleName, LastName,
       CASE ROW_NUMBER() OVER (ORDER BY ClientNumber) % 3 WHEN 0 THEN 'AB' WHEN 1 THEN 'A' ELSE 'B' END AS PlacedIn
INTO #PeoplePlacement
FROM #SeedPeople;

SELECT ClientNumber, CompanyName,
       CASE ROW_NUMBER() OVER (ORDER BY ClientNumber) % 3 WHEN 0 THEN 'AB' WHEN 1 THEN 'A' ELSE 'B' END AS PlacedIn
INTO #CompanyPlacement
FROM #SeedCompanies;

/* ---------- Populate DataMaskDemo_SourceA ---------- */
INSERT INTO DataMaskDemo_SourceA.dbo.Users (ClientNumber, FirstName, LastName)
SELECT ClientNumber, FirstName, LastName
FROM #PeoplePlacement
WHERE PlacedIn IN ('A', 'AB');

-- People in SourceA are 'P' clients; companies in SourceA are 'O' clients.
INSERT INTO DataMaskDemo_SourceA.dbo.Clients (ClientNumber, Name_Type, ClientName)
SELECT ClientNumber, 'P', FirstName + N' ' + LastName
FROM #PeoplePlacement
WHERE PlacedIn IN ('A', 'AB')
UNION ALL
SELECT ClientNumber, 'O', CompanyName
FROM #CompanyPlacement
WHERE PlacedIn IN ('A', 'AB');

/* ---------- Populate DataMaskDemo_SourceB ---------- */
INSERT INTO DataMaskDemo_SourceB.dbo.People (ClientNumber, Name)
SELECT ClientNumber, LEFT(FirstName, 1) + N'. ' + LEFT(MiddleName, 1) + N'. ' + LastName
FROM #PeoplePlacement
WHERE PlacedIn IN ('B', 'AB');

INSERT INTO DataMaskDemo_SourceB.dbo.Suppliers (ClientNumber, CompanyName)
SELECT ClientNumber, CompanyName
FROM #CompanyPlacement
WHERE PlacedIn IN ('B', 'AB');

DROP TABLE #PeoplePlacement;
DROP TABLE #CompanyPlacement;
DROP TABLE #SeedPeople;
DROP TABLE #SeedCompanies;
GO
