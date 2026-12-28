# Changelog

All notable changes to SQL Server Health Kit are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-12-28

### Added

- Initial public release with 11 read-only T-SQL health check scripts:
  server overview, backup status, blocking and locks, slow queries, missing indexes,
  index fragmentation, database size, failed jobs, wait statistics, largest tables,
  and Query Store top queries.
- Results interpretation guide (`docs/interpreting-results.md`).
- README with permissions table, daily routine, safety notes and scheduling examples.
- MIT license and contributing guide.
