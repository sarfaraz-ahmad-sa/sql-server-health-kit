# Interpreting the results

This guide explains what to look for in each script's output. It is a starting point — always confirm findings in your own environment before changing production settings.

## 01 — Server health overview

- **Uptime** — a very recent restart can explain unusual cache, memory or wait behaviour. Check the Windows event log for planned/unplanned restarts.
- **Active sessions** — long `elapsed_seconds` with low CPU can mean a session is waiting on a client, a lock or a network call.
- **Database state** — `ONLINE` is expected. `RECOVERING`, `SUSPECT` or `OFFLINE` needs immediate attention.
- **VLF count** — very high VLF counts (thousands) on a log file can slow recovery and log operations. This check needs SQL Server 2016 SP2+.

## 02 — Backup status

- `hours_since_full_backup` should match your recovery plan (for example under 24 hours for daily full backups).
- For `FULL` recovery model databases, missing `last_log_backup` means point-in-time recovery is not protected.
- `NULL` last backup for a production database is a red flag — confirm whether the database is intentionally excluded.
- This script only checks whether backups happened. It does not restore-test them. A backup you have never restored is unverified.

## 03 — Blocking and locks

- `blocking_session_id = 0` means the session is not blocked; this script only shows blocked sessions.
- Follow `blocking_session_id` up the chain until you reach the head blocker (a session that is not blocked itself).
- `wait_time` is in milliseconds; long waits on `LCK_M_*` waits indicate lock contention.
- `running_statement` shows the specific statement within the batch. Use `full_batch` for context.
- Do not kill sessions blindly. Understand the transaction and the application behaviour first.

## 04 — Slow queries

- `total_cpu_ms` shows total impact; `avg_cpu_ms` shows per-execution cost. A query with high total but low average may simply run very often.
- `avg_logical_reads` is a better tuning target than elapsed time because it is less affected by server load.
- `last_execution_time` tells you whether the query is still relevant.
- Statistics come from the plan cache and reset on restart, plan eviction or memory pressure. For history, enable Query Store (script 11).

## 05 — Missing indexes

- `estimated_improvement_score` is a heuristic from Microsoft's DMV formula, not a guarantee.
- Check whether a similar index already exists. Duplicate or overlapping indexes increase write cost and storage.
- Start with the highest score, test on a copy of production, and compare actual execution plans and read counts.
- `user_seeks` and `user_scans` show how often the suggestion would have been useful.

## 06 — Index fragmentation

- Ignore indexes under ~100 pages; rebuilding tiny indexes usually costs more than it saves.
- Below ~10% fragmentation is generally fine for most workloads.
- 10–30% may benefit from `ALTER INDEX ... REORGANIZE` (or rebuild depending on your maintenance window).
- Above 30% is usually a rebuild candidate. Rebuilds can lock or block; consider `ONLINE = ON` where supported.
- Fragmentation is not always a performance problem, especially on SSD storage. Measure query performance before and after.

## 07 — Database size

- `used_percent` near 100% on a log file with `log_reuse_wait_desc` other than `NOTHING` can indicate an unavailable log truncation path.
- Check `growth` and `growth_type`: percentage growth on large files can cause unpredictable autogrowth events. Fixed MB growth is usually safer.
- `max_size` of `UNLIMITED` on the log file can fill the disk; monitor free disk space separately.

## 08 — Failed jobs

- `run_status = 0` means failed. `message` usually contains the step that failed.
- Check whether the same job failed repeatedly; a single transient failure may be different from a recurring failure.
- Job history is pruned by SQL Agent history limits, so older failures may not appear.

## 09 — Wait statistics

- Wait statistics are cumulative since the last SQL Server restart. Compare them over time or reset baseline deliberately with `DBCC SQLPERF('sys.dm_os_wait_stats', CLEAR)` during a maintenance window.
- High `PAGEIOLATCH_*` waits often point to storage or memory pressure.
- High `CXPACKET` / `CXCONSUMER` can relate to parallelism and sometimes missing indexes or skewed data.
- High `LCK_M_*` waits point to blocking.
- High `RESOURCE_SEMAPHORE` waits point to memory grant pressure.
- Always correlate the top wait with an actual workload problem before tuning.

## 10 — Largest tables

- Large tables are not inherently a problem, but they often deserve extra attention for indexing, partitioning and archival.
- Compare `row_count` with `total_mb` to spot tables with large variable-length columns or fragmentation.

## 11 — Query Store

- Query Store keeps query history across restarts and plan changes, unlike the plan cache.
- Review `avg_duration_ms` and `execution_count` together: a fast query that runs millions of times can dominate CPU.
- Check whether a query has multiple plans with very different average durations — that can indicate parameter sniffing or plan regressions.
