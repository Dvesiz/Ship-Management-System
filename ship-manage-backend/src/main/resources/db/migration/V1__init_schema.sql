-- ============================================
-- 船舶管理系统 V1 初始化脚本
-- 基础表: users, ship_categories, ships, crew, voyages, maintenance
-- ============================================

-- ----------------------------
-- 用户表
-- ----------------------------
CREATE TABLE IF NOT EXISTS `users` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户名',
  `password_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '密码哈希(BCrypt)',
  `nickname` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '昵称',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '邮箱',
  `avatar_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '头像URL',
  `role` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'USER' COMMENT '角色: USER/ADMIN',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_username`(`username`) USING BTREE,
  UNIQUE INDEX `uk_email`(`email`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 船舶类型表
-- ----------------------------
CREATE TABLE IF NOT EXISTS `ship_categories` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '类型名称',
  `alias` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '英文别名',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_name`(`name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '船舶类型表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 船舶表
-- ----------------------------
CREATE TABLE IF NOT EXISTS `ships` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '船舶名称',
  `category_id` bigint(20) NOT NULL COMMENT '船舶类型ID',
  `tonnage` decimal(12, 2) NULL DEFAULT NULL COMMENT '吨位',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT '在役' COMMENT '状态: 在役/维修中/停运/航行中',
  `cover_img` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '封面图片URL',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_category_id`(`category_id`) USING BTREE,
  INDEX `idx_status`(`status`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '船舶表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 船员表
-- ----------------------------
CREATE TABLE IF NOT EXISTS `crew` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '船员姓名',
  `position` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '职位',
  `ship_id` bigint(20) NULL DEFAULT NULL COMMENT '所属船舶ID',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '联系电话',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_ship_id`(`ship_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '船员表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 航次表
-- ----------------------------
CREATE TABLE IF NOT EXISTS `voyages` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `ship_id` bigint(20) NOT NULL COMMENT '船舶ID',
  `start_port` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '出发港',
  `end_port` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '目的港',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT '计划中' COMMENT '状态: 计划中/执行中/已完成',
  `start_time` datetime NULL DEFAULT NULL COMMENT '开航时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_ship_id`(`ship_id`) USING BTREE,
  INDEX `idx_status`(`status`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '航次表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 维修记录表
-- ----------------------------
CREATE TABLE IF NOT EXISTS `maintenance` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `ship_id` bigint(20) NOT NULL COMMENT '船舶ID',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '维修描述',
  `cost` decimal(12, 2) NULL DEFAULT NULL COMMENT '维修费用',
  `maintenance_time` datetime NULL DEFAULT NULL COMMENT '维修时间',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_ship_id`(`ship_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '维修记录表' ROW_FORMAT = DYNAMIC;

-- ============================================
-- 插入初始数据
-- ============================================

-- 管理员用户 (密码: 123456, BCrypt hash)
INSERT INTO `users` (`username`, `password_hash`, `nickname`, `email`, `role`) VALUES
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', '管理员', 'admin@example.com', 'ADMIN');

-- 船舶类型
INSERT INTO `ship_categories` (`name`, `alias`) VALUES
('散货船', 'BULK_CARRIER'),
('集装箱船', 'CONTAINER'),
('油轮', 'TANKER'),
('客轮', 'PASSENGER'),
('渔船', 'FISHING'),
('工程船', 'ENGINEERING');

-- 示例船舶
INSERT INTO `ships` (`name`, `category_id`, `tonnage`, `status`) VALUES
('远洋一号', 1, 50000.00, '在役'),
('远洋二号', 2, 35000.00, '航行中'),
('远洋三号', 3, 80000.00, '维修中');

-- 示例船员
INSERT INTO `crew` (`name`, `position`, `ship_id`, `phone`) VALUES
('张三', '船长', 1, '13800138001'),
('李四', '大副', 1, '13800138002'),
('王五', '轮机长', 2, '13800138003'),
('赵六', '水手长', 2, '13800138004'),
('钱七', '船长', 3, '13800138005');

-- 示例航次
INSERT INTO `voyages` (`ship_id`, `start_port`, `end_port`, `status`, `start_time`, `end_time`) VALUES
(1, '上海港', '新加坡港', '已完成', '2025-11-01 08:00:00', '2025-11-15 16:00:00'),
(2, '深圳港', '鹿特丹港', '执行中', '2025-12-01 10:00:00', NULL),
(3, '青岛港', '东京港', '计划中', NULL, NULL);

-- 示例维修记录
INSERT INTO `maintenance` (`ship_id`, `description`, `cost`, `maintenance_time`) VALUES
(3, '主机活塞环更换', 50000.00, '2025-12-10 09:00:00'),
(1, '船体除锈喷漆', 30000.00, '2025-10-20 08:00:00');
