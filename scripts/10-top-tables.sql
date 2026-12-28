/* ============================================================
   SQL Server Health Kit — 10: Largest tables (current DB)
   Read-only.
   ============================================================ */
SET NOCOUNT ON;

SELECT TOP (30)
    s.name AS schema_name,
    t.name AS table_name,
    SUM(p.rows) AS row_count,
    CAST(SUM(a.total_pages) * 8 / 1024.0 AS DECIMAL(12,2)) AS total_mb,
    CAST(SUM(a.used_pages) * 8 / 1024.0 AS DECIMAL(12,2)) AS used_mb,
    CAST(SUM(a.data_pages) * 8 / 1024.0 AS DECIMAL(12,2)) AS data_mb
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.indexes i ON i.object_id = t.object_id
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id = i.index_id
JOIN sys.allocation_units a ON a.container_id = p.partition_id
GROUP BY s.name, t.name
ORDER BY total_mb DESC;
