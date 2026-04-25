-- =============================================================================
-- Error Rate Analysis
-- =============================================================================
-- Purpose: Identify error patterns and problematic endpoints
-- Use Case: Incident response, health monitoring, SLA tracking
-- =============================================================================

-- 5xx Errors in Last Hour (Real-time incident detection)
SELECT 
  date_trunc('minute', parse_datetime(time,'yyyy-MM-dd''T''HH:mm:ss.SSSSSS''Z')) as minute,
  request_url,
  elb_status_code,
  target_status_code,
  COUNT(*) as error_count,
  AVG(target_processing_time) as avg_response_time
FROM alb_access_logs_part
WHERE day = date_format(current_date, '%Y/%m/%d')
  AND parse_datetime(time,'yyyy-MM-dd''T''HH:mm:ss.SSSSSS''Z') > current_timestamp - interval '1' hour
  AND elb_status_code >= 500
GROUP BY 1, 2, 3, 4
ORDER BY error_count DESC;

-- =============================================================================

-- Error Distribution by Status Code
SELECT 
  elb_status_code,
  target_status_code,
  COUNT(*) as count,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) as percentage
FROM alb_access_logs_part
WHERE day = '2025/05/14'
  AND elb_status_code >= 400
GROUP BY elb_status_code, target_status_code
ORDER BY count DESC;

-- =============================================================================

-- Top Error-Prone URLs
SELECT 
  request_url,
  elb_status_code,
  COUNT(*) as error_count,
  COUNT(DISTINCT client_ip) as affected_clients
FROM alb_access_logs_part
WHERE day = '2025/05/14'
  AND elb_status_code >= 500
GROUP BY request_url, elb_status_code
HAVING COUNT(*) > 10
ORDER BY error_count DESC
LIMIT 20;

-- =============================================================================
