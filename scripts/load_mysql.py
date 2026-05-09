import pandas as pd
from sqlalchemy import create_engine, text

engine = create_engine('mysql+pymysql://root:565656abcd@localhost:3306/olist_rfm')

# 导入客户表
customers = pd.read_csv('D:/data_analyst_projects/rfm_analysis/data/raw/olist_customers_dataset.csv')
customers = customers[['customer_id', 'customer_unique_id', 'customer_city', 'customer_state']]
customers.to_sql('dim_customer', engine, if_exists='append', index=False)
print(f"dim_customer 导入完成: {len(customers)} 行")

# 生成并导入日期表
orders = pd.read_csv('D:/data_analyst_projects/rfm_analysis/data/raw/olist_orders_dataset.csv')
all_dates = pd.to_datetime(orders['order_purchase_timestamp']).dt.date.dropna().unique()
dim_date = pd.DataFrame({'date_id': pd.to_datetime(all_dates)})
dim_date['year'] = dim_date['date_id'].dt.year
dim_date['month'] = dim_date['date_id'].dt.month
dim_date['day'] = dim_date['date_id'].dt.day
dim_date['week_day'] = dim_date['date_id'].dt.day_name()
dim_date.to_sql('dim_date', engine, if_exists='append', index=False)
print(f"dim_date 导入完成: {len(dim_date)} 行")

# 导入事实表（按订单汇总，避免主键重复）
items = pd.read_csv('D:/data_analyst_projects/rfm_analysis/data/raw/olist_order_items_dataset.csv')

# 把每个订单的多个商品价格汇总成一个总金额
items_summary = items.groupby('order_id').agg(
    total_price=('price', 'sum'),
    total_freight=('freight_value', 'sum')
).reset_index()

orders = pd.read_csv('D:/data_analyst_projects/rfm_analysis/data/raw/olist_orders_dataset.csv')
orders['order_purchase_date'] = pd.to_datetime(orders['order_purchase_timestamp']).dt.date

# 合并订单表与汇总后的金额
fact = orders[['order_id', 'customer_id', 'order_purchase_date', 'order_status']].merge(
    items_summary, on='order_id', how='inner'
)

fact = fact[['order_id', 'customer_id', 'order_purchase_date', 'order_status', 'total_price', 'total_freight']]
fact.columns = ['order_id', 'customer_id', 'order_purchase_date', 'order_status', 'price', 'freight_value']

fact.to_sql('fact_orders', engine, if_exists='append', index=False)
print(f"fact_orders 导入完成: {len(fact)} 行")