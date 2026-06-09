WITH test_data AS (
    SELECT 1 AS order_id, 'Company X' as Company, 222 as order_amount
    UNION ALL
    SELECT 2 AS order_id, 'Company X' as Company, 357 as order_amount
    UNION ALL
    SELECT 3 AS order_id, 'Company Y' as Company, 885 as order_amount
    UNION ALL
    SELECT 4 AS order_id, 'Company Z' as Company, 4690 as order_amount
    UNION ALL
    SELECT 5 AS order_id, 'Company Z' as Company, 450 as order_amount
    UNION ALL
    SELECT 6 AS order_id, 'Company Y' as Company, 3794 as order_amount
    UNION ALL
    SELECT 7 AS order_id, 'Company X' as Company, 246 as order_amount
    UNION ALL
    SELECT 8 AS order_id, 'Company X' as Company, 579 as order_amount
    UNION ALL
    SELECT 9 AS order_id, 'Company X' as Company, 173 as order_amount
    UNION ALL
    SELECT 10 AS order_id, 'Company V' as Company, 374 as order_amount
    UNION ALL
    SELECT 11 AS order_id, 'Company V' as Company, 743 as order_amount
    UNION ALL
    SELECT 12 AS order_id, 'Company V' as Company, 374 as order_amount
    UNION ALL
    SELECT 13 AS order_id, 'Company V' as Company, 248 as order_amount
)
SELECT ranking,
       Company,
       OrderCount,
       SalesTotal
FROM (SELECT Company,
             COUNT(order_id) as OrderCount,
             SUM(order_amount) as SalesTotal,
             DENSE_RANK() over (ORDER BY SUM(order_amount) DESC) AS ranking
      FROM test_data
      GROUP BY Company
      ORDER BY SalesTotal DESC
      ) sales_rank
