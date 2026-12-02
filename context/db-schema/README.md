# Database schema (optional)

If your stored procedures and table definitions are **not** in a source repo that you can open in the VS Code workspace, put a scripted-out copy here so Copilot can trace component → stored procedure → table.

How to get it (ask your DBA if you don't have access):
- SQL Server Management Studio: right-click the database → Tasks → Generate Scripts → choose Tables, Stored Procedures, Views, Functions → "One script file per object" → save into this folder.
- Oracle: SQL Developer → Tools → Database Export (DDL only), or DBMS_METADATA.
- Schema only. **Never** include data, connection strings or passwords.

Refresh it when the schema changes, and commit it so the whole team uses the same version.
