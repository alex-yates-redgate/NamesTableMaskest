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

CREATE TABLE #Seed
(
    ClientNumber int NOT NULL,
    FirstName nvarchar(100) NOT NULL,
    MiddleName nvarchar(100) NOT NULL,
    LastName nvarchar(100) NOT NULL,
    CompanyName nvarchar(200) NOT NULL
);

INSERT INTO #Seed (ClientNumber, FirstName, MiddleName, LastName, CompanyName)
VALUES
    (483729, N'Olivia', N'Rose', N'Bennett', N'Blue Oak Consulting'),
    (712604, N'Liam', N'James', N'Parker', N'Northstar Supplies'),
    (295817, N'Emma', N'Grace', N'Collins', N'Willow Creek Design'),
    (864153, N'Noah', N'Alexander', N'Reed', N'Silver Pine Logistics'),
    (138946, N'Ava', N'Marie', N'Foster', N'Harbor Ridge Trading'),
    (557208, N'Elijah', N'Daniel', N'Brooks', N'Meadow Lane Foods'),
    (920471, N'Sophia', N'Jane', N'Hayes', N'Cedar Grove Services'),
    (346582, N'James', N'William', N'Price', N'Bright Horizon Media'),
    (671934, N'Isabella', N'Ruth', N'Ward', N'Riverbend Analytics'),
    (204765, N'Benjamin', N'Lee', N'Powell', N'Golden Field Retail'),
    (795310, N'Mia', N'Claire', N'Long', N'Elm Street Studios'),
    (419826, N'Lucas', N'Henry', N'Perry', N'Granite Peak Systems'),
    (583104, N'Charlotte', N'Louise', N'Hughes', N'Green Valley Partners'),
    (267951, N'Mason', N'Joseph', N'Fisher', N'Coastal Bridge Group'),
    (901638, N'Amelia', N'Kate', N'Simmons', N'Copper Leaf Goods'),
    (654782, N'Logan', N'Charles', N'Butler', N'Summit View Finance'),
    (312495, N'Harper', N'Anne', N'Barnes', N'Westward Travel'),
    (847206, N'Alexander', N'Robert', N'Ross', N'Autumn Hill Produce'),
    (176839, N'Evelyn', N'Pearl', N'Henderson', N'Clearwater Research'),
    (528714, N'Ethan', N'Michael', N'Coleman', N'Juniper Bay Events'),
    (739152, N'Abigail', N'Faith', N'Jenkins', N'Highland Forge'),
    (406983, N'Jacob', N'Thomas', N'Patterson', N'Morning Tide Books'),
    (852467, N'Emily', N'Mae', N'Russell', N'Foxglove Gardens'),
    (193625, N'Michael', N'Edward', N'Griffin', N'Ironwood Manufacturing'),
    (614308, N'Ella', N'Hope', N'Diaz', N'Open Sky Learning'),
    (975241, N'Daniel', N'Andrew', N'Howard', N'Maple Ridge Furniture'),
    (358176, N'Scarlett', N'June', N'Knight', N'Lakeside Textiles'),
    (721849, N'Henry', N'Arthur', N'Wells', N'Beacon Point Marketing'),
    (245903, N'Grace', N'Elizabeth', N'Hart', N'Stonebrook Construction'),
    (896154, N'Jackson', N'George', N'West', N'Wildflower Bakery'),
    (430267, N'Chloe', N'Victoria', N'Porter', N'Prairie Wind Energy'),
    (567891, N'Sebastian', N'Paul', N'Fields', N'Moonstone Creative'),
    (108453, N'Victoria', N'Alice', N'Webb', N'Pinecrest Hardware'),
    (783620, N'Aiden', N'Patrick', N'Ford', N'Blue Heron Shipping'),
    (694175, N'Lily', N'Florence', N'Palmer', N'Rosewood Publishing'),
    (251386, N'Matthew', N'Jude', N'Stone', N'Eastgate Technologies'),
    (937512, N'Aria', N'Nicole', N'Lane', N'Harvest Moon Catering'),
    (468029, N'Samuel', N'David', N'Grant', N'Birchwood Interiors'),
    (815746, N'Zoey', N'Caroline', N'Richards', N'Redwood Office Supply'),
    (326590, N'David', N'Anthony', N'Warren', N'Riverstone Engineering'),
    (572834, N'Nora', N'Paige', N'Black', N'Sunrise Community Markets'),
    (149678, N'Joseph', N'Francis', N'Dunn', N'Cloudberry Software'),
    (688203, N'Hannah', N'Brooke', N'Bryant', N'Windward Marine'),
    (954316, N'Carter', N'Peter', N'Holland', N'Millbrook Ceramics'),
    (287469, N'Layla', N'Joy', N'Spencer', N'Fairview Printing'),
    (503982, N'Owen', N'Richard', N'Fleming', N'Bluebell Photography'),
    (764125, N'Zoe', N'Lauren', N'Miles', N'Northfield Packaging'),
    (391847, N'Wyatt', N'Scott', N'Bishop', N'Greenhill Workshops'),
    (826051, N'Audrey', N'Noelle', N'Graham', N'Starlight Properties'),
    (635794, N'Julian', N'Isaac', N'Fuller', N'Oakfield Distribution');

/*
    Decide which source database(s) each seed person and company appears in.
    'A' = DataMaskDemo_SourceA only, 'B' = DataMaskDemo_SourceB only, 'AB' = both.
    Person and company placement cycle independently, so every combination occurs
    (e.g. person in both sources but company only in SourceB).
*/
SELECT
    ClientNumber,
    FirstName,
    MiddleName,
    LastName,
    CompanyName,
    CASE rn % 3 WHEN 0 THEN 'AB' WHEN 1 THEN 'A' ELSE 'B' END AS PersonIn,
    CASE ((rn - 1) / 3) % 3 WHEN 0 THEN 'AB' WHEN 1 THEN 'A' ELSE 'B' END AS CompanyIn
INTO #Placement
FROM
(
    SELECT *, ROW_NUMBER() OVER (ORDER BY ClientNumber) AS rn
    FROM #Seed
) AS s;

/* ---------- Populate DataMaskDemo_SourceA ---------- */
INSERT INTO DataMaskDemo_SourceA.dbo.Users (ClientNumber, FirstName, LastName)
SELECT ClientNumber, FirstName, LastName
FROM #Placement
WHERE PersonIn IN ('A', 'AB');

-- Companies in SourceA are 'O' clients. Remaining SourceA people with no SourceA company are 'P' clients.
INSERT INTO DataMaskDemo_SourceA.dbo.Clients (ClientNumber, Name_Type, ClientName)
SELECT
    ClientNumber,
    CASE WHEN CompanyIn IN ('A', 'AB') THEN 'O' ELSE 'P' END,
    CASE WHEN CompanyIn IN ('A', 'AB') THEN CompanyName ELSE FirstName + N' ' + LastName END
FROM #Placement
WHERE CompanyIn IN ('A', 'AB')
   OR PersonIn IN ('A', 'AB');

/* ---------- Populate DataMaskDemo_SourceB ---------- */
INSERT INTO DataMaskDemo_SourceB.dbo.Suppliers (ClientNumber, CompanyName)
SELECT ClientNumber, CompanyName
FROM #Placement
WHERE CompanyIn IN ('B', 'AB');

INSERT INTO DataMaskDemo_SourceB.dbo.People (ClientNumber, Name)
SELECT ClientNumber, LEFT(FirstName, 1) + N'. ' + LEFT(MiddleName, 1) + N'. ' + LastName
FROM #Placement
WHERE PersonIn IN ('B', 'AB');

DROP TABLE #Placement;
DROP TABLE #Seed;
GO
