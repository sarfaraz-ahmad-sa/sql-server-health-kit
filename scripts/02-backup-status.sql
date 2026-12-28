/* ============================================================
   SQL Server Health Kit — 02: Backup status per database
   Read-only. Uses msdb.dbo.backupset.
   ============================================================ */
SET NOCOUNT ON;

WITH last_backup AS (
    SELECT
        database_name,
        type,
        MAX(backup_finish_date) AS last_finish_date,
        COUNT(*) AS backup_count_24h
    FROM msdb.dbo.backupset
    WHERE backup_finish_date >= DATEADD(DAY, -30, GETDATE())
    GROUP BY database_name, type
)
SELECT
    d.name AS database_name,
    d.recovery_model_desc,
    MAX(CASE WHEN b.type = 'D' THEN b.last_finish_date END) AS last_full_backup,
    MAX(CASE WHEN b.type = 'I' THEN b.last_finish_date END) AS last_diff_backup,
    MAX(CASE WHEN b.type = 'L' THEN b.last_finish_date END) AS last_log_backup,
    DATEDIFF(HOUR, MAX(CASE WHEN b.type = 'D' THEN b.last_finish_date END), GETDATE()) AS hours_since_full_backup,
    MAX(CASE WHEN b.type = 'L' THEN b.backup_count_24h END) AS log_backups_last_24h
FROM sys.databases d
LEFT JOIN last_backup b ON b.database_name = d.name
WHERE d.name NOT IN ('tempdb')
GROUP BY d.name, d.recovery_model_desc
ORDER BY hours_since_full_backup DESC;
