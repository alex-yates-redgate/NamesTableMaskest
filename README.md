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

## Files

| File | What it does |
|---|---|
| [`CreateDatabases.sql`](CreateDatabases.sql) | Drops and recreates the three databases, then loads the sample data |
| [`ExampleClientsAcrossSources.sql`](ExampleClientsAcrossSources.sql) | Shows how six example clients look in every source table |
| [`CopyClientNumbersToStaging.sql`](CopyClientNumbersToStaging.sql) | Copies every `ClientNumber` from the source databases into staging |
| [`ComplicatedSyncDemo.DMSMaskSet`](ComplicatedSyncDemo.DMSMaskSet) | The Data Masker mask set that generates the masked names and syncs them back |
| [`Run-MaskSet.ps1`](Run-MaskSet.ps1) | Runs the mask set with the Data Masker command line |

## Prerequisites

You need a Windows demo machine with:

- **SQL Server** running as the default instance on the same machine, so you can connect to `localhost`. The mask set connects to `(local)`, so a named instance or a remote server won't work without changing the mask set.
- **A Windows login with `sysadmin` rights** on that instance, or at least permission to create and drop databases. Every script and the mask set use Windows authentication.
- **Data Masker for SQL Server 7**, installed and licensed. The script expects it in `C:\Program Files\Red Gate\Data Masker for SQL Server 7`.
- **sqlcmd**, to run the SQL scripts from PowerShell. It comes with SQL Server and SQL Server Management Studio (SSMS). You can also open and run the scripts in SSMS instead.
- **PowerShell**: Windows PowerShell 5.1 or PowerShell 7.

> **Warning:** The demo drops and recreates `DataMaskDemo_Staging`, `DataMaskDemo_SourceA` and `DataMaskDemo_SourceB`. Any existing data in them is permanently deleted. Only run it on a demo machine.

## Run the demo end to end

Open PowerShell in the repo folder and run the steps in order. The sqlcmd commands connect with Windows authentication (`-E`) and trust the server's certificate (`-C`), which a local instance with its default self-signed certificate needs. `-b` makes sqlcmd stop and return an error if a script fails.

### 1. Check SQL Server is running

```powershell
Get-Service MSSQLSERVER
sqlcmd -S localhost -E -C -Q "SELECT @@SERVERNAME, @@VERSION"
```

If the service is stopped, start it with `Start-Service MSSQLSERVER` from an elevated PowerShell window.

### 2. Build the databases

```powershell
sqlcmd -S localhost -E -C -b -i CreateDatabases.sql
```

This creates all three databases and loads 100 sample clients (50 people and 50 companies) into the source databases. The staging tables start empty.

### 3. Review the current data

```powershell
sqlcmd -S localhost -E -C -b -W -s "|" -i ExampleClientsAcrossSources.sql
```

This returns two result sets for six example clients (three people and three companies): one row per person and one row per company, with a column for how each is represented in each source table. `NULL` means the client isn't in that table. Keep this output to compare after masking. For example:

```text
ClientNumber|SourceA_Users_FirstName|SourceA_Users_LastName|SourceA_Clients_ClientName_P|SourceB_People_Name
149678|Joseph|Dunn|Joseph Dunn|J. F. Dunn
```

### 4. Copy the client numbers to staging

```powershell
sqlcmd -S localhost -E -C -b -i CopyClientNumbersToStaging.sql
```

This copies every `ClientNumber` from the source databases into staging:

- **People** go to `dbo.NAMES`. They come from `Users`, from `Clients` where `Name_Type = 'P'`, and from `People`.
- **Companies** go to `dbo.COMPANY`. They come from `Clients` where `Name_Type = 'O'`, and from `Suppliers`.

You should see `50 ClientNumber(s) added to dbo.NAMES` and `50 ClientNumber(s) added to dbo.COMPANY`. You can run it more than once: it only adds client numbers that aren't already in staging, and it leaves existing masked values alone.

### 5. Run the mask set

```powershell
.\Run-MaskSet.ps1
```

The mask set does two things:

1. **Generates the data:** it fills the `Masked_*` columns in staging so each client gets one consistent fake identity in every format.
2. **Syncs it back:** table-to-table sync rules, joined on `ClientNumber`, copy each format to the source table that uses it.

The script writes a parameter file for `DataMaskerCmdLine.exe`, runs the mask set and takes a few seconds. When it works, it ends with `Mask set completed successfully.` and `CmdLineMain: Ending Exit Code=0`.

Logs and reports go to an `output` folder next to the script, which git ignores:

- `output\Logs` holds the full run log.
- `output\Reports` holds the rule statistics and table statistics reports. All 16 rules should show `Complete`.

If Data Masker returns a non-zero exit code, the script lists the errors from the log and throws an error, so you can also use it in a pipeline. If Data Masker is installed somewhere else, use `-DataMaskerDir`. Run `Get-Help .\Run-MaskSet.ps1 -Detailed` for the other options.

You can also open `ComplicatedSyncDemo.DMSMaskSet` in the Data Masker app and run it from there.

### 6. Check the masked data

Run the same query as step 3:

```powershell
sqlcmd -S localhost -E -C -b -W -s "|" -i ExampleClientsAcrossSources.sql
```

Every name has changed, and each client has one consistent identity in every format and in both source databases. The fake names are random, so yours will differ from this example:

```text
ClientNumber|SourceA_Users_FirstName|SourceA_Users_LastName|SourceA_Clients_ClientName_P|SourceB_People_Name
149678|Bertrand|Serrano|Bertrand Serrano|B. M. Serrano
```

## Run it again

To reset the demo, start again from step 2. `CreateDatabases.sql` puts back the original data and empties staging.

If you run the mask set again without resetting, staging gets new fake names and the sync rules copy them over the names that were masked last time.

## Troubleshooting

| Problem | What to do |
|---|---|
| sqlcmd says `Could not open a connection to SQL Server` | SQL Server isn't running or isn't the default instance. Check step 1. |
| sqlcmd says the certificate chain isn't trusted | Add `-C` to the sqlcmd command. Older versions of sqlcmd don't need it. |
| `Can't find DataMaskerCmdLine.exe` | Pass your install folder with `-DataMaskerDir`. |
| PowerShell won't run the script because running scripts is disabled | Run `powershell -ExecutionPolicy Bypass -File .\Run-MaskSet.ps1`, or if you downloaded the repo as a zip file, run `Unblock-File .\Run-MaskSet.ps1` first. |
| The mask set fails with exit code 200 | Look at the errors the script lists, or the log in `output\Logs`. A connection error usually means SQL Server isn't running on `localhost`, or the databases don't exist yet. |
