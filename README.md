# NamesTableMaskest

A customer needs masked names to be consistent everywhere, but stored in different formats in different databases. This project demonstrates one approach: a staging database that collects every client from multiple sources, generates masked names in all the required formats, and syncs them back to the original databases with table-to-table sync rules.

## Databases

| Database | Tables | How names are stored |
|---|---|---|
| `DataMaskDemo_SourceA` | `dbo.Users` | `FirstName` and `LastName` in separate columns |
| | `dbo.Clients` | `ClientName`, where `Name_Type` is `P` (person, `First Last`) or `O` (organization, company name) |
| `DataMaskDemo_SourceB` | `dbo.People` | `Name` as initials and surname, e.g. `O. R. Bennett` |
| | `dbo.Suppliers` | `CompanyName` |
| `DataMaskDemo_Staging` | `dbo.NAMES` | `ClientNumber` plus a `Masked_*` column for each name format |
| | `dbo.COMPANY` | `ClientNumber` plus `Masked_Company_Name` |

`ClientNumber` uniquely identifies one client, which is either a person or a company, never both. The same `ClientNumber` refers to the same client in every table. Some clients appear in both source databases, and some appear in only one.

## Flow

Run the scripts against SQL Server with a client that supports `GO` batch separators, such as SQL Server Management Studio or sqlcmd.

### 1. Build the databases

Run [`CreateDatabases.sql`](CreateDatabases.sql).

This creates all three databases and loads 100 sample clients (50 people and 50 companies) into the source databases. The staging tables start empty.

> **Warning:** Every run disconnects users from, then drops and recreates, `DataMaskDemo_Staging`, `DataMaskDemo_SourceA` and `DataMaskDemo_SourceB`. Any existing data in them is permanently deleted. The login needs permission to create and drop databases.

### 2. Review the current data

Run [`ExampleClientsAcrossSources.sql`](ExampleClientsAcrossSources.sql).

This returns two result sets for six example clients (three people and three companies): one row per person and one row per company, with a column for how each is represented in each source table. `NULL` means the client isn't in that table. Run it again after masking to compare.

### 3. Copy the client numbers to staging

Run [`CopyClientNumbersToStaging.sql`](CopyClientNumbersToStaging.sql).

This copies every `ClientNumber` from the source databases into staging:

- **People** go to `dbo.NAMES`. They come from `Users`, from `Clients` where `Name_Type = 'P'`, and from `People`.
- **Companies** go to `dbo.COMPANY`. They come from `Clients` where `Name_Type = 'O'`, and from `Suppliers`.

You can run it more than once: it only adds client numbers that aren't already in staging, and it leaves existing masked values alone.

### 4. Run the mask set

Run the mask set against `DataMaskDemo_Staging` and the source databases. It does two things:

1. **Generates the data:** it fills the `Masked_*` columns in staging so each client gets one consistent fake identity in every format.
2. **Syncs it back:** table-to-table sync rules, joined on `ClientNumber`, copy each format to the source table that uses it.

Then rerun step 2 to check that each person and company has been masked consistently across all the source tables.
