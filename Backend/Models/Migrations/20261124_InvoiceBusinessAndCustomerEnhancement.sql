-- Migration: 20261124_InvoiceBusinessAndCustomerEnhancement.sql
-- Description: Adds business details to system_settings, and business & customer snapshot columns to invoices.

-- 1. Add business_owner_name to system_settings if not exists
SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'system_settings'
      AND COLUMN_NAME = 'business_owner_name'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `system_settings` ADD COLUMN `business_owner_name` VARCHAR(255) NULL AFTER `company_name`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2. Add snapshot columns to invoices if not exists
SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'invoices'
      AND COLUMN_NAME = 'business_name'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `business_name` VARCHAR(255) NULL AFTER `warehouse_id`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'invoices'
      AND COLUMN_NAME = 'business_owner_name'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `business_owner_name` VARCHAR(255) NULL AFTER `business_name`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'invoices'
      AND COLUMN_NAME = 'business_mobile'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `business_mobile` VARCHAR(50) NULL AFTER `business_owner_name`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'invoices'
      AND COLUMN_NAME = 'business_email'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `business_email` VARCHAR(255) NULL AFTER `business_mobile`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'invoices'
      AND COLUMN_NAME = 'business_address'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `business_address` TEXT NULL AFTER `business_email`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'invoices'
      AND COLUMN_NAME = 'business_gst_number'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `business_gst_number` VARCHAR(100) NULL AFTER `business_address`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'invoices'
      AND COLUMN_NAME = 'customer_name'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `customer_name` VARCHAR(255) NULL AFTER `business_gst_number`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'invoices'
      AND COLUMN_NAME = 'customer_mobile'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `customer_mobile` VARCHAR(50) NULL AFTER `customer_name`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'invoices'
      AND COLUMN_NAME = 'billing_address'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `billing_address` TEXT NULL AFTER `customer_mobile`;', 'SELECT 1;');
PREPARE stmt FROM @stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
