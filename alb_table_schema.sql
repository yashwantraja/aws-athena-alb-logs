-- =============================================================================
-- AWS Athena ALB Access Logs - Partitioned Table Schema
-- =============================================================================
-- Description: Creates an external partitioned table for ALB access logs
-- Benefits: 95%+ cost reduction, 10x faster queries through partition pruning
-- Author: Yashwant Raja
-- Date: 2025
-- =============================================================================

-- Drop existing table (if needed)
-- DROP TABLE IF EXISTS alb_access_logs_part;

-- Create partitioned external table
CREATE EXTERNAL TABLE alb_access_logs_part(
  -- Request metadata
  type string COMMENT 'Type of log entry',
  time string COMMENT 'Timestamp of the request (ISO 8601)',
  elb string COMMENT 'ELB identifier',
  
  -- Client information
  client_ip string COMMENT 'IP address of the requesting client',
  client_port int COMMENT 'Port of the requesting client',
  
  -- Target information
  target_ip string COMMENT 'IP address of the target',
  target_port int COMMENT 'Port of the target',
  
  -- Timing metrics
  request_processing_time double COMMENT 'Time to process the request (seconds)',
  target_processing_time double COMMENT 'Time target took to process (seconds)',
  response_processing_time double COMMENT 'Time to process the response (seconds)',
  
  -- Status codes
  elb_status_code int COMMENT 'HTTP status code from the load balancer',
  target_status_code string COMMENT 'HTTP status code from the target',
  
  -- Data transfer
  received_bytes bigint COMMENT 'Bytes received from client',
  sent_bytes bigint COMMENT 'Bytes sent to client',
  
  -- Request details
  request_verb string COMMENT 'HTTP method (GET, POST, etc.)',
  request_url string COMMENT 'URL path of the request',
  request_proto string COMMENT 'HTTP protocol version',
  user_agent string COMMENT 'User agent string',
  
  -- SSL/TLS information
  ssl_cipher string COMMENT 'SSL cipher used',
  ssl_protocol string COMMENT 'SSL protocol version',
  
  -- Load balancer details
  target_group_arn string COMMENT 'ARN of the target group',
  trace_id string COMMENT 'Unique trace identifier',
  domain_name string COMMENT 'Domain name of the request',
  chosen_cert_arn string COMMENT 'ARN of the chosen SSL certificate',
  matched_rule_priority string COMMENT 'Priority of the matched rule',
  request_creation_time string COMMENT 'Time when request was created',
  actions_executed string COMMENT 'Actions executed by the load balancer',
  redirect_url string COMMENT 'Redirect URL if applicable',
  lambda_error_reason string COMMENT 'Error reason if Lambda invocation failed',
  target_port_list string COMMENT 'List of target ports',
  target_status_code_list string COMMENT 'List of target status codes',
  classification string COMMENT 'Classification of the request',
  classification_reason string COMMENT 'Reason for classification',
  conn_trace_id string COMMENT 'Connection trace identifier'
)
-- Daily partitioning for efficient querying
PARTITIONED BY (
  day string COMMENT 'Partition key in YYYY/MM/DD format')
-- Use RegexSerDe to parse ALB log format
ROW FORMAT SERDE
  'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
  'input.regex'='([^ ]) ([^ ]) ([^ ]) ([^ ]):([0-9]) ([^ ]):- ([-.0-9]) ([-.0-9]) ([-.0-9]) (|[-0-9]) (-|[-0-9]) ([-0-9]) ([-0-9]) \"([^ ]) (.) (- |[^ ])\" \"([^\"])\" ([A-Z0-9-_]+) ([A-Za-z0-9.-]) ([^ ]) \"([^\"])\" \"([^\"])\" \"([^\"])\" ([-.0-9]) ([^ ]) \"([^\"])\" \"([^\"])\" \"([^ ])\" \"([^\\s]+?)\" \"([^\\s]+)\" \"([^ ])\" \"([^ ])\" ?([^ ])? ?( .*)?')
STORED AS INPUTFORMAT
  'org.apache.hadoop.mapred.TextInputFormat'
OUTPUTFORMAT
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
-- S3 location where ALB logs are stored
LOCATION
  's3://YOUR-BUCKET-NAME/AWSLogs/YOUR-ACCOUNT-ID/elasticloadbalancing/YOUR-REGION'
-- Enable partition projection for automatic partition discovery
TBLPROPERTIES (
  'projection.day.format'='yyyy/MM/dd',
  'projection.day.interval'='1',
  'projection.day.interval.unit'='DAYS',
  'projection.day.range'='2020/01/01,NOW',
  'projection.day.type'='date',
  'projection.enabled'='true',
  -- S3 path template for partition locations
  'storage.location.template'='s3://YOUR-BUCKET-NAME/AWSLogs/YOUR-ACCOUNT-ID/elasticloadbalancing/YOUR-REGION/${day}',
  'transient_lastDdlTime'='1760090870'
);

-- =============================================================================
-- NOTES:
-- =============================================================================
-- 1. Partition Projection: Automatically discovers partitions without MSCK REPAIR
-- 2. Regex Pattern: Parses space-delimited ALB log format
-- 3. Location: Update S3 path to match your ALB logs location
-- 4. Cost: Remember to always use 'WHERE day = ...' for cost efficiency
-- =============================================================================
