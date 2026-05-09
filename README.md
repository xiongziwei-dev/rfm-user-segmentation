# RFM User Segmentation Analysis

基于 Olist 巴西电商真实订单数据，对 99,000+ 用户进行 RFM 价值分层，将用户划分为 8 个群体并制定差异化运营策略。

## 技术栈
MySQL | SQL (NTILE, Window Functions) | Python | Pandas | Power BI

## 项目流程
1. **数据准备**：从 Olist 数据集中提取订单、商品、客户数据，按订单汇总金额。
2. **RFM 计算**：使用 SQL 计算每个客户的 Recency（最近购买间隔）、Frequency（购买频率）、Monetary（消费金额）。
3. **客户分层**：通过 NTILE(4) 窗口函数将 R/F/M 各分为 4 个等级，组合为 8 类客户群体。
4. **策略输出**：分析各层级占比，给出差异化营销建议。

## 核心代码
- `scripts/load_mysql.py`：数据导入 MySQL 脚本
- `sql/rfm_analysis.sql`：RFM 计算与分层查询

## 分析结果
- 重要价值客户：约 7.8%，贡献最多收入，需重点维护
- 流失客户：约 24.9%，建议发放定向挽留优惠券
- 潜力客户：约 15%，可推荐高价值品类引导升级
