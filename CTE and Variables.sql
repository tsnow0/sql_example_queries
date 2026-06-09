WITH product_data AS (
    SELECT p.id as product_id,
           p.product_sku AS SKU,
           IF(p2.product_sku IS NULL, ap.product_parentsku, p2.product_sku) AS Family,
           ap.products_type AS Category,
           p.product_tier AS Tier,
           p.product_name AS Description,
           b.brand_name AS Brand,
           e.entity_name AS Entity
    FROM products p
    LEFT JOIN products p2 ON p2.product_id = p.product_parent_id
    LEFT JOIN product_categories ap ON p.product_id = ap.product_id
    JOIN product_brands b ON p.brand_id = b.brand_id
    JOIN entities e ON p.entity_id = e.id
),
forecast_data AS (
    SELECT p.product_id AS product_id,
           p.product_sku AS sku,
           c.id AS ChannelID,
           c.channel_name AS Channel,
           cf.cf_date AS Date,
           ROUND(SUM(cf.cf_qty),0) AS Sales_Forecast,
           'Forecast' AS Type
    FROM channel_forecasts cf
    JOIN products p ON cf.oproduct_id = p.oproduct_id
    JOIN channels c ON cf.echannel_id = c.id
    WHERE cf.cf_date BETWEEN STR_TO_DATE(CONCAT(YEAR(CURDATE()), '-', LPAD(MONTH(CURDATE()), 2, '00'), '-01'),'%Y-%m-%d')
                      AND STR_TO_DATE(CONCAT(YEAR(CURDATE()), '-', LPAD(MONTH(CURDATE()), 2, '00'), '-01'),'%Y-%m-%d') + INTERVAL 13 MONTH
    GROUP BY p.product_id, p.product_sku, ChannelID, Channel, Date
    ORDER BY p.product_sku, Date
),
sales_data AS (
    SELECT p.product_id AS product_id,
           p.product_sku AS sku,
           c.id AS ChannelID,
           c.channel_name AS Channel,
           STR_TO_DATE(CONCAT(YEAR(sh.sh_date), '-', LPAD(MONTH(sh.sh_date), 2, '00'), '-01'),'%Y-%m-%d') AS Date,
           SUM(sh.sh_quantity) AS Sales_Forecast,
           'Sale' AS Type
    FROM sales_history sh
    JOIN products p ON sh.oproduct_id = p.oproduct_id
    JOIN channels c ON sh.echannel_id = c.id
    WHERE STR_TO_DATE(CONCAT(YEAR(sh.sh_date), '-', LPAD(MONTH(sh.sh_date), 2, '00'), '-01'),'%Y-%m-%d')
          >= STR_TO_DATE(CONCAT(YEAR(CURDATE()), '-', LPAD(MONTH(CURDATE()), 2, '00'), '-01'),'%Y-%m-%d') - INTERVAL 19 MONTH
    GROUP BY p.product_id, p.product_sku, ChannelID, Channel, Date
    ORDER BY p.product_sku, Date
)
SELECT prod.SKU,
       prod.Description,
       prod.Category,
       prod.Family,
       prod.Tier,
       x.Channel,
       x.ChannelID,
       x.Date,
       YEAR(x.Date) AS Year,
       MONTH(x.Date) AS Month,
       x.Sales_Forecast,
       x.Type,
       prod.Entity,
       prod.Brand
FROM product_data prod
LEFT JOIN (
            SELECT * FROM forecast_data
            UNION ALL
            SELECT * FROM sales_data
        ) x ON x.product_id = prod.product_id
ORDER BY ChannelID, Category, Brand, Family;