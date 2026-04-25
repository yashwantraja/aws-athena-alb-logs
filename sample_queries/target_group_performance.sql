-- =============================================================================
-- Target Group Performance Analysis
-- =============================================================================
-- Purpose: Analyze performance by target group/backend
-- Use Case: Load balancing optimization, backend health monitoring
-- =============================================================================

-- Target Group Response Time Summary
SELECT 
  target_group_arn,
  COUNT(*) as total_requests,
  ROUND(AVG(target_processing_time), 3) as avg_response_time,
  ROUND(APPROX_PERCENTILE(target_processing_time, 0.95), 3) as p95_response_time,
  ROUND(APPROX_PERCENTILE(target_processing_time, 0.99), 3) as p99_response_time,
  SUM(CASE WHEN elb_status_code >= 500 THEN 1 ELSE 0 END) as error_count,
  ROUND(100.0 * SUM(CASE WHEN elb_status_code >= 500 THEN 1 ELSE 0 END) / COUNT(*), 2) as error_rate_pct
FROM alb_access_logs_part
WHERE day BETWEEN '2025/05/01' AND '2025/05/14'
GROUP BY target_group_arn
ORDER BY avg_response_time DESC;

-- =============================================================================

-- Hourly Performance Trends by Target Group
SELECT 
  date_trunc('hour', parse_datetime(time,'yyyy-MM-dd''T''HH:mm:ss.SSSSSS''Z')) as hour,
  target_group_arn,
  COUNT(*) as requests,
  ROUND(AVG(target_processing_time), 3) as avg_response_time,
  SUM(sent_bytes) / 1024 / 1024 as mb_sent
FROM alb_access_logs_part
WHERE day = '2025/05/14'
GROUP BY 1, 2
ORDER BY hour DESC, avg_response_time DESC;

-- =============================================================================
