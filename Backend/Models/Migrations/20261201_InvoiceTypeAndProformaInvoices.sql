-- Migration: 20261201_InvoiceTypeAndProformaInvoices.sql
-- Description: Adds invoice_type, notes, proforma_invoice_id to invoices, discount columns to invoice_items,
--              invoice_number_sequences for concurrency-safe numbering, and isolated proforma_invoices tables.

-- 1. Extend invoices table for invoice_type, notes, and proforma conversion reference
SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoices' AND COLUMN_NAME = 'invoice_type'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `invoice_type` VARCHAR(20) NOT NULL DEFAULT ''SALES'' AFTER `warehouse_id`;', 'SELECT 1;');
PREPARE stmt FROM @stmt; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoices' AND COLUMN_NAME = 'notes'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `notes` TEXT NULL AFTER `billing_address`;', 'SELECT 1;');
PREPARE stmt FROM @stmt; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoices' AND COLUMN_NAME = 'proforma_invoice_id'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoices` ADD COLUMN `proforma_invoice_id` INT NULL AFTER `notes`;', 'SELECT 1;');
PREPARE stmt FROM @stmt; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2. Extend invoice_items table for discount tracking
SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_items' AND COLUMN_NAME = 'discount_percent'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoice_items` ADD COLUMN `discount_percent` DECIMAL(18, 2) NOT NULL DEFAULT 0.00 AFTER `price`;', 'SELECT 1;');
PREPARE stmt FROM @stmt; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'invoice_items' AND COLUMN_NAME = 'discount_amount'
);
SET @stmt = IF(@col_exists = 0, 'ALTER TABLE `invoice_items` ADD COLUMN `discount_amount` DECIMAL(18, 2) NOT NULL DEFAULT 0.00 AFTER `discount_percent`;', 'SELECT 1;');
PREPARE stmt FROM @stmt; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 3. Create invoice_number_sequences table for atomic concurrency-safe number allocation
CREATE TABLE IF NOT EXISTS `invoice_number_sequences` (
    `date_key` VARCHAR(8) NOT NULL PRIMARY KEY,
    `last_sequence` INT NOT NULL DEFAULT 0,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. Create isolated proforma_invoices table
CREATE TABLE IF NOT EXISTS `proforma_invoices` (
    `proforma_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `proforma_uuid` CHAR(36) NOT NULL,
    `invoice_type` VARCHAR(20) NOT NULL DEFAULT 'PROFORMA',
    `customer_id` INT NULL,
    `warehouse_id` INT NULL,
    `business_name` VARCHAR(255) NULL,
    `business_owner_name` VARCHAR(255) NULL,
    `business_mobile` VARCHAR(50) NULL,
    `business_email` VARCHAR(255) NULL,
    `business_address` TEXT NULL,
    `business_gst_number` VARCHAR(100) NULL,
    `customer_name` VARCHAR(255) NULL,
    `customer_mobile` VARCHAR(50) NULL,
    `customer_email` VARCHAR(255) NULL,
    `billing_address` TEXT NULL,
    `proforma_date` DATETIME NOT NULL,
    `status` VARCHAR(32) NOT NULL DEFAULT 'Active',
    `subtotal` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `discount_total` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `tax_total` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `total_amount` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `notes` TEXT NULL,
    `converted_invoice_id` INT NULL,
    `converted_at` DATETIME NULL,
    `created_by` INT NULL,
    `is_deleted` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY `uq_proforma_uuid` (`proforma_uuid`),
    KEY `idx_proforma_customer_id` (`customer_id`),
    KEY `idx_proforma_warehouse_id` (`warehouse_id`),
    KEY `idx_proforma_status_deleted` (`status`, `is_deleted`),
    KEY `idx_proforma_converted_invoice` (`converted_invoice_id`),
    CONSTRAINT `fk_proforma_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE SET NULL,
    CONSTRAINT `fk_proforma_warehouse` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`) ON DELETE SET NULL,
    CONSTRAINT `fk_proforma_converted_invoice` FOREIGN KEY (`converted_invoice_id`) REFERENCES `invoices` (`invoice_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 5. Create proforma_invoice_items table
CREATE TABLE IF NOT EXISTS `proforma_invoice_items` (
    `id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `proforma_id` INT NOT NULL,
    `product_id` INT NOT NULL,
    `variant_id` INT NULL,
    `quantity` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `price` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `discount_percent` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `discount_amount` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `tax_percent` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `tax_amount` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `total` DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    `unit` VARCHAR(64) NULL,
    `hsn` VARCHAR(64) NULL,
    KEY `idx_proforma_items_proforma_id` (`proforma_id`),
    KEY `idx_proforma_items_product_id` (`product_id`),
    CONSTRAINT `fk_proforma_items_proforma` FOREIGN KEY (`proforma_id`) REFERENCES `proforma_invoices` (`proforma_id`) ON DELETE CASCADE,
    CONSTRAINT `fk_proforma_items_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
