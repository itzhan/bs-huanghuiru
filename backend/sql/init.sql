CREATE DATABASE IF NOT EXISTS camera_rental DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE camera_rental;
SET NAMES utf8mb4;
SET CHARACTER_SET_CLIENT = utf8mb4;
SET CHARACTER_SET_RESULTS = utf8mb4;
SET CHARACTER_SET_CONNECTION = utf8mb4;

DROP TABLE IF EXISTS `payment`;
DROP TABLE IF EXISTS `return_record`;
DROP TABLE IF EXISTS `maintenance_record`;
DROP TABLE IF EXISTS `camera_image`;
DROP TABLE IF EXISTS `rental_order`;
DROP TABLE IF EXISTS `camera`;
DROP TABLE IF EXISTS `camera_category`;
DROP TABLE IF EXISTS `system_config`;
DROP TABLE IF EXISTS `user`;

CREATE TABLE `user` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `username` VARCHAR(50) NOT NULL COMMENT '用户名',
    `password` VARCHAR(255) NOT NULL COMMENT '密码',
    `real_name` VARCHAR(50) DEFAULT NULL COMMENT '真实姓名',
    `phone` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
    `email` VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    `avatar` VARCHAR(255) DEFAULT NULL COMMENT '头像',
    `role` VARCHAR(20) NOT NULL DEFAULT 'USER' COMMENT 'ADMIN/MAINTAINER/USER',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '0-禁用 1-启用',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted` TINYINT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

CREATE TABLE `camera_category` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(50) NOT NULL COMMENT '分类名称',
    `description` VARCHAR(255) DEFAULT NULL,
    `sort_order` INT NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted` TINYINT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='相机分类表';

CREATE TABLE `camera` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(100) NOT NULL COMMENT '相机名称',
    `brand` VARCHAR(50) NOT NULL COMMENT '品牌',
    `model` VARCHAR(50) NOT NULL COMMENT '型号',
    `category_id` BIGINT NOT NULL COMMENT '分类ID',
    `pixels` VARCHAR(30) DEFAULT NULL COMMENT '像素',
    `lens_model` VARCHAR(100) DEFAULT NULL COMMENT '镜头型号',
    `storage_capacity` VARCHAR(30) DEFAULT NULL COMMENT '存储容量',
    `daily_price` DECIMAL(10,2) NOT NULL COMMENT '日租金',
    `weekly_price` DECIMAL(10,2) DEFAULT NULL COMMENT '周租金',
    `monthly_price` DECIMAL(10,2) DEFAULT NULL COMMENT '月租金',
    `deposit` DECIMAL(10,2) NOT NULL COMMENT '押金',
    `damage_standard` TEXT DEFAULT NULL COMMENT '损坏赔偿标准',
    `usage_years` INT DEFAULT NULL COMMENT '使用年限',
    `location` VARCHAR(200) DEFAULT NULL COMMENT '存放位置',
    `total_stock` INT NOT NULL DEFAULT 1 COMMENT '总库存',
    `available_stock` INT NOT NULL DEFAULT 1 COMMENT '可用库存',
    `cover_image` VARCHAR(255) DEFAULT NULL COMMENT '封面图',
    `description` TEXT DEFAULT NULL COMMENT '详细描述',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '0-下架 1-上架 2-维护中',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted` TINYINT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `idx_category` (`category_id`),
    KEY `idx_brand` (`brand`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='相机信息表';

CREATE TABLE `camera_image` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `camera_id` BIGINT NOT NULL,
    `image_url` VARCHAR(500) NOT NULL,
    `image_type` TINYINT NOT NULL DEFAULT 1 COMMENT '1-实物图 2-说明书 3-教程视频',
    `sort_order` INT NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_camera` (`camera_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='相机图片表';

CREATE TABLE `rental_order` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `order_no` VARCHAR(32) NOT NULL COMMENT '订单编号',
    `user_id` BIGINT NOT NULL,
    `camera_id` BIGINT NOT NULL,
    `camera_name` VARCHAR(100) DEFAULT NULL,
    `rental_type` TINYINT NOT NULL DEFAULT 1 COMMENT '1-日租 2-周租 3-月租',
    `rental_days` INT NOT NULL,
    `start_date` DATE NOT NULL,
    `end_date` DATE NOT NULL,
    `pickup_method` TINYINT NOT NULL DEFAULT 1 COMMENT '1-门店自提 2-同城配送',
    `delivery_address` VARCHAR(255) DEFAULT NULL,
    `rental_fee` DECIMAL(10,2) NOT NULL,
    `delivery_fee` DECIMAL(10,2) NOT NULL DEFAULT 0,
    `deposit` DECIMAL(10,2) NOT NULL,
    `damage_fee` DECIMAL(10,2) NOT NULL DEFAULT 0,
    `total_amount` DECIMAL(10,2) NOT NULL,
    `status` TINYINT NOT NULL DEFAULT 0 COMMENT '0-待支付 1-已支付待取机 2-租赁中 3-待归还检查 4-已完成 5-已取消',
    `remark` VARCHAR(500) DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted` TINYINT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_order_no` (`order_no`),
    KEY `idx_user` (`user_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='租赁订单表';

CREATE TABLE `return_record` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `order_id` BIGINT NOT NULL,
    `maintainer_id` BIGINT NOT NULL,
    `appearance_check` TEXT DEFAULT NULL,
    `performance_check` TEXT DEFAULT NULL,
    `accessory_check` TEXT DEFAULT NULL,
    `damage_description` TEXT DEFAULT NULL,
    `damage_fee` DECIMAL(10,2) NOT NULL DEFAULT 0,
    `check_result` TINYINT NOT NULL DEFAULT 1 COMMENT '1-完好 2-轻微损坏 3-严重损坏',
    `check_images` TEXT DEFAULT NULL,
    `return_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_order` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='归还检查记录表';

CREATE TABLE `maintenance_record` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `camera_id` BIGINT NOT NULL,
    `maintainer_id` BIGINT NOT NULL,
    `maintenance_type` TINYINT NOT NULL DEFAULT 1 COMMENT '1-日常保养 2-故障维修 3-配件更换 4-深度清洁',
    `maintenance_content` TEXT NOT NULL,
    `fault_reason` TEXT DEFAULT NULL,
    `maintenance_cost` DECIMAL(10,2) NOT NULL DEFAULT 0,
    `maintenance_date` DATE NOT NULL,
    `next_maintenance_date` DATE DEFAULT NULL,
    `status` TINYINT NOT NULL DEFAULT 0 COMMENT '0-进行中 1-已完成',
    `remark` VARCHAR(500) DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_camera` (`camera_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备维护记录表';

CREATE TABLE `payment` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `order_id` BIGINT NOT NULL,
    `user_id` BIGINT NOT NULL,
    `payment_no` VARCHAR(64) DEFAULT NULL,
    `payment_method` TINYINT NOT NULL DEFAULT 1 COMMENT '1-微信 2-支付宝 3-银行卡',
    `payment_type` TINYINT NOT NULL DEFAULT 1 COMMENT '1-租赁付款 2-押金付款 3-赔偿付款 4-押金退还',
    `amount` DECIMAL(10,2) NOT NULL,
    `status` TINYINT NOT NULL DEFAULT 0 COMMENT '0-待支付 1-已支付 2-已退款 3-支付失败',
    `paid_at` DATETIME DEFAULT NULL,
    `remark` VARCHAR(255) DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_order` (`order_id`),
    KEY `idx_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='支付记录表';

CREATE TABLE `system_config` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `config_key` VARCHAR(100) NOT NULL,
    `config_value` TEXT NOT NULL,
    `config_desc` VARCHAR(255) DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_key` (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统配置表';
