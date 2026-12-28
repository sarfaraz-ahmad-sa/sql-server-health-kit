/* ============================================================
   SQL Server Health Kit — 06: Index fragmentation (current DB)
   Read-only. Avoid running on huge databases during peak hours.
   ============================================================ */
SET NOCOUNT ON;

SELECT TOP (50)
    OBJECT_SCHEMA_NAME(ips.object_id) AS schema_name,
    OBJECT_NAME(ips.object_id) AS table_name,
    i.name AS index_name,
    i.type_desc,
    ips.partition_number,
    ips.avg_fragmentation_in_percent,
    ips.page_count AS pages,
    ips.record_count AS rows,
    CASE
        WHEN ips.page_count < 100 THEN 'Too small to matter'
        WHEN ips.avg_fragmentation_in_percent >= 30 THEN 'REBUILD candidate'
        WHEN ips.avg_fragmentation_in_percent >= 10 THEN 'REORGANIZE / REBUILD (review)'
        ELSE 'OK'
    END AS recommendation
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
JOIN sys.indexes i ON i.object_id = ips.object_id AND i.index_id = ips.index_id
WHERE i.type IN (1, 2)             -- clustered / nonclustered rowstore
  AND ips.page_count > 100
  AND i.is_disabled = 0
ORDER BY ips.avg_fragmentation_in_percent DESC;
