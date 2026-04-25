-- =============================================================================
-- Time Range Analysis Query
-- =============================================================================
-- Purpose: Analyze ALB logs for a specific time window
-- Use Case: Incident investigation, debugging specific time periods
-- Performance: Scans ~2-5 GB instead of 195 GB (98% reduction)
-- =============================================================================

SELECT 
  time,
  client_ip,
  request_url,
  request_verb,
  elb_status_code,
  target_status_code,
  target_processing_time,
  user_agent,
  target_group_arn
FROM alb_access_logs_part
-- CRITICAL: Always filter by partition first!
WHERE day = '2025/05/14'
  -- Optional: Add time-range filter for precision
  AND parse_datetime(time,'yyyy-MM-dd''T''HH:mm:ss.SSSSSS''Z')
      BETWEEN parse_datetime('2025-05-14-11:00:00','yyyy-MM-dd-HH:mm:ss')
      AND parse_datetime('2025-05-14-14:00:00','yyyy-MM-dd-HH:mm:ss')
  -- Optional: Filter by target group
  AND target_group_arn = 'arn:aws:elasticloadbalancing:YOUR-REGION:YOUR-ACCOUNT-ID:targetgroup/YOUR-TARGET-GROUP-NAME/YOUR-TARGET-GROUP-ID'
ORDER BY time DESC
LIMIT 1000;

-- =============================================================================
-- COST SAVINGS:
-- Without partition: Scans 195 GB = ~$0.95 per query
-- With partition: Scans ~3 GB = ~$0.015 per query
-- Savings: 98.5% cost reduction!
-- =============================================================================
