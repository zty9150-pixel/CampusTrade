CREATE DATABASE IF NOT EXISTS campus_trade
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE campus_trade;

-- 创建用户表
CREATE TABLE sys_user (
                          id BIGINT PRIMARY KEY AUTO_INCREMENT,
                          username VARCHAR(32) NOT NULL UNIQUE,
                          password_hash VARCHAR(255) NOT NULL,
                          nickname VARCHAR(32) NOT NULL,
                          phone VARCHAR(20) UNIQUE,
                          avatar_url VARCHAR(500),
                          status TINYINT NOT NULL DEFAULT 1,
                          created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                          updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
                              ON UPDATE CURRENT_TIMESTAMP,

                          CHECK (status IN (0, 1))
) ENGINE=InnoDB;

-- 创建角色表
CREATE TABLE sys_role (
                          id BIGINT PRIMARY KEY AUTO_INCREMENT,
                          role_code VARCHAR(32) NOT NULL UNIQUE,
                          role_name VARCHAR(32) NOT NULL UNIQUE,
                          description VARCHAR(255),
                          created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 创建用户角色关联表
CREATE TABLE sys_user_role (
                               user_id BIGINT NOT NULL,
                               role_id BIGINT NOT NULL,

                               PRIMARY KEY (user_id, role_id),

                               INDEX idx_role_id (role_id),

                               FOREIGN KEY (user_id)
                                   REFERENCES sys_user(id)
                                   ON DELETE CASCADE,

                               FOREIGN KEY (role_id)
                                   REFERENCES sys_role(id)
                                   ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 创建商品分类表
CREATE TABLE category (
                          id BIGINT PRIMARY KEY AUTO_INCREMENT,
                          parent_id BIGINT DEFAULT NULL,
                          name VARCHAR(50) NOT NULL,
                          category_code VARCHAR(32) NOT NULL UNIQUE,
                          sort_order INT NOT NULL DEFAULT 0,
                          status TINYINT NOT NULL DEFAULT 1,
                          created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

                          INDEX idx_parent_id (parent_id),
                          INDEX idx_category_name (name),

                          FOREIGN KEY (parent_id)
                              REFERENCES category(id)
                              ON DELETE RESTRICT,

                          CHECK (status IN (0, 1))
) ENGINE=InnoDB;

/*
商品状态：
数值	状态
0	待审核
1	在售
2	交易锁定
3	已售出
4	已下架
5	审核未通过
 */

-- 创建闲置商品表
CREATE TABLE listing (
                         id BIGINT PRIMARY KEY AUTO_INCREMENT,
                         seller_id BIGINT NOT NULL,
                         category_id BIGINT NOT NULL,

                         title VARCHAR(100) NOT NULL,
                         description TEXT,
                         price DECIMAL(10,2) NOT NULL,
                         original_price DECIMAL(10,2),
                         condition_level TINYINT NOT NULL,

                         status TINYINT NOT NULL DEFAULT 0,
                         campus_location VARCHAR(100),

                         audit_admin_id BIGINT DEFAULT NULL,
                         published_at DATETIME DEFAULT NULL,

                         created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                         updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
                             ON UPDATE CURRENT_TIMESTAMP,

                         INDEX idx_category_status_created
                             (category_id, status, created_at),

                         INDEX idx_seller_status_created
                             (seller_id, status, created_at),

                         INDEX idx_status_created
                             (status, created_at),

                         FOREIGN KEY (seller_id)
                             REFERENCES sys_user(id)
                             ON DELETE RESTRICT,

                         FOREIGN KEY (category_id)
                             REFERENCES category(id)
                             ON DELETE RESTRICT,

                         FOREIGN KEY (audit_admin_id)
                             REFERENCES sys_user(id)
                             ON DELETE SET NULL,

                         CHECK (price > 0),
                         CHECK (original_price IS NULL OR original_price > 0),
                         CHECK (condition_level BETWEEN 1 AND 5),
                         CHECK (status BETWEEN 0 AND 5)
) ENGINE=InnoDB;

-- 创建商品图片表
CREATE TABLE listing_image (
                               id BIGINT PRIMARY KEY AUTO_INCREMENT,
                               listing_id BIGINT NOT NULL,
                               image_url VARCHAR(500) NOT NULL,
                               sort_order INT NOT NULL DEFAULT 0,
                               created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

                               INDEX idx_listing_sort (listing_id, sort_order),

                               FOREIGN KEY (listing_id)
                                   REFERENCES listing(id)
                                   ON DELETE CASCADE
) ENGINE=InnoDB;

-- 创建商品收藏表
CREATE TABLE favorite (
                          user_id BIGINT NOT NULL,
                          listing_id BIGINT NOT NULL,
                          created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

                          PRIMARY KEY (user_id, listing_id),

                          INDEX idx_favorite_listing (listing_id),

                          FOREIGN KEY (user_id)
                              REFERENCES sys_user(id)
                              ON DELETE CASCADE,

                          FOREIGN KEY (listing_id)
                              REFERENCES listing(id)
                              ON DELETE CASCADE
) ENGINE=InnoDB;

-- 创建商品订单表
CREATE TABLE trade_order (
                             id BIGINT PRIMARY KEY AUTO_INCREMENT,
                             order_no VARCHAR(32) NOT NULL UNIQUE,

                             buyer_id BIGINT NOT NULL,
                             seller_id BIGINT NOT NULL,
                             listing_id BIGINT NOT NULL,

                             price_snapshot DECIMAL(10,2) NOT NULL,

                             status TINYINT NOT NULL DEFAULT 0,

                             meetup_location VARCHAR(100),
                             buyer_remark VARCHAR(255),
                             cancel_reason VARCHAR(255),

                             completed_at DATETIME DEFAULT NULL,

                             created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                             updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
                                 ON UPDATE CURRENT_TIMESTAMP,

                             INDEX idx_buyer_status_created
                                 (buyer_id, status, created_at),

                             INDEX idx_seller_status_created
                                 (seller_id, status, created_at),

                             INDEX idx_order_listing (listing_id),

                             FOREIGN KEY (buyer_id)
                                 REFERENCES sys_user(id)
                                 ON DELETE RESTRICT,

                             FOREIGN KEY (seller_id)
                                 REFERENCES sys_user(id)
                                 ON DELETE RESTRICT,

                             FOREIGN KEY (listing_id)
                                 REFERENCES listing(id)
                                 ON DELETE RESTRICT,

                             CHECK (buyer_id <> seller_id),
                             CHECK (price_snapshot > 0),
                             CHECK (status BETWEEN 0 AND 3)
) ENGINE=InnoDB;

-- 创建交易评价表
CREATE TABLE review (
                        id BIGINT PRIMARY KEY AUTO_INCREMENT,
                        order_id BIGINT NOT NULL UNIQUE,

                        reviewer_id BIGINT NOT NULL,
                        reviewee_id BIGINT NOT NULL,

                        rating TINYINT NOT NULL,
                        content VARCHAR(500),

                        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

                        INDEX idx_review_reviewer (reviewer_id),
                        INDEX idx_review_reviewee (reviewee_id),

                        FOREIGN KEY (order_id)
                            REFERENCES trade_order(id)
                            ON DELETE RESTRICT,

                        FOREIGN KEY (reviewer_id)
                            REFERENCES sys_user(id)
                            ON DELETE RESTRICT,

                        FOREIGN KEY (reviewee_id)
                            REFERENCES sys_user(id)
                            ON DELETE RESTRICT,

                        CHECK (rating BETWEEN 1 AND 5),
                        CHECK (reviewer_id <> reviewee_id)
) ENGINE=InnoDB;

-- 创建商品举报表
CREATE TABLE report (
                        id BIGINT PRIMARY KEY AUTO_INCREMENT,

                        reporter_id BIGINT NOT NULL,
                        listing_id BIGINT NOT NULL,

                        reason VARCHAR(50) NOT NULL,
                        description VARCHAR(500),

                        status TINYINT NOT NULL DEFAULT 0,

                        handler_id BIGINT DEFAULT NULL,
                        handle_result VARCHAR(500),
                        handled_at DATETIME DEFAULT NULL,

                        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

                        INDEX idx_report_listing_status
                            (listing_id, status, created_at),

                        INDEX idx_report_reporter (reporter_id),

                        FOREIGN KEY (reporter_id)
                            REFERENCES sys_user(id)
                            ON DELETE RESTRICT,

                        FOREIGN KEY (listing_id)
                            REFERENCES listing(id)
                            ON DELETE RESTRICT,

                        FOREIGN KEY (handler_id)
                            REFERENCES sys_user(id)
                            ON DELETE SET NULL,

                        CHECK (status BETWEEN 0 AND 2)
) ENGINE=InnoDB;

-- 检查环节
SHOW TABLES;

DESC sys_user;
DESC sys_user_role;
DESC category;
DESC listing;
DESC trade_order;


SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'campus_trade'
  AND REFERENCED_TABLE_NAME IS NOT NULL;

SHOW INDEX FROM listing;
SHOW INDEX FROM trade_order;
SHOW INDEX FROM category;
