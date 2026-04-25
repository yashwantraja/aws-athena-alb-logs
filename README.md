# 📊 AWS Athena ALB Logs Optimization

[![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazon-aws&logoColor=white)](https://aws.amazon.com)
[![Athena](https://img.shields.io/badge/Athena-FF9900?style=for-the-badge&logo=amazon-aws&logoColor=white)](https://aws.amazon.com/athena)
[![S3](https://img.shields.io/badge/S3-569A31?style=for-the-badge&logo=amazon-aws&logoColor=white)](https://aws.amazon.com/s3)

**Optimizing ALB Access Log Analysis with Partitioned Tables in AWS Athena**

A production-ready solution for analyzing Application Load Balancer access logs efficiently, reducing costs by 95%+ and improving query performance dramatically.

![Performance](https://img.shields.io/badge/Performance-10x%20Faster-brightgreen?style=for-the-badge)
![Cost Savings](https://img.shields.io/badge/Cost%20Savings-95%25%2B-blue?style=for-the-badge)
![Data Size](https://img.shields.io/badge/Data%20Size-195%20GB-orange?style=for-the-badge)

---

## 🎯 Problem Statement

Analyzing **195 GB** of ALB access logs without partitioning resulted in:
- ❌ **High query costs** - Scanning entire dataset for every query
- ❌ **Slow performance** - 10+ minutes for time-range queries
- ❌ **Inefficient debugging** - Full table scans for root cause analysis
- ❌ **Scalability issues** - Growing data volume = increasing costs

## 💡 Solution: Partitioned External Tables

Implemented **daily partitioning** with S3 projection to enable:
- ✅ **Targeted queries** - Scan only relevant days
- ✅ **10x faster** query performance
- ✅ **95%+ cost reduction** - Pay only for data scanned
- ✅ **Scalable architecture** - Handles growing log volumes

---

## 📊 Performance & Cost Impact

| Metric | Before | After | Improvement |
|--------|--------|-------|-------------|
| **Query Time** | 10-15 min | 30-60 sec | **10-20x faster** |
| **Data Scanned** | 195 GB | ~2-5 GB | **95-98% reduction** |
| **Query Cost** | $0.95/query | $0.02/query | **95% savings** |
| **Daily Cost** | $50-100 | $2-5 | **95% reduction** |

---

## 🏗️ Architecture

```
┌─────────────────┐     ┌──────────────┐     ┌─────────────────┐
│   ALB Logs      │────▶│    S3        │────▶│  Athena Table   │
│  (Generated)    │     │ (Partitioned)│     │ (Daily Partitions)│
└─────────────────┘     └──────────────┘     └─────────────────┘
                                                      │
                                                      ▼
                                              ┌──────────────┐
                                              │   Queries    │
                                              │  (Filtered   │
                                              │   by Day)    │
                                              └──────────────┘
```

### Partition Strategy
```
s3://bucket/AWSLogs/account-id/elasticloadbalancing/region/
├── 2025/05/14/          ← Daily partition
├── 2025/05/15/
├── 2025/05/16/
└── ...
```

---

## 🛠️ Implementation

### 1. Create Partitioned Table

```sql
CREATE EXTERNAL TABLE alb_access_logs_part(
  type string,
  time string,
  elb string,
  client_ip string,
  client_port int,
  target_ip string,
  target_port int,
  request_processing_time double,
  target_processing_time double,
  response_processing_time double,
  elb_status_code int,
  target_status_code string,
  received_bytes bigint,
  sent_bytes bigint,
  request_verb string,
  request_url string,
  request_proto string,
  user_agent string,
  ssl_cipher string,
  ssl_protocol string,
  target_group_arn string,
  trace_id string,
  domain_name string,
  chosen_cert_arn string,
  matched_rule_priority string,
  request_creation_time string,
  actions_executed string,
  redirect_url string,
  lambda_error_reason string,
  target_port_list string,
  target_status_code_list string,
  classification string,
  classification_reason string,
  conn_trace_id string)
PARTITIONED BY (
  day string)
ROW FORMAT SERDE
  'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
  'input.regex'='([^ ]) ([^ ]) ([^ ]) ([^ ]):([0-9]) ([^ ]):- ([-.0-9]) ([-.0-9]) ([-.0-9]) (|[-0-9]) (-|[-0-9]) ([-0-9]) ([-0-9]) \"([^ ]) (.) (- |[^ ])\" \"([^\"])\" ([A-Z0-9-_]+) ([A-Za-z0-9.-]) ([^ ]) \"([^\"])\" \"([^\"])\" \"([^\"])\" ([-.0-9]) ([^ ]) \"([^\"])\" \"([^\"])\" \"([^ ])\" \"([^\\s]+?)\" \"([^\\s]+)\" \"([^ ])\" \"([^ ])\" ?([^ ])? ?( .*)?')
STORED AS INPUTFORMAT
  'org.apache.hadoop.mapred.TextInputFormat'
OUTPUTFORMAT
  'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION
  's3://YOUR-BUCKET-NAME/AWSLogs/YOUR-ACCOUNT-ID/elasticloadbalancing/YOUR-REGION'
TBLPROPERTIES (
  'projection.day.format'='yyyy/MM/dd',
  'projection.day.interval'='1',
  'projection.day.interval.unit'='DAYS',
  'projection.day.range'='2020/01/01,NOW',
  'projection.day.type'='date',
  'projection.enabled'='true',
  'storage.location.template'='s3://YOUR-BUCKET-NAME/AWSLogs/YOUR-ACCOUNT-ID/elasticloadbalancing/YOUR-REGION/${day}',
  'transient_lastDdlTime'='1760090870');
```

### 2. Sample Optimized Query

```sql
-- Query specific 3-hour window on specific day
SELECT *
FROM alb_access_logs_part
WHERE day = '2025/05/14'
  AND parse_datetime(time,'yyyy-MM-dd''T''HH:mm:ss.SSSSSS''Z')
      BETWEEN parse_datetime('2025-05-14-11:00:00','yyyy-MM-dd-HH:mm:ss')
      AND parse_datetime('2025-05-14-14:00:00','yyyy-MM-dd-HH:mm:ss')
  AND target_group_arn = 'arn:aws:elasticloadbalancing:YOUR-REGION:YOUR-ACCOUNT-ID:targetgroup/YOUR-TARGET-GROUP-NAME/YOUR-TARGET-GROUP-ID';
```

---

## 📈 Key Benefits

### 🚀 Performance
- **Partition pruning** - Only scans relevant partitions
- **Time-range filtering** - Efficient date-based queries
- **Targeted analysis** - Filter by target groups, paths, status codes

### 💰 Cost Optimization
- **Pay-per-scan pricing** - Athena charges by data scanned
- **Reduced scan size** - From 195 GB to ~2-5 GB per query
- **Scalable costs** - Linear scaling with query complexity, not data volume

### 🔍 Operational Excellence
- **Faster debugging** - Root cause analysis in seconds
- **Real-time insights** - Quick responses for operational issues
- **Audit compliance** - Efficient historical log queries

---

## 📁 Project Structure

```
aws-athena-alb-logs/
├── 📄 README.md                    # This file
├── 📄 alb_table_schema.sql         # Complete table definition
├── 📄 sample_queries/            # Optimized query examples
│   ├── time_range_analysis.sql
│   ├── error_rate_analysis.sql
│   ├── target_group_performance.sql
│   └── top_requests.sql
├── 📄 performance_comparison.md  # Before/after metrics
└── 📄 architecture_diagram.png     # Visual architecture
```

---

## 🎯 Use Cases

### 1. **Incident Response**
```sql
-- Find all 5xx errors in last hour
SELECT time, request_url, elb_status_code, target_status_code
FROM alb_access_logs_part
WHERE day = date_format(current_date, '%Y/%m/%d')
  AND parse_datetime(time,'yyyy-MM-dd''T''HH:mm:ss.SSSSSS''Z') > current_timestamp - interval '1' hour
  AND elb_status_code >= 500;
```

### 2. **Performance Analysis**
```sql
-- Average response time by target group
SELECT 
  target_group_arn,
  AVG(target_processing_time) as avg_response_time,
  COUNT(*) as request_count
FROM alb_access_logs_part
WHERE day BETWEEN '2025/05/01' AND '2025/05/14'
GROUP BY target_group_arn
ORDER BY avg_response_time DESC;
```

### 3. **Traffic Patterns**
```sql
-- Hourly request volume
SELECT 
  date_trunc('hour', parse_datetime(time,'yyyy-MM-dd''T''HH:mm:ss.SSSSSS''Z')) as hour,
  COUNT(*) as requests
FROM alb_access_logs_part
WHERE day = '2025/05/14'
GROUP BY 1
ORDER BY 1;
```

---

## 🛡️ Best Practices

### Query Optimization
1. **Always use partition filter** - `WHERE day = 'YYYY/MM/DD'`
2. **Use time-range filters** - Combine with partition for precision
3. **Limit columns** - Select only needed columns
4. **Use approximate functions** - `approx_distinct()` vs `COUNT(DISTINCT)`

### Cost Management
1. **Preview queries** - Use `LIMIT 10` to test
2. **Monitor scan size** - Check Query Editor for data scanned
3. **Use Workgroups** - Set limits per workgroup
4. **Regular review** - Analyze query patterns monthly

---

## 🔧 Prerequisites

- AWS Account with Athena access
- ALB access logs stored in S3
- IAM permissions for Athena and S3
- Basic SQL knowledge

---

## 📊 Monitoring & Alerts

### CloudWatch Metrics to Track:
- **Athena Processed Bytes** - Monitor query costs
- **Athena Query Duration** - Track performance
- **S3 Request Count** - Monitor partition access patterns

### Cost Alerts:
- Set billing alerts at $10, $50, $100 thresholds
- Use AWS Cost Explorer to track Athena spending

---

## 🤝 Contributing

Contributions are welcome! Feel free to submit:
- Additional query examples
- Performance optimizations
- Cost analysis improvements
- Documentation updates

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👤 Author

**Yashwant Raja**
- GitHub: [@yashwantraja](https://github.com/yashwantraja)
- Project: [aws-athena-alb-logs](https://github.com/yashwantraja/aws-athena-alb-logs)

---

## 🙏 Acknowledgments

- AWS Athena team for partition projection features
- Production team for real-world use case
- AWS documentation and best practices guides

---

⭐ **Star this repository if you find it helpful!**

💡 **Pro Tip**: Combine this with the [K8s Monitoring Dashboard](https://github.com/yashwantraja/k8s-monitoring-dashboard) for complete infrastructure observability!
