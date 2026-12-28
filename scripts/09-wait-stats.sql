/* ============================================================
   SQL Server Health Kit — 09: Server wait statistics
   Read-only. Look for high wait time vs waits count.
   ============================================================ */
SET NOCOUNT ON;

SELECT TOP (25)
    wait_type,
    waiting_tasks_count,
    wait_time_ms,
    max_wait_time_ms,
    signal_wait_time_ms,
    wait_time_ms - signal_wait_time_ms AS resource_wait_time_ms,
    CAST(wait_time_ms * 100.0 / NULLIF(SUM(wait_time_ms) OVER (), 0) AS DECIMAL(5,2)) AS wait_percent
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN (
    'SLEEP_TASK','BROKER_TASK_STOP','BROKER_TO_FLUSH','BROKER_EVENTHANDLER','CLR_AUTO_EVENT',
    'SQLTRACE_BUFFER_FLUSH','SQLTRACE_LOCK','SQLTRACE_INCREMENTAL_FLUSH_SLEEP','WAITFOR',
    'LAZYWRITER_SLEEP','CHECKPOINT_QUEUE','REQUEST_FOR_DEADLOCK_SEARCH','XE_TIMER_EVENT',
    'XE_DISPATCHER_WAIT','XE_DISPATCHER_JOIN','FT_IFTS_SCHEDULER_IDLE_WAIT','BROKER_TRANSMITTER',
    'HADR_FILESTREAM_IOMGR_IOCOMPLETION','DIRTY_PAGE_POLL','QDS_ASYNC_QUEUE','ONDEMAND_TASK_QUEUE',
    'SP_SERVER_DIAGNOSTICS_SLEEP','SLEEP_SYSTEMTASK'
)
AND wait_time_ms > 0
ORDER BY wait_time_ms DESC;
