# Contributing

Thanks for helping improve **SQL Server Health Kit**.

## Guidelines

- Scripts must be **read-only** — no `INSERT`, `UPDATE`, `DELETE`, `DROP`, `ALTER` or `CREATE` outside comments/output strings.
- Target **SQL Server 2016+**. If a feature needs a newer build (for example Query Store or `sys.dm_db_log_info`), guard it or document it clearly.
- Keep queries set-based and add a short header comment explaining purpose and required permissions.
- One script per concern, numbered in sequence: `01-...`, `02-...`.
- Update the README table and `CHANGELOG.md` when you add or change a script.

## Pull requests

1. Fork the repository and create a branch.
2. Describe what changed, which SQL Server version you tested on, and the expected output.
3. Open the pull request.

## Reporting issues

Include:
- SQL Server version and edition
- Which script failed
- The error message or unexpected output
- Whether you ran it in `master` or a user database

Do not paste sensitive server names, IPs, credentials or production data.
