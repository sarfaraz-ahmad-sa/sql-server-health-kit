# SQL Server Health Kit

**Practical, read-only T-SQL scripts to check the health of a Microsoft SQL Server in minutes.**

[![SQL Server](https://img.shields.io/badge/SQL_Server-2016%2B-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](#)
[![T-SQL](https://img.shields.io/badge/Language-T--SQL-0F172A?style=for-the-badge)](#)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

Built by [Sarfaraz Ahmad](https://github.com/sarfaraz-ahmad-sa) — Team Lead & Full-Stack Developer (PHP · Laravel · SQL Server).

---

## Why this exists

Most SQL Server performance problems are discovered too late: a full backup that stopped running, an index that fragmented for months, or a blocking chain during peak business hours. This kit gives DBAs and developers a **safe, read-only starting point** to check those things every day.

Every script is plain T-SQL that you can read before you run it. No stored procedures are installed, no tables are created, and no data is changed.

## What's included

| # | Script | What it answers |
| :-- | :-- | :-- |
| 01 | [`01-server-health-overview.sql`](scripts/01-server-health-overview.sql) | SQL Server version, uptime, memory, CPU, database states and active sessions |
| 02 | [`02-backup-status.sql`](scripts/02-backup-status.sql) | Last full/diff/log backup per database, and how many hours since the last full backup |
| 03 | [`03-blocking-and-locks.sql`](scripts/03-blocking-and-locks.sql) | Current blocking chains, blocked statements and lock waits |
| 04 | [`04-slow-queries.sql`](scripts/04-slow-queries.sql) | Top expensive cached queries by CPU time with average cost |
| 05 | [`05-missing-indexes.sql`](scripts/05-missing-indexes.sql) | Missing index suggestions with an estimated improvement score |
| 06 | [`06-index-fragmentation.sql`](scripts/06-index-fragmentation.sql) | Index fragmentation with rebuild/reorganize guidance |
| 07 | [`07-database-size.sql`](scripts/07-database-size.sql) | Data/log file sizes, used space, free space and growth settings |
| 08 | [`08-failed-jobs.sql`](scripts/08-failed-jobs.sql) | SQL Agent jobs that failed in the last 7 days |
| 09 | [`09-wait-stats.sql`](scripts/09-wait-stats.sql) | Top server wait types with percentage of total wait time |
| 10 | [`10-top-tables.sql`](scripts/10-top-tables.sql) | Largest tables by rows and disk space |
| 11 | [`11-query-store-top-queries.sql`](scripts/11-query-store-top-queries.sql) | Query Store historical top queries by average duration (SQL Server 2016+, Query Store enabled) |

## Quick start

1. Open **SQL Server Management Studio (SSMS)** or **Azure Data Studio**.
2. Connect to the target SQL Server.
3. Open the script you need and run it — for example `scripts/02-backup-status.sql`.
4. For database-scoped scripts (05, 06, 10), select the database first or run `USE [YourDatabase];` before the script.

Run one script at a time and review the output before acting on recommendations.

## Permissions

| Script | Permission needed |
| :-- | :-- |
| 01, 03, 04, 09 | `VIEW SERVER STATE` (or `sysadmin`) |
| 02, 08 | Read access to `msdb` |
| 05, 06, 10 | `VIEW DATABASE STATE` on the current database |
| 07 | `VIEW ANY DEFINITION` (or `sysadmin`) |

If you are not `sysadmin`, ask your DBA to grant the minimum permission needed.

## Recommended daily routine

| When | Script | Action |
| :-- | :-- | :-- |
| Morning | 02 — Backup status | Confirm every production database has a recent full backup |
| Morning | 08 — Failed jobs | Retry or investigate failed SQL Agent jobs |
| Morning | 07 — Database size | Watch for unexpected growth or nearly full log files |
| During an incident | 03 — Blocking and locks | Find the head blocker and the blocked SQL text |
| Weekly | 04 — Slow queries | Review the top CPU consumers and tune the worst queries |
| Weekly | 05 — Missing indexes | Test suggested indexes in a non-production copy first |
| Weekly | 06 — Index fragmentation | Rebuild/reorganize only indexes above the threshold |
| Weekly | 11 — Query Store | Review historical top queries and plan regressions |
| Monthly | 09 — Wait stats | Identify the dominant wait category before changing anything |

## Safety notes

- **Read-only by design.** These scripts only query DMVs and system catalog views.
- **Missing-index output is a hint, not an instruction.** The suggested `CREATE INDEX` statement is generated from DMV metadata — review column order, duplicates and write overhead before creating anything.
- **Fragmentation thresholds are guidance.** Small indexes (under ~100 pages) usually do not benefit from rebuilds.
- **`sys.dm_db_log_info`** used in script 01 requires SQL Server 2016 SP2 or newer (or Azure SQL Database). If you are on an older build, skip that statement.
- **Performance impact:** scripts 04, 06 and 09 can be heavier on very large or busy servers. Run them outside peak hours when possible.
- **No warranty.** Test in your environment and adapt the scripts to your standards.

## Scheduling options

You can run these scripts manually, or automate the safe ones with SQL Server Agent / Azure Automation:

- Save each script as a `.sql` file in your DBA toolbox.
- Create an Agent job that runs `sqlcmd -S <server> -d <database> -i 02-backup-status.sql -o backup-report.txt`.
- Email the output or store it in a monitoring table.

## Documentation

- [docs/interpreting-results.md](docs/interpreting-results.md) — what to look for in each script's output
- [CHANGELOG.md](CHANGELOG.md) — release history
- [CONTRIBUTING.md](CONTRIBUTING.md) — how to add or improve a script

## Contributing

Suggestions and improvements are welcome:

1. Fork the repository.
2. Add or improve a script, keeping it read-only and compatible with SQL Server 2016+.
3. Open a pull request with a short description of what changed and why.

## License

[MIT](LICENSE) © Sarfaraz Ahmad

## More from Sarfaraz

- [mysql-health-kit](https://github.com/sarfaraz-ahmad-sa/mysql-health-kit) — the same idea for MySQL and MariaDB
- [env-doctor](https://github.com/sarfaraz-ahmad-sa/env-doctor) — read-only PHP CLI that catches Laravel `.env` production mistakes
- [laravel-production-checklist](https://github.com/sarfaraz-ahmad-sa/laravel-production-checklist) — pre-release checklist and deploy guides for Laravel
- [OpenReportOps](https://github.com/sarfaraz-ahmad-sa/OpenReportOps) — open-source reporting analysis toolkit with an MCP server for AI assistants
- [Profile](https://github.com/sarfaraz-ahmad-sa) · [Portfolio](https://sarfaraz-ahmad-sa.github.io/SarfarazAhmad/)
