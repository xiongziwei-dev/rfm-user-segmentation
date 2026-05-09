USE olist_rfm;


-- RFM 用户价值分层分析


-- 1. 计算每个用户的 R、F、M 原始值
DROP TABLE IF EXISTS rfm_raw;
CREATE TABLE rfm_raw AS
SELECT
    customer_id,
    DATEDIFF('2018-10-18', MAX(order_purchase_date)) AS recency,
    COUNT(DISTINCT order_id) AS frequency,
    ROUND(SUM(price), 2) AS monetary
FROM fact_orders
WHERE order_status = 'delivered'
GROUP BY customer_id;

-- 2. 用 NTILE 给 R、F、M 打分 (1-4分，4分最好)
DROP TABLE IF EXISTS rfm_scores;
CREATE TABLE rfm_scores AS
SELECT
    customer_id,
    recency,
    frequency,
    monetary,
    NTILE(4) OVER (ORDER BY recency DESC) AS r_score,
    NTILE(4) OVER (ORDER BY frequency ASC) AS f_score,
    NTILE(4) OVER (ORDER BY monetary ASC) AS m_score
FROM rfm_raw;

-- 3. 用户分层
SELECT
    customer_id,
    r_score,
    f_score,
    m_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN '重要价值客户'
        WHEN r_score >= 4 AND f_score < 3 THEN '新客户/一次性大客户'
        WHEN r_score < 3 AND f_score >= 4 AND m_score >= 4 THEN '重要唤回客户'
        WHEN r_score < 3 AND f_score < 3 AND m_score < 3 THEN '流失客户'
        WHEN r_score < 3 AND f_score >= 3 THEN '潜力客户'
        WHEN r_score >= 3 AND f_score < 3 AND m_score < 3 THEN '一般维持客户'
        WHEN r_score >= 4 AND f_score >= 3 AND m_score < 3 THEN '活跃客户'
        ELSE '一般客户'
    END AS user_segment
FROM rfm_scores
ORDER BY r_score DESC, f_score DESC, m_score DESC;

-- 4. 各层级用户数量和占比
SELECT
    user_segment,
    COUNT(*) AS user_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS percentage
FROM (
    SELECT
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN '重要价值客户'
            WHEN r_score >= 4 AND f_score < 3 THEN '新客户/一次性大客户'
            WHEN r_score < 3 AND f_score >= 4 AND m_score >= 4 THEN '重要唤回客户'
            WHEN r_score < 3 AND f_score < 3 AND m_score < 3 THEN '流失客户'
            WHEN r_score < 3 AND f_score >= 3 THEN '潜力客户'
            WHEN r_score >= 3 AND f_score < 3 AND m_score < 3 THEN '一般维持客户'
            WHEN r_score >= 4 AND f_score >= 3 AND m_score < 3 THEN '活跃客户'
            ELSE '一般客户'
        END AS user_segment
    FROM rfm_scores
) t
GROUP BY user_segment
ORDER BY user_count DESC;