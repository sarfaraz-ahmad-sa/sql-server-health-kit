/* ============================================================
   SQL Server Health Kit — 05: Missing index suggestions
   Read-only. Suggestions only — review before creating indexes.
   ============================================================ */
SET NOCOUNT ON;

SELECT TOP (25)
    ROUND(gs.avg_total_user_cost * gs.avg_user_impact * (gs.user_seeks + gs.user_scans), 0) AS estimated_improvement_score,
    gs.user_seeks,
    gs.user_scans,
    gs.avg_user_impact AS avg_impact_percent,
    DB_NAME(mid.database_id) AS database_name,
    OBJECT_SCHEMA_NAME(mid.object_id, mid.database_id) AS schema_name,
    OBJECT_NAME(mid.object_id, mid.database_id) AS table_name,
    mid.equality_columns,
    mid.inequality_columns,
    mid.included_columns,
    'CREATE INDEX IX_' +
        REPLACE(OBJECT_NAME(mid.object_id, mid.database_id), ' ', '_') +
        '_' + CAST(gs.group_handle AS VARCHAR(20)) +
        ' ON ' + QUOTENAME(OBJECT_SCHEMA_NAME(mid.object_id, mid.database_id)) + '.' + QUOTENAME(OBJECT_NAME(mid.object_id, mid.database_id)) +
        ' (' + ISNULL(mid.equality_columns, '') +
        CASE WHEN mid.equality_columns IS NOT NULL AND mid.inequality_columns IS NOT NULL THEN ', ' ELSE '' END +
        ISNULL(mid.inequality_columns, '') + ')' +
        ISNULL(' INCLUDE (' + mid.included_columns + ')', '') AS suggested_statement
FROM sys.dm_db_missing_index_group_stats gs
JOIN sys.dm_db_missing_index_groups g ON g.index_group_handle = gs.group_handle
JOIN sys.dm_db_missing_index_details mid ON mid.index_handle = g.index_handle
WHERE mid.database_id = DB_ID()
ORDER BY estimated_improvement_score DESC;
