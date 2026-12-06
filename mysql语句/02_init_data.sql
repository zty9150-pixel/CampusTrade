-- 用户表数据插入
USE campus_trade;

INSERT INTO sys_user
(id, username, password_hash, nickname, phone, status)
VALUES
    (1, 'alice', 'PENDING_BCRYPT_HASH', 'Alice', '00000000001', 1),
    (2, 'bob', 'PENDING_BCRYPT_HASH', 'Bob', '00000000002', 1),
    (3, 'carol', 'PENDING_BCRYPT_HASH', 'Carol', '00000000003', 1),
    (4, 'david', 'PENDING_BCRYPT_HASH', 'David', '00000000004', 1),
    (5, 'admin', 'PENDING_BCRYPT_HASH', '管理员', '00000000005', 1);

-- 角色表数据插入
INSERT INTO sys_role
(id, role_code, role_name, description)
VALUES
    (1, 'USER', '普通用户', '平台普通用户'),
    (2, 'ADMIN', '管理员', '平台系统管理员');

-- 角色用户关联表数据插入
INSERT INTO sys_user_role
(user_id, role_id)
VALUES
    (1, 1),
    (2, 1),
    (3, 1),
    (4, 1),
    (5, 1),
    (5, 2);

-- 商品分类表数据插入
-- 先插入顶级分类
INSERT INTO category
(id, parent_id, name, category_code, sort_order, status)
VALUES
    (1, NULL, '数码产品', 'DIGITAL', 1, 1),
    (5, NULL, '生活用品', 'LIFE', 2, 1);

-- 再插入子分类
INSERT INTO category
(id, parent_id, name, category_code, sort_order, status)
VALUES
    (2, 1, '手机', 'PHONE', 1, 1),
    (3, 1, '电脑', 'COMPUTER', 2, 1),
    (4, 1, '耳机', 'HEADPHONE', 3, 1),
    (6, 5, '书籍', 'BOOK', 1, 1),
    (7, 5, '日用品', 'DAILY', 2, 1);

-- 商品表
INSERT INTO listing
(id, seller_id, category_id, title, description,
 price, original_price, condition_level, status,
 campus_location, audit_admin_id, published_at)
VALUES
    (1, 1, 2, 'iPhone 14', '个人闲置，功能正常，配件齐全',
     2200.00, 4999.00, 4, 2,
     '南京工业大学江浦校区', 5, '2026-12-01 10:00:00'),

    (2, 3, 4, 'Bose QC 耳机', '使用时间较短，外观完好',
     450.00, 999.00, 4, 3,
     '南京工业大学江浦校区', 5, '2026-11-28 12:00:00'),

    (3, 2, 6, 'Java 核心技术', '适合 Java 初学者，书籍保存完好',
     60.00, 99.00, 3, 1,
     '南京工业大学江浦校区', 5, '2026-12-02 15:00:00'),

    (4, 4, 3, '机械键盘', '机械键盘，功能正常',
     300.00, 599.00, 4, 2,
     '南京工业大学江浦校区', 5, '2026-12-03 09:00:00'),

    (5, 3, 7, '桌面收纳架', '全新闲置收纳架',
     20.00, 39.00, 5, 0,
     '南京工业大学江浦校区', NULL, NULL);

-- 商品图片表
INSERT INTO listing_image
(id, listing_id, image_url, sort_order)
VALUES
    (1, 1, 'https://example.com/images/iphone1.jpg', 1),
    (2, 1, 'https://example.com/images/iphone2.jpg', 2),

    (3, 2, 'https://example.com/images/bose1.jpg', 1),
    (4, 2, 'https://example.com/images/bose2.jpg', 2),

    (5, 3, 'https://example.com/images/java_book.jpg', 1),

    (6, 4, 'https://example.com/images/keyboard1.jpg', 1),
    (7, 4, 'https://example.com/images/keyboard2.jpg', 2),

    (8, 5, 'https://example.com/images/storage.jpg', 1);

-- 商品收藏表
INSERT INTO favorite
(user_id, listing_id)
VALUES
    (2, 3),
    (1, 4),
    (4, 1),
    (3, 5);

-- 交易订单表
INSERT INTO trade_order
(id, order_no, buyer_id, seller_id, listing_id,
 price_snapshot, status, meetup_location,
 buyer_remark, cancel_reason, completed_at,
 created_at)
VALUES
    (1001, 'CT202612060001', 2, 1, 1,
     2200.00, 1, '学校东门',
     '希望周末交易', NULL, NULL,
     '2026-12-04 10:00:00'),

    (1002, 'CT202612060002', 1, 3, 2,
     450.00, 2, '学校图书馆',
     '交易前检查一下耳机', NULL,
     '2026-12-02 15:00:00',
     '2026-12-01 10:00:00'),

    (1003, 'CT202612060003', 4, 2, 3,
     60.00, 3, NULL,
     '希望尽快交易', '买家临时取消',
     NULL,
     '2026-12-03 12:00:00'),

    (1004, 'CT202612060004', 2, 4, 4,
     300.00, 0, '学校南门',
     '可以当面验货吗', NULL, NULL,
     '2026-12-05 14:00:00');

-- 交易评价表
INSERT INTO review
(id, order_id, reviewer_id, reviewee_id, rating, content)
VALUES
    (1, 1002, 1, 3, 5, '卖家态度很好，商品与描述一致，交易愉快！');

-- 商品举报表
INSERT INTO report
(id, reporter_id, listing_id, reason, description,
 status, handler_id, handle_result, handled_at)
VALUES
    (1, 3, 4, '商品信息不实', '商品描述可能与实际情况不符',
     0, NULL, NULL, NULL),

    (2, 2, 5, '疑似虚假商品', '商品价格明显异常，需要核实',
     1, 5, '已核实并处理相关问题',
     '2026-12-06 10:00:00');

-- 检查数据
SELECT 'sys_user' AS table_name, COUNT(*) AS total FROM sys_user
UNION ALL
SELECT 'sys_role', COUNT(*) FROM sys_role
UNION ALL
SELECT 'sys_user_role', COUNT(*) FROM sys_user_role
UNION ALL
SELECT 'category', COUNT(*) FROM category
UNION ALL
SELECT 'listing', COUNT(*) FROM listing
UNION ALL
SELECT 'listing_image', COUNT(*) FROM listing_image
UNION ALL
SELECT 'favorite', COUNT(*) FROM favorite
UNION ALL
SELECT 'trade_order', COUNT(*) FROM trade_order
UNION ALL
SELECT 'review', COUNT(*) FROM review
UNION ALL
SELECT 'report', COUNT(*) FROM report;

