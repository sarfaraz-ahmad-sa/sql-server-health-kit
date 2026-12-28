/* ============================================================
   SQL Server Health Kit — 08: Recent failed SQL Agent jobs
   Read-only. Requires msdb access.
   ============================================================ */
SET NOCOUNT ON;

SELECT TOP (50)
    j.name AS job_name,
    h.run_date,
    h.run_time,
    h.run_status,
    h.run_duration,
    h.message
FROM msdb.dbo.sysjobs j
JOIN msdb.dbo.sysjobhistory h ON h.job_id = j.job_id
WHERE h.step_id = 0
  AND h.run_status = 0              -- 0 = failed
  AND h.run_date >= CAST(CONVERT(VARCHAR(8), DATEADD(DAY, -7, GETDATE()), 112) AS INT)
ORDER BY h.run_date DESC, h.run_time DESC;
