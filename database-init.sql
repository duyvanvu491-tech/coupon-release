CREATE DATABASE IF NOT EXISTS trade_coupon
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE trade_coupon;
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS coupon_batch (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '券批次ID',
  batch_name VARCHAR(128) NOT NULL COMMENT '批次名称',
  coupon_name VARCHAR(128) NOT NULL COMMENT '优惠券名称',
  coupon_type INT NOT NULL COMMENT '优惠券类型：1-满减，2-满折，3-直减',
  grant_type INT NOT NULL COMMENT '发放类型：1-用户领取，2-系统发放，3-兑换码兑换',
  total_count BIGINT NOT NULL DEFAULT 0 COMMENT '批次总数量',
  available_count BIGINT NOT NULL DEFAULT 0 COMMENT '剩余可发数量',
  assign_count BIGINT NOT NULL DEFAULT 0 COMMENT '已发放数量',
  used_count BIGINT NOT NULL DEFAULT 0 COMMENT '已使用数量',
  rule VARCHAR(1024) NOT NULL COMMENT '优惠券规则JSON',
  status INT NOT NULL DEFAULT 1 COMMENT '批次状态：0-无效，1-有效',
  create_time TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_coupon_batch_status (status),
  KEY idx_coupon_batch_grant_type (grant_type),
  KEY idx_coupon_batch_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='优惠券批次表';

CREATE TABLE IF NOT EXISTS coupon_user (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户优惠券ID',
  user_id BIGINT NOT NULL COMMENT '用户ID',
  batch_id BIGINT NOT NULL COMMENT '券批次ID',
  coupon_name VARCHAR(128) NOT NULL COMMENT '优惠券名称',
  status INT NOT NULL DEFAULT 0 COMMENT '状态：0-未使用，1-已使用，2-已过期，3-冻结',
  order_id BIGINT NULL COMMENT '关联订单ID',
  received_time TIMESTAMP NULL DEFAULT NULL COMMENT '领取时间',
  validate_time TIMESTAMP NULL DEFAULT NULL COMMENT '有效期截止时间',
  used_time TIMESTAMP NULL DEFAULT NULL COMMENT '使用时间',
  create_time TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_coupon_user_user_id (user_id),
  KEY idx_coupon_user_batch_id (batch_id),
  KEY idx_coupon_user_status (status),
  KEY idx_coupon_user_validate_time (validate_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户优惠券表';

CREATE TABLE IF NOT EXISTS coupon_code (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '兑换码ID',
  code VARCHAR(64) NOT NULL COMMENT '兑换码',
  batch_id BIGINT NOT NULL COMMENT '券批次ID',
  user_id BIGINT NULL COMMENT '使用用户ID',
  status INT NOT NULL DEFAULT 0 COMMENT '状态：0-未使用，1-已使用',
  create_time TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  modify_time TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_coupon_code_code (code),
  KEY idx_coupon_code_batch_id (batch_id),
  KEY idx_coupon_code_user_id (user_id),
  KEY idx_coupon_code_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='优惠券兑换码表';

CREATE TABLE IF NOT EXISTS task (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '任务ID',
  status INT NOT NULL DEFAULT 0 COMMENT '任务状态：0-待执行，1-成功，2-失败',
  try_count INT NOT NULL DEFAULT 0 COMMENT '重试次数',
  biz_type VARCHAR(64) NOT NULL COMMENT '业务类型，如 send_coupon/remind_coupon',
  biz_id VARCHAR(128) NOT NULL COMMENT '业务唯一ID',
  biz_param VARCHAR(2048) NOT NULL COMMENT '业务参数JSON',
  schedule_time TIMESTAMP NULL DEFAULT NULL COMMENT '计划执行时间',
  modified_time TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  create_time TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_task_biz (biz_type, biz_id),
  KEY idx_task_status_schedule_time (status, schedule_time),
  KEY idx_task_biz_type (biz_type),
  KEY idx_task_modified_time (modified_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='异步任务表';

CREATE TABLE IF NOT EXISTS idempotent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '幂等记录ID',
  biz_type VARCHAR(64) NOT NULL COMMENT '业务类型',
  biz_id VARCHAR(128) NOT NULL COMMENT '业务唯一ID',
  create_time TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_idempotent_biz (biz_type, biz_id),
  KEY idx_idempotent_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='任务消费幂等表';

INSERT INTO coupon_batch (
  id, batch_name, coupon_name, coupon_type, grant_type,
  total_count, available_count, assign_count, used_count,
  rule, status, create_time
) VALUES (
  1,
  'demo_batch',
  'discount_20_off_100',
  1,
  1,
  1000,
  1000,
  0,
  0,
  '{"couponType":1,"grantType":1,"startTime":"2026-01-01 00:00:00","endTime":"2026-12-31 23:59:59","thresholdAmount":100,"discountAmount":20}',
  1,
  NOW()
) ON DUPLICATE KEY UPDATE
  batch_name = VALUES(batch_name),
  coupon_name = VALUES(coupon_name),
  coupon_type = VALUES(coupon_type),
  grant_type = VALUES(grant_type),
  total_count = VALUES(total_count),
  available_count = VALUES(available_count),
  assign_count = VALUES(assign_count),
  used_count = VALUES(used_count),
  rule = VALUES(rule),
  status = VALUES(status);
