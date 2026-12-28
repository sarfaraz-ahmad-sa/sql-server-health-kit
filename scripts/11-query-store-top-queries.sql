/* ============================================================
   SQL Server Health Kit — 11: Query Store top resource queries
   Read-only. Requires SQL Server 2016+ with Query Store enabled
   on the current database (ALTER DATABASE ... SET QUERY_STORE = ON).
   Query Store gives you historical query performance, not just
   what is currently cached in memory.
   ============================================================ */
SET NOCOUNT ON;

IF NOT EXISTS (
    SELECT 1 FROM sys.databases
    WHERE database_id = DB_ID() AND is_query_store_on = 1
)
BEGIN
    SELECT DB_NAME() AS database_name,
           'Query Store is not enabled for this database.' AS message;
    RETURN;
END;

SELECT TOP (25)
    qt.query_sql_text AS query_text,
    CAST(rs.avg_duration / 1000.0 AS DECIMAL(12,2)) AS avg_duration_ms,
    CAST(rs.max_duration / 1000.0 AS DECIMAL(12,2)) AS max_duration_ms,
    CAST(rs.avg_cpu_time / 1000.0 AS DECIMAL(12,2)) AS avg_cpu_ms,
    CAST(rs.avg_logical_io_reads AS DECIMAL(12,2)) AS avg_logical_reads,
    rs.count_executions AS execution_count,
    rsi.start_time AS interval_start,
    rsi.end_time AS interval_end
FROM sys.query_store_runtime_stats rs
JOIN sys.query_store_runtime_stats_interval rsi ON rsi.runtime_stats_interval_id = rs.runtime_stats_interval_id
JOIN sys.query_store_plan qp ON qp.plan_id = rs.plan_id
JOIN sys.query_store_query q ON q.query_id = qp.query_id
JOIN sys.query_store_query_text qt ON qt.query_text_id = q.query_text_id
WHERE rs.count_executions > 0
ORDER BY rs.avg_duration DESC;
