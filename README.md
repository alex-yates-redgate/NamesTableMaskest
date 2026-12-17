# NamesTableMaskest
Customer needs names to be consistent, but in different formats in different cases. This project creates a temporary staging table that can be used with table to table sync rules, to import data from multiple sources, and produce different versions of those names, for synchronizing back to the original databases.

Run `DataMaskStaging.sql` against SQL Server using a client that supports `GO` batch separators, such as SQL Server Management Studio or sqlcmd. The script creates `DataMaskStaging` with 50 sample rows in each table; masked columns start as NULL.

**Warning:** Every run disconnects users and drops and recreates `DataMaskStaging`, permanently deleting any existing data in that database. The login must have permission to create and drop databases.
