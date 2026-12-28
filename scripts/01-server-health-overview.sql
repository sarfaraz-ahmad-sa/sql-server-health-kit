/* ============================================================
   SQL Server Health Kit — 01: Server health overview
   Read-only. Requires VIEW SERVER STATE.
   ============================================================ */
SET NOCOUNT ON;

SELECT
    @@SERVERNAME                                   AS server_name,
    CAST(SERVERPROPERTY('ProductVersion') AS VARCHAR(50)) AS product_version,
    CAST(SERVERPROPERTY('ProductLevel')   AS VARCHAR(50)) AS product_level,
    CAST(SERVERPROPERTY('Edition')        AS VARCHAR(100)) AS edition,
    sqlserver_start_time                           AS sql_server_start_time,
    DATEDIFF(HOUR, sqlserver_start_time, GETDATE()) AS uptime_hours
FROM sys.dm_os_sys_info;

SELECT
    cpu_count,
    scheduler_count,
    physical_memory_kb / 1024 AS physical_memory_mb,
    committed_target_kb / 1024 AS committed_target_mb,
    committed_kb / 1024 AS committed_mb,
    max_workers_count,
    (SELECT COUNT(*) FROM sys.dm_os_schedulers WHERE status = 'VISIBLE ONLINE') AS visible_online_schedulers
FROM sys.dm_os_sys_info;

SELECT
    name,
    state_desc,
    recovery_model_desc,
    compatibility_level,
    is_read_only,
    is_auto_close_on,
    is_auto_shrink_on,
    log_reuse_wait_desc
FROM sys.databases
ORDER BY name;

SELECT
    DB_NAME(database_id) AS database_name,
    COUNT(*) AS vlf_count
FROM sys.dm_db_log_info(DB_ID())
GROUP BY database_id;

SELECT
    session_id,
    login_name,
    status,
    program_name,
    host_name,
    DB_NAME(database_id) AS database_name,
    total_elapsed_time / 1000 AS elapsed_seconds,
    cpu_time / 1000 AS cpu_seconds,
    reads,
    writes,
    blocking_session_id,
    wait_type,
    wait_time / 1000 AS wait_seconds
FROM sys.dm_exec_sessions
WHERE is_user_process = 1
ORDER BY total_elapsed_time DESC;
