/* ============================================================
   SQL Server Health Kit — 07: Database and log file sizes
   Read-only.
   ============================================================ */
SET NOCOUNT ON;

SELECT
    DB_NAME(mf.database_id) AS database_name,
    mf.name AS logical_name,
    mf.type_desc,
    mf.physical_name,
    CAST(mf.size / 128.0 AS DECIMAL(12,2)) AS size_mb,
    CAST(FILEPROPERTY(mf.name, 'SpaceUsed') / 128.0 AS DECIMAL(12,2)) AS used_mb,
    CAST((mf.size - FILEPROPERTY(mf.name, 'SpaceUsed')) / 128.0 AS DECIMAL(12,2)) AS free_mb,
    CAST(FILEPROPERTY(mf.name, 'SpaceUsed') * 100.0 / NULLIF(mf.size, 0) AS DECIMAL(5,2)) AS used_percent,
    CASE mf.max_size WHEN -1 THEN 'UNLIMITED' ELSE CAST(mf.max_size / 128.0 AS VARCHAR(20)) + ' MB' END AS max_size,
    mf.growth,
    CASE mf.is_percent_growth WHEN 1 THEN 'PERCENT' ELSE 'MB' END AS growth_type
FROM sys.master_files mf
ORDER BY DB_NAME(mf.database_id), mf.type_desc, mf.file_id;
