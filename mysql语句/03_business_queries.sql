USE campus_trade;

-- 商品展示与查询

-- 商品列表
SELECT l.id,
       l.title,
       l.price,
       l.condition_level,
       l.campus_location,
       l.created_at,
       u.nickname AS seller_name,
       c.name AS category_name
FROM listing l
JOIN sys_user u
ON l.seller_id = u.id
JOIN category c
ON l.category_id = c.id
WHERE l.status = 1
ORDER BY l.created_at desc ,l.id desc
LIMIT 10;

-- 商品详情
SELECT
    l.id,
    l.title,
    l.description,
    l.price,
    l.original_price,
    l.condition_level,
    l.status,
    l.campus_location,
    u.nickname AS seller_name,
    c.name AS category_name,
    li.image_url,
    li.sort_order
FROM listing l
JOIN sys_user u
ON l.seller_id = u.id
JOIN category c
ON l.category_id = c.id
LEFT JOIN listing_image li
ON l.id = li.listing_id
WHERE l.status = 1
ORDER BY li.sort_order;

-- 查询商品分类以及查询数
SELECT
    c.id,
    c.name AS category_name,
    p.name AS parent_name,
    COUNT(l.id) AS listing_count
FROM category c
LEFT JOIN listing l
    ON c.id = l.category_id
    AND l.status = 1
LEFT JOIN category p
    ON c.parent_id = p.id
WHERE c.status = 1
GROUP BY c.id,c.name,p.id,p.name,c.parent_id,c.sort_order
ORDER BY c.parent_id,c.sort_order;

-- 查询某个用户发布的商品
SELECT
    l.id,
    l.title,
    l.price,
    l.status,
    c.name AS category_name,
    l.created_at,
    CASE l.status
        WHEN 0 THEN '待审核'
        WHEN 1 THEN '在售'
        WHEN 2 THEN '交易锁定'
        WHEN 3 THEN '已售出'
        WHEN 4 THEN '已下架'
        WHEN 5 THEN '审核未通过'
        END AS status_name
FROM listing l
JOIN category c
on l.category_id = c.id
WHERE l.seller_id = 3
ORDER BY l.created_at DESC;

-- 查询用户收藏的商品
SELECT f.created_at AS favorite_time,
       l.id,
       l.title,
       l.price,
       CASE l.status
           WHEN 0 THEN '待审核'
           WHEN 1 THEN '在售'
           WHEN 2 THEN '交易锁定'
           WHEN 3 THEN '已售出'
           WHEN 4 THEN '已下架'
           WHEN 5 THEN '审核未通过'
           END AS status_name,
       u.nickname AS seller_name,
       c.name AS category_name
FROM listing l
JOIN category c
ON l.category_id = c.id
JOIN favorite f
ON f.listing_id = l.id
JOIN sys_user u
ON u.id = l.seller_id
WHERE f.user_id = 2
ORDER BY f.created_at DESC;

-- 查询用户的购买订单
SELECT
    o.order_no,
    l.title,
    o.price_snapshot,
    CASE o.status
        WHEN 0 THEN '待卖家确认'
        WHEN 1 THEN '等待线下交易'
        WHEN 2 THEN '已完成'
        WHEN 3 THEN '已取消'
        END AS status_name,
    buyer.nickname AS buyer_name,
    seller.nickname AS seller_name,
    o.created_at,
    o.completed_at
FROM trade_order o
JOIN listing l
ON l.id = o.listing_id
JOIN sys_user buyer
ON buyer.id = o.buyer_id
JOIN sys_user seller
ON seller.id = o.seller_id
WHERE o.id = 2
ORDER BY o.created_at DESC;

-- 商品搜索
SELECT
    l.id,
    l.title,
    l.price,
    seller.nickname AS seller_name,
    c.name AS category_name
FROM listing l
         JOIN category c ON c.id = l.category_id
         JOIN sys_user seller ON l.seller_id = seller.id
WHERE (
          l.title LIKE '%耳机%'
              OR l.description LIKE '%耳机%'
          );

-- 卖家交易记录
SELECT
    o.order_no,
    buyer.nickname AS buyer_name,
    l.title,
    o.price_snapshot,
    CASE o.status
        WHEN 0 THEN '待卖家确认'
        WHEN 1 THEN '等待线下交易'
        WHEN 2 THEN '已完成'
        WHEN 3 THEN '已取消'
        END AS status_name
FROM trade_order o
         JOIN sys_user buyer
              ON o.buyer_id = buyer.id
         JOIN listing l
              ON l.id = o.listing_id
WHERE o.seller_id = 3;

-- 分类统计
SELECT
    c.id,
    c.name,
    (
        SELECT COUNT(*)
        FROM listing l
        WHERE l.category_id IN (
            SELECT c2.id
            FROM category c2
            WHERE c2.parent_id = c.id OR c2.id = c.id
        )
        AND l.status = 1
    ) AS listing_count
FROM category c
WHERE c.parent_id IS NULL
ORDER BY c.id;

-- 用户交易统计
SELECT
    u.id,
    u.nickname,
    COUNT(o.id) AS completed_order_count
FROM sys_user u
LEFT JOIN trade_order o
    ON u.id = o.buyer_id
    AND o.status = 2
GROUP BY u.id, u.nickname
ORDER BY u.id;






