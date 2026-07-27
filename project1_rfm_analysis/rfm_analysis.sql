-- 创建清洗视图
DROP VIEW IF EXISTS retail_clean;

CREATE VIEW retail_clean AS
SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    Quantity * UnitPrice AS TotalAmount,
    CustomerID,
    Country
FROM online_retail
WHERE LEFT(InvoiceNo, 1) != 'C'      -- 去除取消订单
  AND Quantity > 0                    -- 去除退货
  AND UnitPrice > 0                   -- 去除异常价格
  AND CustomerID IS NOT NULL          -- 去除无用户ID
  AND StockCode != 'POST'             -- 去除邮费
  AND InvoiceDate IS NOT NULL;        -- 去除无日期
  -- 查看清洗后的数据量
SELECT COUNT(*) FROM retail_clean;
--  RFM 分析
WITH rfm_base AS (
    SELECT
        CustomerID,
        DATEDIFF('2011-12-09', MAX(InvoiceDate)) AS recency,
        COUNT(DISTINCT InvoiceNo) AS frequency,
        SUM(TotalAmount) AS monetary
    FROM retail_clean
    GROUP BY CustomerID
),
rfm_score AS (
    SELECT
        CustomerID,
        recency,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency DESC) AS R_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS F_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS M_score
    FROM rfm_base
    WHERE recency IS NOT NULL
),
user_segments AS (
    SELECT
        CustomerID,
        recency,
        frequency,
        monetary,
        R_score,
        F_score,
        M_score,
        CONCAT(R_score, F_score, M_score) AS rfm_cell,
        CASE
            WHEN recency <= 30 THEN '活跃用户'
            WHEN recency <= 60 THEN '沉默用户'
            WHEN recency <= 90 THEN '沉睡用户'
            ELSE '流失用户'
        END AS user_status,
        CASE
            WHEN M_score >= 4 AND recency > 90 THEN '高价值沉睡'      -- 核心目标
            WHEN M_score >= 4 AND recency <= 30 THEN '高价值活跃'
            WHEN M_score >= 4 AND recency <= 90 THEN '高价值沉默'
            WHEN M_score <= 2 AND recency > 90 THEN '低价值流失'
            WHEN M_score <= 2 AND recency <= 30 THEN '低价值活跃'
            ELSE '普通用户'
        END AS action_group
    FROM rfm_score
)
SELECT * FROM user_segments
ORDER BY monetary DESC;
-- RFM 核心指标汇总
WITH rfm_base AS (
    SELECT
        CustomerID,
        DATEDIFF('2011-12-09', MAX(InvoiceDate)) AS recency,
        COUNT(DISTINCT InvoiceNo) AS frequency,
        SUM(TotalAmount) AS monetary
    FROM retail_clean
    GROUP BY CustomerID
),
rfm_score AS (
    SELECT
        CustomerID,
        recency,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency DESC) AS R_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS F_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS M_score
    FROM rfm_base
    WHERE recency IS NOT NULL
)
SELECT
    -- 1. 总用户数
    COUNT(*) AS total_users,

    -- 2. 整体复购率
    ROUND(
        SUM(CASE WHEN frequency >= 2 THEN 1 ELSE 0 END) * 1.0 / COUNT(*),
        4
    ) AS repeat_rate,

    -- 3. 各状态用户数
    SUM(CASE WHEN recency <= 30 THEN 1 ELSE 0 END) AS active_users,
    SUM(CASE WHEN recency > 30 AND recency <= 60 THEN 1 ELSE 0 END) AS silent_users,
    SUM(CASE WHEN recency > 60 AND recency <= 90 THEN 1 ELSE 0 END) AS dormant_users,
    SUM(CASE WHEN recency > 90 THEN 1 ELSE 0 END) AS churn_users,

    -- 4. 高价值沉睡用户数（核心目标）
    SUM(CASE WHEN M_score >= 4 AND recency > 90 THEN 1 ELSE 0 END) AS high_value_churn_count,

    -- 5. 高价值沉睡用户的GMV占比
    ROUND(
        SUM(CASE WHEN M_score >= 4 AND recency > 90 THEN monetary ELSE 0 END) / SUM(monetary),
        4
    ) AS high_value_churn_gmv_pct,

    -- 6. 高价值沉睡用户的GMV总额
    ROUND(SUM(CASE WHEN M_score >= 4 AND recency > 90 THEN monetary ELSE 0 END), 2) AS high_value_churn_gmv,

    -- 7. 总GMV
    ROUND(SUM(monetary), 2) AS total_gmv,

    -- 8. 平均客单价
    ROUND(SUM(monetary) / COUNT(*), 2) AS avg_user_value

FROM rfm_score;
