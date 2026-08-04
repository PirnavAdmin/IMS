-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: localhost    Database: ims
-- ------------------------------------------------------
-- Server version	8.0.45

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `__efmigrationshistory`
--

DROP TABLE IF EXISTS `__efmigrationshistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `__efmigrationshistory` (
  `MigrationId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProductVersion` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`MigrationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `__efmigrationshistory`
--

LOCK TABLES `__efmigrationshistory` WRITE;
/*!40000 ALTER TABLE `__efmigrationshistory` DISABLE KEYS */;
INSERT INTO `__efmigrationshistory` VALUES ('20260427121016_InitialCreate','8.0.0'),('20260710181130_UpdateLoginHistory','8.0.0'),('20260711115855_AddAccountLockout','8.0.0'),('20260711131140_AddEmailVerification','8.0.0'),('20260713044929_AddPurchaseIndentModule','8.0.0'),('20260724142758_AddPendingUsers','8.0.0'),('20260730050421_AddPurchaseReturnModule','8.0.0'),('20260730074105_AddGrnNumber','8.0.0'),('20260731072247_AddLoginOtpSupport','8.0.0');
/*!40000 ALTER TABLE `__efmigrationshistory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attribute_values`
--

DROP TABLE IF EXISTS `attribute_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attribute_values` (
  `value_id` int NOT NULL AUTO_INCREMENT,
  `attribute_id` int DEFAULT NULL,
  `value` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`value_id`),
  KEY `attribute_id` (`attribute_id`),
  CONSTRAINT `attribute_values_ibfk_1` FOREIGN KEY (`attribute_id`) REFERENCES `attributes` (`attribute_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attribute_values`
--

LOCK TABLES `attribute_values` WRITE;
/*!40000 ALTER TABLE `attribute_values` DISABLE KEYS */;
/*!40000 ALTER TABLE `attribute_values` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attributes`
--

DROP TABLE IF EXISTS `attributes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attributes` (
  `attribute_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`attribute_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attributes`
--

LOCK TABLES `attributes` WRITE;
/*!40000 ALTER TABLE `attributes` DISABLE KEYS */;
/*!40000 ALTER TABLE `attributes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_logs` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `action` varchar(100) DEFAULT NULL,
  `module` varchar(100) DEFAULT NULL,
  `record_id` int DEFAULT NULL,
  `description` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `table_name` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=85 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_logs`
--

LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
INSERT INTO `audit_logs` VALUES (1,44,'CREATE_CATEGORY','Categories',1,'SK created form and gardens','2026-07-31 05:01:37','categories'),(2,44,'CREATE_SUBCATEGORY','Sub Categories',1,'SK created Garden tools','2026-07-31 05:02:01','sub_categories'),(3,44,'UPDATE_CATEGORY','Categories',1,'SK updated Form and Gardens','2026-07-31 05:02:14','categories'),(4,44,'UPDATE_CATEGORY','Categories',1,'SK updated Farm and Gardens','2026-07-31 05:02:33','categories'),(5,44,'CREATE_BRAND','Brands',1,'SK created Generic','2026-07-31 05:02:56','brands'),(6,44,'CREATE_PRODUCT','Products',1,'SK Product created: Heavy Duty Carbon Steel Sickle with Wooden Handle','2026-07-31 05:04:42','products'),(7,44,'CREATE_SUPPLIER','Suppliers',1,'SK Supplier created: Bharat Agricultural Tools Pvt. Ltd','2026-07-31 05:07:04','suppliers'),(8,44,'CREATE_CUSTOMER','Customers',1,'SK Customer created: suresh','2026-07-31 05:07:39','customers'),(9,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Created : IND-20260731-001','2026-07-31 05:27:27','purchase_indents'),(10,44,'APPROVE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Approved : IND-20260731-001','2026-07-31 05:27:47','purchase_indents'),(11,44,'CONVERT_PURCHASE_ORDER','PurchaseOrders',1,'SK Purchase Order created from IND-20260731-001','2026-07-31 05:28:01','purchase_orders'),(12,44,'CONVERT_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent IND-20260731-001 converted to Purchase Order PO-20260731-001','2026-07-31 05:28:01','purchase_indents'),(13,44,'APPROVE_PURCHASE_ORDER','Purchases',1,'SK Purchase Order PO-20260731-001 approved','2026-07-31 07:15:16','purchase_orders'),(14,44,'CREATE_GOODS_RECEIPT','Inventory',1,'SK created GRN-1','2026-07-31 07:15:40','goods_receipts'),(15,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',2,'SK Purchase Indent Created : IND-20260731-002','2026-07-31 07:32:38','purchase_indents'),(16,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Created : IND-20260731-001','2026-07-31 07:50:42','purchase_indents'),(17,44,'APPROVE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Approved : IND-20260731-001','2026-07-31 07:51:56','purchase_indents'),(18,44,'CONVERT_PURCHASE_ORDER','PurchaseOrders',1,'SK Purchase Order created from IND-20260731-001','2026-07-31 07:52:01','purchase_orders'),(19,44,'CONVERT_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent IND-20260731-001 converted to Purchase Order PO-20260731-001','2026-07-31 07:52:01','purchase_indents'),(20,44,'DELETE_PURCHASE_ORDER','Purchases',1,'SK Purchase Order PO-20260731-001 cancelled','2026-07-31 07:53:39','purchase_orders'),(21,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Created : IND-20260731-001','2026-07-31 07:55:16','purchase_indents'),(22,44,'APPROVE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Approved : IND-20260731-001','2026-07-31 07:55:22','purchase_indents'),(23,44,'CONVERT_PURCHASE_ORDER','PurchaseOrders',2,'SK Purchase Order created from IND-20260731-001','2026-07-31 07:55:28','purchase_orders'),(24,44,'CONVERT_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent IND-20260731-001 converted to Purchase Order PO-20260731-002','2026-07-31 07:55:28','purchase_indents'),(25,44,'APPROVE_PURCHASE_ORDER','Purchases',2,'SK Purchase Order PO-20260731-002 approved','2026-07-31 08:04:46','purchase_orders'),(26,44,'CREATE_GOODS_RECEIPT','Inventory',1,'SK created GRN-1','2026-07-31 08:04:46','goods_receipts'),(27,44,'APPROVE_PURCHASE_ORDER','Purchases',2,'SK Purchase Order PO-20260731-002 approved','2026-08-02 20:45:52','purchase_orders'),(28,44,'CREATE_GOODS_RECEIPT','Inventory',1,'SK created GRN-1','2026-08-02 20:45:53','goods_receipts'),(29,44,'APPROVE_PURCHASE_ORDER','Purchases',2,'SK Purchase Order PO-20260731-002 approved','2026-08-02 21:42:08','purchase_orders'),(30,44,'CREATE_GOODS_RECEIPT','Inventory',1,'SK created GRN-1','2026-08-02 21:42:09','goods_receipts'),(31,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',2,'SK Purchase Indent Created : IND-20260803-001','2026-08-02 21:51:56','purchase_indents'),(32,44,'APPROVE_PURCHASE_INDENT','PurchaseIndents',2,'SK Purchase Indent Approved : IND-20260803-001','2026-08-02 21:52:05','purchase_indents'),(33,44,'CONVERT_PURCHASE_ORDER','PurchaseOrders',3,'SK Purchase Order created from IND-20260803-001','2026-08-02 21:52:12','purchase_orders'),(34,44,'CONVERT_PURCHASE_INDENT','PurchaseIndents',2,'SK Purchase Indent IND-20260803-001 converted to Purchase Order PO-20260803-001','2026-08-02 21:52:12','purchase_indents'),(35,44,'APPROVE_PURCHASE_ORDER','Purchases',3,'SK Purchase Order PO-20260803-001 approved','2026-08-02 21:52:54','purchase_orders'),(36,44,'CREATE_GOODS_RECEIPT','Inventory',2,'SK created GRN-2','2026-08-02 21:52:55','goods_receipts'),(37,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Created : IND-20260803-001','2026-08-02 22:58:32','purchase_indents'),(38,44,'APPROVE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Approved : IND-20260803-001','2026-08-02 22:58:38','purchase_indents'),(39,44,'CONVERT_PURCHASE_ORDER','PurchaseOrders',1,'SK Purchase Order created from IND-20260803-001','2026-08-02 22:58:45','purchase_orders'),(40,44,'CONVERT_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent IND-20260803-001 converted to Purchase Order PO-20260803-001','2026-08-02 22:58:45','purchase_indents'),(41,44,'APPROVE_PURCHASE_ORDER','Purchases',1,'SK Purchase Order PO-20260803-001 approved','2026-08-02 23:02:06','purchase_orders'),(42,44,'CREATE_GOODS_RECEIPT','Inventory',1,'SK created GRN-1','2026-08-02 23:02:07','goods_receipts'),(43,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Created : IND-20260803-001','2026-08-03 01:41:00','purchase_indents'),(44,44,'APPROVE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Approved : IND-20260803-001','2026-08-03 01:41:07','purchase_indents'),(45,44,'CONVERT_PURCHASE_ORDER','PurchaseOrders',1,'SK Purchase Order created from IND-20260803-001','2026-08-03 01:41:13','purchase_orders'),(46,44,'CONVERT_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent IND-20260803-001 converted to Purchase Order PO-20260803-001','2026-08-03 01:41:13','purchase_indents'),(47,44,'APPROVE_PURCHASE_ORDER','Purchases',1,'SK Purchase Order PO-20260803-001 approved','2026-08-03 01:43:59','purchase_orders'),(48,44,'CREATE_GOODS_RECEIPT','Inventory',1,'SK created GRN-1','2026-08-03 01:44:00','goods_receipts'),(49,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',2,'SK Purchase Indent Created : IND-20260803-002','2026-08-03 02:12:31','purchase_indents'),(50,44,'APPROVE_PURCHASE_INDENT','PurchaseIndents',2,'SK Purchase Indent Approved : IND-20260803-002','2026-08-03 02:12:41','purchase_indents'),(51,44,'CONVERT_PURCHASE_ORDER','PurchaseOrders',2,'SK Purchase Order created from IND-20260803-002','2026-08-03 02:12:46','purchase_orders'),(52,44,'CONVERT_PURCHASE_INDENT','PurchaseIndents',2,'SK Purchase Indent IND-20260803-002 converted to Purchase Order PO-20260803-002','2026-08-03 02:12:46','purchase_indents'),(53,44,'APPROVE_PURCHASE_ORDER','Purchases',2,'SK Purchase Order PO-20260803-002 approved','2026-08-03 02:13:09','purchase_orders'),(54,44,'CREATE_GOODS_RECEIPT','Inventory',2,'SK created GRN-2','2026-08-03 02:13:10','goods_receipts'),(55,44,'CREATE_CATEGORY','Categories',1,'SK created Farm & Garden','2026-08-03 03:32:33','categories'),(56,44,'CREATE_SUBCATEGORY','Sub Categories',1,'SK created Special Farm Tools','2026-08-03 03:33:53','sub_categories'),(57,44,'CREATE_BRAND','Brands',1,'SK created Generic','2026-08-03 03:34:48','brands'),(58,44,'CREATE_PRODUCT','Products',1,'SK Product created: Made in India AV-5A Hand Wheel Hoe with Attachment','2026-08-03 03:38:19','products'),(59,44,'CREATE_BRAND','Brands',2,'SK created KSNM','2026-08-03 03:39:01','brands'),(60,44,'CREATE_PRODUCT','Products',2,'SK Product created: KSNM Direct Paddy Seeder 8-Row Manual Seeder with 20x20 cm Spacing Efficient Rice Planting Agricultural Tool','2026-08-03 03:41:23','products'),(61,44,'CREATE_SUPPLIER','Suppliers',1,'SK Supplier created: Bharat Agricultural Tools Pvt. Ltd','2026-08-03 03:42:43','suppliers'),(62,44,'CREATE_SUPPLIER','Suppliers',2,'SK Supplier created: Greenfield Agro Supplies','2026-08-03 03:43:50','suppliers'),(63,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Created : IND-20260803-001','2026-08-03 03:53:42','purchase_indents'),(64,44,'APPROVE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Approved : IND-20260803-001','2026-08-03 03:53:49','purchase_indents'),(65,44,'CONVERT_PURCHASE_ORDER','PurchaseOrders',1,'SK Purchase Order created from IND-20260803-001','2026-08-03 03:53:57','purchase_orders'),(66,44,'CONVERT_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent IND-20260803-001 converted to Purchase Order PO-20260803-001','2026-08-03 03:53:57','purchase_indents'),(67,44,'APPROVE_PURCHASE_ORDER','Purchases',1,'SK Purchase Order PO-20260803-001 approved','2026-08-03 03:57:55','purchase_orders'),(68,44,'CREATE_GOODS_RECEIPT','Inventory',1,'SK created GRN-1','2026-08-03 03:57:55','goods_receipts'),(69,44,'CREATE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Created : IND-20260804-001','2026-08-04 00:11:47','purchase_indents'),(70,44,'APPROVE_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent Approved : IND-20260804-001','2026-08-04 00:12:09','purchase_indents'),(71,44,'CONVERT_PURCHASE_ORDER','PurchaseOrders',1,'SK Purchase Order created from IND-20260804-001','2026-08-04 00:12:14','purchase_orders'),(72,44,'CONVERT_PURCHASE_INDENT','PurchaseIndents',1,'SK Purchase Indent IND-20260804-001 converted to Purchase Order PO-20260804-001','2026-08-04 00:12:14','purchase_indents'),(73,44,'APPROVE_PURCHASE_ORDER','Purchases',1,'SK Purchase Order PO-20260804-001 approved','2026-08-04 00:13:27','purchase_orders'),(74,44,'CREATE_GOODS_RECEIPT','Inventory',1,'SK created GRN-1','2026-08-04 00:13:28','goods_receipts'),(75,44,'CREATE','PurchaseReturn',1,'SK Purchase return PR-00001 created.','2026-08-04 00:17:44','purchase_returns'),(76,44,'STATUS_CHANGE','PurchaseReturn',1,'SK Return PR-00001 moved to \'Pending Approval\'.','2026-08-04 00:17:45','purchase_returns'),(77,44,'CREATE','PurchaseReturnInspection',1,'SK Inspection PIN-00001 created for return PR-00001.','2026-08-04 00:24:54','purchase_return_inspections'),(78,44,'STATUS_CHANGE','PurchaseReturn',1,'SK Return PR-00001 moved to \'Approved\'.','2026-08-04 00:43:19','purchase_returns'),(79,44,'STATUS_CHANGE','PurchaseReturnInspection',1,'SK Inspection PIN-00001 marked as Completed.','2026-08-04 00:44:00','purchase_return_inspections'),(80,44,'CREATE_CUSTOMER','Customers',1,'SK Customer created: ravikiran','2026-08-04 01:22:25','customers'),(81,44,'CREATE_INVOICE','Sales',1,'SK created INV-20260804-001','2026-08-04 01:24:03','invoices'),(82,44,'DELETE_INVOICE','Sales',1,'SK Invoice INV-20260804-001 cancelled','2026-08-04 01:28:07','invoices'),(83,44,'CREATE_INVOICE','Sales',2,'SK created INV-20260804-002','2026-08-04 01:33:42','invoices'),(84,44,'DELETE_INVOICE','Sales',2,'SK Invoice INV-20260804-002 cancelled','2026-08-04 01:58:33','invoices');
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `barcodes`
--

DROP TABLE IF EXISTS `barcodes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `barcodes` (
  `barcode_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int DEFAULT NULL,
  `code_value` varchar(255) DEFAULT NULL,
  `code_type` varchar(50) DEFAULT NULL,
  `image_url` text,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`barcode_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `barcodes`
--

LOCK TABLES `barcodes` WRITE;
/*!40000 ALTER TABLE `barcodes` DISABLE KEYS */;
/*!40000 ALTER TABLE `barcodes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bin_stock`
--

DROP TABLE IF EXISTS `bin_stock`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bin_stock` (
  `bin_stock_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `warehouse_id` int DEFAULT NULL,
  `bin_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT '0.00',
  PRIMARY KEY (`bin_stock_id`),
  UNIQUE KEY `product_id` (`product_id`,`variant_id`,`bin_id`),
  KEY `variant_id` (`variant_id`),
  KEY `warehouse_id` (`warehouse_id`),
  KEY `bin_id` (`bin_id`),
  CONSTRAINT `bin_stock_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `bin_stock_ibfk_2` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`),
  CONSTRAINT `bin_stock_ibfk_3` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`),
  CONSTRAINT `bin_stock_ibfk_4` FOREIGN KEY (`bin_id`) REFERENCES `bins` (`bin_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bin_stock`
--

LOCK TABLES `bin_stock` WRITE;
/*!40000 ALTER TABLE `bin_stock` DISABLE KEYS */;
INSERT INTO `bin_stock` VALUES (1,1,1,2,19,20.00);
/*!40000 ALTER TABLE `bin_stock` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bin_transfer_audits`
--

DROP TABLE IF EXISTS `bin_transfer_audits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bin_transfer_audits` (
  `bin_transfer_audit_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `variant_id` int DEFAULT NULL,
  `warehouse_id` int NOT NULL,
  `from_bin_id` int NOT NULL,
  `to_bin_id` int NOT NULL,
  `quantity` decimal(18,2) NOT NULL,
  `user_id` int DEFAULT NULL,
  `user_name` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`bin_transfer_audit_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bin_transfer_audits`
--

LOCK TABLES `bin_transfer_audits` WRITE;
/*!40000 ALTER TABLE `bin_transfer_audits` DISABLE KEYS */;
INSERT INTO `bin_transfer_audits` VALUES (1,316,NULL,10,11,12,10.00,12,'prasadmpk45@gmail.com','2026-06-04 10:04:48');
/*!40000 ALTER TABLE `bin_transfer_audits` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bins`
--

DROP TABLE IF EXISTS `bins`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bins` (
  `bin_id` int NOT NULL AUTO_INCREMENT,
  `warehouse_id` int DEFAULT NULL,
  `rack_id` int DEFAULT NULL,
  `bin_code` varchar(50) DEFAULT NULL,
  `capacity` decimal(10,2) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  PRIMARY KEY (`bin_id`),
  KEY `warehouse_id` (`warehouse_id`),
  KEY `rack_id` (`rack_id`),
  CONSTRAINT `bins_ibfk_1` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`),
  CONSTRAINT `bins_ibfk_2` FOREIGN KEY (`rack_id`) REFERENCES `racks` (`rack_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bins`
--

LOCK TABLES `bins` WRITE;
/*!40000 ALTER TABLE `bins` DISABLE KEYS */;
INSERT INTO `bins` VALUES (10,9,6,'BIN-X1',10.00,'active'),(11,10,7,'BIN-S1A',100.00,'active'),(12,10,7,'BIN-S1B',100.00,'active'),(13,10,8,'BIN-S2A',50.00,'active'),(14,4,9,'BIN-A1',100.00,'active'),(15,4,10,'BIN-A2',90.00,'active'),(19,2,6,'BIN-A1',100.00,'active'),(20,1,7,'BIN-A1',50.00,'active'),(21,2,6,'BIN-A2',50.00,'active');
/*!40000 ALTER TABLE `bins` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `brands`
--

DROP TABLE IF EXISTS `brands`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `brands` (
  `brand_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `description` text,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`brand_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `brands`
--

LOCK TABLES `brands` WRITE;
/*!40000 ALTER TABLE `brands` DISABLE KEYS */;
INSERT INTO `brands` VALUES (1,'Generic','( Made in India )',0),(2,'KSNM','',0);
/*!40000 ALTER TABLE `brands` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `category_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `parent_id` int DEFAULT NULL,
  `description` text,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`category_id`),
  KEY `parent_id` (`parent_id`),
  CONSTRAINT `categories_ibfk_1` FOREIGN KEY (`parent_id`) REFERENCES `categories` (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'Farm & Garden',NULL,'',0);
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `credit_notes`
--

DROP TABLE IF EXISTS `credit_notes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `credit_notes` (
  `credit_note_id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `customer_id` int NOT NULL,
  `credit_note_number` varchar(50) NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `used_amount` decimal(18,2) DEFAULT '0.00',
  `remaining_amount` decimal(18,2) DEFAULT '0.00',
  `status` varchar(50) DEFAULT 'Active',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`credit_note_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `credit_notes`
--

LOCK TABLES `credit_notes` WRITE;
/*!40000 ALTER TABLE `credit_notes` DISABLE KEYS */;
/*!40000 ALTER TABLE `credit_notes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_activity`
--

DROP TABLE IF EXISTS `customer_activity`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_activity` (
  `activity_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `activity_type` varchar(50) DEFAULT NULL,
  `description` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`activity_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `customer_activity_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=157 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_activity`
--

LOCK TABLES `customer_activity` WRITE;
/*!40000 ALTER TABLE `customer_activity` DISABLE KEYS */;
INSERT INTO `customer_activity` VALUES (11,8,'CREATE','Customer Rohith Sharma created','2026-05-20 12:44:27'),(12,8,'NOTE','Regular customer','2026-05-20 12:44:27'),(13,8,'INVOICE','Invoice INV-20260520-001 created','2026-05-20 12:48:51'),(14,8,'UPDATE','Customer Rohith Sharma updated','2026-05-20 13:01:50'),(15,8,'NOTE','Regular customer','2026-05-20 13:01:50'),(16,8,'INVOICE','Invoice INV-20260521-001 created','2026-05-20 23:22:20'),(17,8,'UPDATE','Customer Rohith Sharma updated','2026-05-26 07:27:15'),(18,8,'NOTE','Regular customer','2026-05-26 07:27:15'),(19,9,'CREATE','Customer Hardik pandya created','2026-05-26 10:13:31'),(20,10,'CREATE','Customer Jasprith Bumrah created','2026-05-26 10:15:05'),(21,11,'CREATE','Customer Tilak verma created','2026-05-26 10:16:08'),(22,12,'CREATE','Customer Naman dhir created','2026-05-26 10:17:12'),(23,13,'CREATE','Customer Quinton de kock created','2026-05-26 10:19:31'),(24,14,'CREATE','Customer Ryan reckolton created','2026-05-26 10:21:56'),(25,8,'UPDATE','Customer Rohith Sharma updated','2026-05-27 23:58:43'),(26,8,'NOTE','Regular customer','2026-05-27 23:58:43'),(27,15,'CREATE','Customer Deepaka Chahar created','2026-05-28 00:01:20'),(28,16,'CREATE','Customer Shardul Thakur created','2026-05-28 03:03:20'),(29,15,'STATUS','Customer status changed from Active to Inactive','2026-05-28 04:33:40'),(30,15,'STATUS','Customer status changed from Inactive to Active','2026-05-28 04:33:53'),(32,15,'STATUS','Customer status changed from Active to Inactive','2026-05-28 05:08:55'),(34,9,'STATUS','Customer status changed from Active to Inactive','2026-05-28 05:11:41'),(35,9,'STATUS','Customer status changed from Inactive to Active','2026-05-28 05:17:16'),(36,15,'STATUS','Customer status changed from Inactive to Active','2026-05-28 22:44:57'),(37,15,'STATUS','Customer status changed from Active to Inactive','2026-05-28 22:45:10'),(38,16,'STATUS','Customer status changed from Active to Inactive','2026-05-28 23:00:18'),(39,9,'STATUS','Customer status changed from Active to Inactive','2026-05-28 23:16:24'),(40,10,'STATUS','Customer status changed from Active to Inactive','2026-06-02 07:55:34'),(41,15,'STATUS','Customer status changed from Inactive to Active','2026-06-02 10:27:36'),(42,9,'STATUS','Customer status changed from Inactive to Active','2026-06-02 12:20:46'),(43,12,'STATUS','Customer status changed from Active to Inactive','2026-06-02 12:21:30'),(44,10,'STATUS','Customer status changed from Inactive to Active','2026-06-02 12:38:13'),(45,12,'STATUS','Customer status changed from Inactive to Active','2026-06-02 12:38:24'),(46,16,'STATUS','Customer status changed from Inactive to Active','2026-06-02 12:38:32'),(47,15,'STATUS','Customer status changed from Active to Inactive','2026-06-02 13:10:32'),(48,17,'CREATE','Customer Ramesh Kumar created','2026-06-03 00:18:49'),(49,17,'INVOICE','Invoice INV-20260603-001 created','2026-06-03 00:20:14'),(50,9,'INVOICE','Invoice INV-20260603-002 created','2026-06-03 03:03:06'),(51,11,'INVOICE','Invoice INV-20260605-001 created','2026-06-04 21:27:07'),(64,30,'CREATE','Customer QA Atomic Traders created','2026-06-05 04:03:18'),(65,31,'CREATE','Customer QA Atomic Traders created','2026-06-05 04:03:42'),(75,41,'CREATE','Customer MSD supply& trades created','2026-06-05 04:38:40'),(76,42,'CREATE','Customer virat logistics created','2026-06-05 04:40:14'),(97,15,'UPDATE','Customer Deepaka Chahar updated','2026-06-05 05:44:04'),(98,9,'INVOICE','Invoice INV-20260605-002 created','2026-06-05 09:28:49'),(99,14,'INVOICE','Invoice INV-20260605-003 created','2026-06-05 09:44:12'),(100,41,'INVOICE','Invoice INV-20260605-004 created','2026-06-05 09:55:26'),(101,12,'PAYMENT','Opening payment of 50.00 recorded for invoice INV-20260605-005','2026-06-05 10:16:08'),(102,12,'INVOICE','Invoice INV-20260605-005 created','2026-06-05 10:16:08'),(103,11,'PAYMENT','Opening payment of 100000.00 recorded for invoice INV-20260608-001','2026-06-08 00:57:46'),(104,11,'INVOICE','Invoice INV-20260608-001 created','2026-06-08 00:57:46'),(105,9,'PAYMENT','Opening payment of 50000.00 recorded for invoice INV-20260609-001','2026-06-09 07:02:37'),(106,9,'INVOICE','Invoice INV-20260609-001 created','2026-06-09 07:02:37'),(107,12,'PAYMENT','Opening payment of 100.00 recorded for invoice INV-20260611-001','2026-06-11 07:50:53'),(108,12,'INVOICE','Invoice INV-20260611-001 created','2026-06-11 07:50:53'),(109,10,'PAYMENT','Opening payment of 150.00 recorded for invoice INV-20260611-002','2026-06-11 07:56:45'),(110,10,'INVOICE','Invoice INV-20260611-002 created','2026-06-11 07:56:45'),(111,16,'PAYMENT','Opening payment of 80.00 recorded for invoice INV-20260611-003','2026-06-11 10:36:20'),(112,16,'INVOICE','Invoice INV-20260611-003 created','2026-06-11 10:36:20'),(113,14,'PAYMENT','Opening payment of 50000.00 recorded for invoice INV-20260612-001','2026-06-11 20:40:48'),(114,14,'INVOICE','Invoice INV-20260612-001 created','2026-06-11 20:40:48'),(115,42,'PAYMENT','Opening payment of 50000.00 recorded for invoice INV-20260616-001','2026-06-15 23:10:42'),(116,42,'INVOICE','Invoice INV-20260616-001 created','2026-06-15 23:10:42'),(117,9,'PAYMENT','Opening payment of 10000.00 recorded for invoice INV-20260618-001','2026-06-17 22:55:46'),(118,9,'INVOICE','Invoice INV-20260618-001 created','2026-06-17 22:55:46'),(119,15,'PAYMENT','Opening payment of 200000.00 recorded for invoice INV-20260622-001','2026-06-22 02:10:15'),(120,15,'INVOICE','Invoice INV-20260622-001 created','2026-06-22 02:10:15'),(121,1,'CREATE','Customer Rohith sharma created','2026-06-25 05:38:20'),(122,1,'PAYMENT','Opening payment of 1350.00 recorded for invoice INV-20260625-001','2026-06-25 06:24:41'),(123,1,'INVOICE','Invoice INV-20260625-001 created','2026-06-25 06:24:41'),(124,2,'CREATE','Customer ravi kiran created','2026-06-26 05:26:26'),(125,2,'PAYMENT','Opening payment of 1000.00 recorded for invoice INV-20260626-001','2026-06-26 05:35:22'),(126,2,'INVOICE','Invoice INV-20260626-001 created','2026-06-26 05:35:22'),(127,2,'PAYMENT','Opening payment of 1000.00 recorded for invoice INV-20260702-001','2026-07-01 22:43:34'),(128,2,'INVOICE','Invoice INV-20260702-001 created','2026-07-01 22:43:34'),(129,1,'INVOICE','Invoice INV-20260702-002 created','2026-07-01 23:54:17'),(130,3,'CREATE','Customer nandhu created','2026-07-01 23:56:25'),(131,3,'INVOICE','Invoice INV-20260702-003 created','2026-07-01 23:56:50'),(132,3,'PAYMENT','Opening payment of 500.00 recorded for invoice INV-20260702-004','2026-07-02 00:11:48'),(133,3,'INVOICE','Invoice INV-20260702-004 created','2026-07-02 00:11:48'),(134,3,'INVOICE','Invoice INV-20260703-001 created','2026-07-02 23:47:32'),(135,3,'INVOICE','Invoice INV-20260703-002 created','2026-07-03 00:04:23'),(136,2,'INVOICE','Invoice INV-20260706-001 created','2026-07-06 03:36:20'),(137,3,'INVOICE','Invoice INV-20260706-002 created','2026-07-06 03:55:45'),(138,3,'INVOICE','Invoice INV-20260706-003 created','2026-07-06 04:09:50'),(139,1,'INVOICE','Invoice INV-20260706-004 created','2026-07-06 04:11:00'),(140,1,'INVOICE','Invoice INV-20260706-005 created','2026-07-06 04:13:35'),(141,3,'INVOICE','Invoice INV-20260709-001 created','2026-07-09 00:02:56'),(142,2,'INVOICE','Invoice INV-20260714-001 created','2026-07-14 05:53:15'),(143,1,'INVOICE','Invoice INV-20260714-002 created','2026-07-14 06:10:10'),(144,4,'CREATE','Customer Shiva kumar G created','2026-07-15 05:24:16'),(145,4,'INVOICE','Invoice INV-20260715-001 created','2026-07-15 05:24:59'),(146,4,'INVOICE','Invoice INV-20260715-002 created','2026-07-15 05:43:53'),(147,4,'INVOICE','Invoice INV-20260715-003 created','2026-07-15 06:33:25'),(148,5,'CREATE','Customer nandhitha sri created','2026-07-21 04:08:59'),(149,5,'INVOICE','Invoice INV-20260721-001 created','2026-07-21 04:24:34'),(150,5,'INVOICE','Invoice INV-20260721-002 created','2026-07-21 04:55:29'),(151,6,'CREATE','Customer suresh created','2026-07-22 01:36:36'),(152,5,'INVOICE','Invoice INV-20260722-001 created','2026-07-22 03:22:29'),(153,1,'CREATE','Customer suresh created','2026-07-31 05:07:39'),(154,1,'CREATE','Customer ravikiran created','2026-08-04 01:22:25'),(155,1,'INVOICE','Invoice INV-20260804-001 created','2026-08-04 01:24:03'),(156,1,'INVOICE','Invoice INV-20260804-002 created','2026-08-04 01:33:42');
/*!40000 ALTER TABLE `customer_activity` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_addresses`
--

DROP TABLE IF EXISTS `customer_addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_addresses` (
  `address_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `address_type` enum('billing','shipping') DEFAULT 'billing',
  `address_line` text,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `pincode` varchar(20) DEFAULT NULL,
  `address_line2` varchar(255) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`address_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `customer_addresses_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_addresses`
--

LOCK TABLES `customer_addresses` WRITE;
/*!40000 ALTER TABLE `customer_addresses` DISABLE KEYS */;
INSERT INTO `customer_addresses` VALUES (13,15,'billing','2nd Street , Mumbai','Mumbai','Maharashtra','India','','',1);
/*!40000 ALTER TABLE `customer_addresses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_bank_details`
--

DROP TABLE IF EXISTS `customer_bank_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_bank_details` (
  `bank_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `account_name` varchar(150) DEFAULT NULL,
  `account_number` varchar(50) DEFAULT NULL,
  `bank_name` varchar(150) DEFAULT NULL,
  `ifsc_code` varchar(20) DEFAULT NULL,
  `branch` varchar(100) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`bank_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `customer_bank_details_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_bank_details`
--

LOCK TABLES `customer_bank_details` WRITE;
/*!40000 ALTER TABLE `customer_bank_details` DISABLE KEYS */;
INSERT INTO `customer_bank_details` VALUES (13,15,'Deepak Chahar','78765434549','State Bank Of India','SBIN0003028','ITI AIE MAHADEVAPUR',1),(14,2,'Prasad','20378218328','SBI','SBIN0000981','PATTIKONDA',1);
/*!40000 ALTER TABLE `customer_bank_details` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_contacts`
--

DROP TABLE IF EXISTS `customer_contacts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_contacts` (
  `contact_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `name` varchar(150) DEFAULT NULL,
  `designation` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `is_primary` tinyint(1) DEFAULT '0',
  `role` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`contact_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `customer_contacts_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_contacts`
--

LOCK TABLES `customer_contacts` WRITE;
/*!40000 ALTER TABLE `customer_contacts` DISABLE KEYS */;
INSERT INTO `customer_contacts` VALUES (13,15,'Deepaka Chahar','','7898235543','chahar@gmail.com',1,'Sales'),(14,2,'ravi kiran','','6798543876','ravikiran@gmail.com',1,'Sales');
/*!40000 ALTER TABLE `customer_contacts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_ledger`
--

DROP TABLE IF EXISTS `customer_ledger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_ledger` (
  `ledger_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `transaction_type` enum('invoice','payment','return','return_credit_note','return_refund','payment_edit','payment_void','invoice_reversal','invoice_cancel') DEFAULT NULL,
  `transaction_id` int DEFAULT NULL,
  `debit` decimal(12,2) DEFAULT '0.00',
  `credit` decimal(12,2) DEFAULT '0.00',
  `balance` decimal(12,2) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ledger_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `customer_ledger_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=129 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_ledger`
--

LOCK TABLES `customer_ledger` WRITE;
/*!40000 ALTER TABLE `customer_ledger` DISABLE KEYS */;
INSERT INTO `customer_ledger` VALUES (5,8,'invoice',14,149000.00,0.00,149000.00,'2026-05-20 12:48:51'),(8,8,'payment',9,0.00,50000.00,99000.00,'2026-05-20 21:50:38'),(9,8,'payment',10,0.00,99000.00,0.00,'2026-05-20 22:03:00'),(10,8,'invoice',15,74500.00,0.00,74500.00,'2026-05-20 23:22:20'),(11,17,'invoice',16,95000.00,95000.00,0.00,'2026-06-03 00:20:14'),(12,9,'invoice',17,285000.00,185000.00,100000.00,'2026-06-03 03:03:06'),(13,9,'payment',11,0.00,50000.00,50000.00,'2026-06-03 03:15:11'),(14,8,'payment',12,0.00,50000.00,24500.00,'2026-06-03 04:14:39'),(15,11,'invoice',18,600000.00,300000.00,300000.00,'2026-06-04 21:27:07'),(16,11,'payment',13,0.00,300000.00,0.00,'2026-06-04 21:32:48'),(17,9,'payment',14,0.00,50000.00,0.00,'2026-06-05 08:23:44'),(18,8,'payment',15,0.00,24500.00,0.00,'2026-06-05 08:26:04'),(19,9,'invoice',19,20.00,20.00,0.00,'2026-06-05 09:28:49'),(20,14,'invoice',20,375.00,100.00,275.00,'2026-06-05 09:44:12'),(21,14,'payment',16,0.00,100.00,175.00,'2026-06-05 09:46:08'),(22,14,'payment',17,0.00,175.00,0.00,'2026-06-05 09:48:35'),(23,41,'invoice',21,110000.00,50000.00,60000.00,'2026-06-05 09:55:26'),(24,12,'invoice',22,200.00,0.00,200.00,'2026-06-05 10:16:08'),(25,12,'payment',18,0.00,50.00,150.00,'2026-06-05 10:16:08'),(26,11,'invoice',23,345000.00,0.00,345000.00,'2026-06-08 00:57:46'),(27,11,'payment',19,0.00,100000.00,245000.00,'2026-06-08 00:57:46'),(28,11,'payment',20,0.00,50000.00,195000.00,'2026-06-08 01:00:52'),(29,11,'payment',21,0.00,95000.00,100000.00,'2026-06-08 01:02:01'),(30,11,'payment',22,0.00,100000.00,0.00,'2026-06-08 01:04:44'),(31,9,'invoice',24,540000.00,0.00,540000.00,'2026-06-09 07:02:37'),(32,9,'payment',23,0.00,50000.00,490000.00,'2026-06-09 07:02:37'),(33,9,'payment',24,0.00,100000.00,390000.00,'2026-06-09 07:05:40'),(34,9,'payment',25,0.00,390000.00,0.00,'2026-06-09 07:06:38'),(35,12,'invoice',25,375.00,0.00,525.00,'2026-06-11 07:50:53'),(36,12,'payment',26,0.00,100.00,425.00,'2026-06-11 07:50:53'),(37,10,'invoice',26,375.00,0.00,375.00,'2026-06-11 07:56:45'),(38,10,'payment',27,0.00,150.00,225.00,'2026-06-11 07:56:45'),(39,16,'invoice',27,200.00,0.00,200.00,'2026-06-11 10:36:20'),(40,16,'payment',28,0.00,80.00,120.00,'2026-06-11 10:36:20'),(41,16,'return_credit_note',8,0.00,60.00,60.00,'2026-06-11 12:19:21'),(42,16,'return_refund',8,60.00,0.00,60.00,'2026-06-11 12:23:12'),(43,14,'invoice',28,360000.00,0.00,360000.00,'2026-06-11 20:40:48'),(44,14,'payment',29,0.00,50000.00,310000.00,'2026-06-11 20:40:48'),(45,42,'invoice',29,990000.00,0.00,990000.00,'2026-06-15 23:10:42'),(46,42,'payment',30,0.00,50000.00,940000.00,'2026-06-15 23:10:42'),(47,42,'payment',31,0.00,940000.00,0.00,'2026-06-15 23:15:01'),(48,9,'invoice',30,875000.00,0.00,875000.00,'2026-06-17 22:55:46'),(49,9,'payment',32,0.00,10000.00,865000.00,'2026-06-17 22:55:46'),(50,9,'payment',33,0.00,865000.00,0.00,'2026-06-17 22:57:32'),(51,9,'return_credit_note',11,0.00,0.00,0.00,'2026-06-19 05:08:54'),(52,15,'invoice',31,200000.00,0.00,200000.00,'2026-06-22 02:10:15'),(53,15,'payment',34,0.00,200000.00,0.00,'2026-06-22 02:10:15'),(54,14,'payment_void',16,100.00,0.00,310100.00,'2026-06-24 02:59:32'),(55,8,'payment_void',15,24500.00,0.00,24500.00,'2026-06-24 02:59:32'),(56,11,'payment_void',13,300000.00,0.00,300000.00,'2026-06-24 02:59:32'),(57,8,'payment_void',10,99000.00,0.00,99000.00,'2026-06-24 02:59:32'),(58,9,'payment_void',11,50000.00,0.00,50000.00,'2026-06-24 02:59:32'),(61,12,'payment_void',18,50.00,0.00,475.00,'2026-06-24 02:59:32'),(62,12,'payment_void',26,100.00,0.00,525.00,'2026-06-24 02:59:32'),(63,11,'payment_void',19,100000.00,0.00,100000.00,'2026-06-24 02:59:32'),(65,9,'payment_void',14,50000.00,0.00,100000.00,'2026-06-24 02:59:32'),(66,10,'payment_void',27,150.00,0.00,375.00,'2026-06-24 02:59:32'),(68,11,'payment_void',20,50000.00,0.00,350000.00,'2026-06-24 02:59:32'),(69,9,'payment_void',25,390000.00,0.00,440000.00,'2026-06-24 02:59:32'),(70,16,'payment_void',28,80.00,0.00,140.00,'2026-06-24 02:59:32'),(71,11,'payment_void',22,100000.00,0.00,200000.00,'2026-06-24 02:59:32'),(72,14,'payment_void',17,175.00,0.00,310275.00,'2026-06-24 02:59:32'),(73,9,'payment_void',24,100000.00,0.00,200000.00,'2026-06-24 02:59:32'),(74,8,'payment_void',9,50000.00,0.00,74500.00,'2026-06-24 02:59:38'),(75,9,'payment_void',23,50000.00,0.00,250000.00,'2026-06-24 02:59:38'),(76,8,'payment_void',12,50000.00,0.00,124500.00,'2026-06-24 02:59:38'),(77,11,'payment_void',21,95000.00,0.00,295000.00,'2026-06-24 02:59:38'),(78,1,'invoice',1,1350.00,0.00,1350.00,'2026-06-25 06:24:41'),(79,1,'payment',35,0.00,1350.00,0.00,'2026-06-25 06:24:41'),(80,2,'invoice',2,6750.00,0.00,6750.00,'2026-06-26 05:35:22'),(81,2,'payment',36,0.00,1000.00,5750.00,'2026-06-26 05:35:22'),(82,2,'invoice',3,1350.00,0.00,7100.00,'2026-07-01 22:43:34'),(83,2,'payment',37,0.00,1000.00,6100.00,'2026-07-01 22:43:34'),(84,1,'invoice',4,1350.00,0.00,1350.00,'2026-07-01 23:54:17'),(85,3,'invoice',5,1350.00,0.00,1350.00,'2026-07-01 23:56:50'),(86,3,'invoice',6,1350.00,0.00,2700.00,'2026-07-02 00:11:48'),(87,3,'payment',38,0.00,500.00,2200.00,'2026-07-02 00:11:48'),(88,3,'payment',39,0.00,850.00,1350.00,'2026-07-02 00:13:51'),(89,3,'invoice',7,1350.00,0.00,2700.00,'2026-07-02 23:47:32'),(90,3,'invoice',8,66865.00,0.00,69565.00,'2026-07-03 00:04:23'),(91,2,'invoice',9,1274.40,0.00,7374.40,'2026-07-06 03:36:20'),(92,3,'invoice',10,3292.20,0.00,72857.20,'2026-07-06 03:55:45'),(93,3,'invoice',11,3292.20,0.00,76149.40,'2026-07-06 04:09:50'),(94,1,'invoice',12,3292.20,0.00,4642.20,'2026-07-06 04:11:00'),(95,1,'invoice',13,13804.82,0.00,18447.02,'2026-07-06 04:13:35'),(96,3,'invoice',14,3292.20,0.00,79441.60,'2026-07-09 00:02:56'),(97,2,'invoice',15,8850.00,0.00,16224.40,'2026-07-14 05:53:15'),(98,1,'invoice',16,1593.00,0.00,20040.02,'2026-07-14 06:10:10'),(99,1,'invoice_cancel',4,0.00,1350.00,18690.02,'2026-07-14 06:44:36'),(100,3,'invoice_cancel',5,0.00,1350.00,78091.60,'2026-07-14 06:44:56'),(101,2,'payment_void',36,1000.00,0.00,17224.40,'2026-07-14 06:46:41'),(103,1,'return_credit_note',4,0.00,1350.00,17340.02,'2026-07-15 05:19:13'),(104,4,'invoice',17,3186.00,0.00,3186.00,'2026-07-15 05:24:59'),(105,4,'return_credit_note',5,0.00,2700.00,486.00,'2026-07-15 05:26:35'),(106,4,'return_refund',5,2700.00,0.00,486.00,'2026-07-15 05:32:24'),(107,4,'invoice',18,24426.00,0.00,24912.00,'2026-07-15 05:43:53'),(108,4,'return_credit_note',6,0.00,24426.00,486.00,'2026-07-15 05:53:54'),(109,4,'return_refund',6,24426.00,0.00,486.00,'2026-07-15 05:53:55'),(110,3,'return_credit_note',7,0.00,1350.00,76741.60,'2026-07-15 06:18:24'),(111,3,'return_credit_note',8,0.00,2790.00,73951.60,'2026-07-15 06:18:55'),(112,4,'invoice',19,138048.20,0.00,138534.20,'2026-07-15 06:33:25'),(113,4,'return_credit_note',9,0.00,138048.20,486.00,'2026-07-15 06:35:28'),(114,4,'return_refund',9,138048.20,0.00,486.00,'2026-07-15 06:35:28'),(115,3,'return_credit_note',10,0.00,3292.20,70659.40,'2026-07-15 06:40:03'),(116,3,'return_credit_note',11,0.00,2790.00,67869.40,'2026-07-15 06:40:34'),(117,2,'return_credit_note',12,0.00,1274.40,15950.00,'2026-07-15 06:51:35'),(118,5,'invoice',20,3492.80,0.00,3492.80,'2026-07-21 04:24:34'),(119,5,'payment',40,0.00,1500.00,1992.80,'2026-07-21 04:27:25'),(120,5,'invoice',21,34928.00,0.00,36920.80,'2026-07-21 04:55:29'),(121,5,'payment',41,0.00,10000.00,26920.80,'2026-07-21 04:57:47'),(122,5,'payment',42,0.00,24928.00,1992.80,'2026-07-21 04:58:24'),(123,5,'invoice',22,12978.82,0.00,14971.62,'2026-07-22 03:22:29'),(124,1,'payment_void',35,1350.00,0.00,1350.00,'2026-08-02 22:23:09'),(125,1,'invoice',1,11851.92,0.00,11851.92,'2026-08-04 01:24:03'),(126,1,'invoice_cancel',1,0.00,11851.92,0.00,'2026-08-04 01:28:07'),(127,1,'invoice',2,3292.20,0.00,3292.20,'2026-08-04 01:33:42'),(128,1,'invoice_cancel',2,0.00,3292.20,0.00,'2026-08-04 01:58:33');
/*!40000 ALTER TABLE `customer_ledger` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_payment_terms`
--

DROP TABLE IF EXISTS `customer_payment_terms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_payment_terms` (
  `term_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `credit_days` int DEFAULT '0',
  `credit_limit` decimal(12,2) DEFAULT '0.00',
  `payment_mode` varchar(50) DEFAULT NULL,
  `notes` text,
  `payment_method` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`term_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `customer_payment_terms_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_payment_terms`
--

LOCK TABLES `customer_payment_terms` WRITE;
/*!40000 ALTER TABLE `customer_payment_terms` DISABLE KEYS */;
INSERT INTO `customer_payment_terms` VALUES (12,15,0,0.00,NULL,'','Bank Transfer'),(13,1,0,0.00,NULL,'','Bank Transfer'),(14,2,40,0.00,NULL,'','Bank Transfer'),(15,3,0,0.00,NULL,'','Bank Transfer'),(16,4,0,0.00,NULL,'','Bank Transfer'),(17,5,0,0.00,NULL,'','Bank Transfer'),(18,6,0,0.00,NULL,'','Bank Transfer'),(19,1,0,0.00,NULL,'','Bank Transfer'),(20,1,0,0.00,NULL,'','Bank Transfer');
/*!40000 ALTER TABLE `customer_payment_terms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_payments`
--

DROP TABLE IF EXISTS `customer_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_payments` (
  `payment_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int DEFAULT NULL,
  `invoice_id` int DEFAULT NULL,
  `amount` decimal(12,2) DEFAULT NULL,
  `payment_date` datetime DEFAULT NULL,
  `payment_method` varchar(50) DEFAULT NULL,
  `reference_number` varchar(100) DEFAULT NULL,
  `notes` text,
  `is_cancelled` tinyint(1) NOT NULL DEFAULT '0',
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` text,
  PRIMARY KEY (`payment_id`),
  KEY `customer_id` (`customer_id`),
  KEY `invoice_id` (`invoice_id`),
  CONSTRAINT `customer_payments_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`),
  CONSTRAINT `customer_payments_ibfk_2` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`invoice_id`)
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_payments`
--

LOCK TABLES `customer_payments` WRITE;
/*!40000 ALTER TABLE `customer_payments` DISABLE KEYS */;
INSERT INTO `customer_payments` VALUES (9,8,14,50000.00,'2026-05-21 00:00:00','UPI','ipi890987','',1,'2026-06-24 08:29:38',NULL),(10,8,14,99000.00,'2026-05-21 00:00:00','UPI','upi89765','',1,'2026-06-24 08:29:32',NULL),(11,9,17,50000.00,'2026-06-03 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:32',NULL),(12,8,15,50000.00,'2026-06-03 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:38',NULL),(13,11,18,300000.00,'2026-06-05 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:32',NULL),(14,9,17,50000.00,'2026-06-05 00:00:00','Cash','','',1,'2026-06-24 08:29:32',NULL),(15,8,15,24500.00,'2026-06-05 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:32',NULL),(16,14,20,100.00,'2026-06-05 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:32',NULL),(17,14,20,175.00,'2026-06-05 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:32',NULL),(18,12,22,50.00,'2026-06-05 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260605-005 creation.',1,'2026-06-24 08:29:32',NULL),(19,11,23,100000.00,'2026-06-08 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260608-001 creation.',1,'2026-06-24 08:29:32',NULL),(20,11,23,50000.00,'2026-06-08 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:32',NULL),(21,11,23,95000.00,'2026-06-08 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:38',NULL),(22,11,23,100000.00,'2026-06-08 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:32',NULL),(23,9,24,50000.00,'2026-06-09 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260609-001 creation.',1,'2026-06-24 08:29:38',NULL),(24,9,24,100000.00,'2026-06-09 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:32',NULL),(25,9,24,390000.00,'2026-06-09 00:00:00','Bank Transfer','','',1,'2026-06-24 08:29:32',NULL),(26,12,25,100.00,'2026-06-11 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260611-001 creation.',1,'2026-06-24 08:29:32',NULL),(27,10,26,150.00,'2026-06-11 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260611-002 creation.',1,'2026-06-24 08:29:32',NULL),(28,16,27,80.00,'2026-06-11 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260611-003 creation.',1,'2026-06-24 08:29:32',NULL),(29,14,28,50000.00,'2026-06-12 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260612-001 creation.',0,NULL,NULL),(30,42,29,50000.00,'2026-06-16 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260616-001 creation.',0,NULL,NULL),(31,42,29,940000.00,'2026-06-16 00:00:00','Bank Transfer','','',0,NULL,NULL),(32,9,30,10000.00,'2026-06-18 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260618-001 creation.',0,NULL,NULL),(33,9,30,865000.00,'2026-06-18 00:00:00','Bank Transfer','','',0,NULL,NULL),(34,15,31,200000.00,'2026-06-22 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260622-001 creation.',0,NULL,NULL),(35,1,1,1350.00,'2026-06-25 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260625-001 creation.',1,'2026-08-03 03:53:09',NULL),(36,2,2,1000.00,'2026-06-26 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260626-001 creation.',1,'2026-07-14 12:16:41',NULL),(37,2,3,1000.00,'2026-07-02 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260702-001 creation.',0,NULL,NULL),(38,3,6,500.00,'2026-07-02 00:00:00','Bank Transfer',NULL,'Opening payment recorded during invoice INV-20260702-004 creation.',0,NULL,NULL),(39,3,6,850.00,'2026-07-02 00:00:00','Bank Transfer','','',0,NULL,NULL),(40,5,20,1500.00,'2026-07-21 00:00:00','Bank Transfer','','',0,NULL,NULL),(41,5,21,10000.00,'2026-07-21 00:00:00','Bank Transfer','','',0,NULL,NULL),(42,5,21,24928.00,'2026-07-21 00:00:00','Bank Transfer','','',0,NULL,NULL);
/*!40000 ALTER TABLE `customer_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_return_adjustments`
--

DROP TABLE IF EXISTS `customer_return_adjustments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_return_adjustments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `customer_id` int DEFAULT NULL,
  `invoice_id` int DEFAULT NULL,
  `adjustment_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Completed',
  `notes` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_customer_return_adjustments_return_id` (`return_id`),
  KEY `ix_customer_return_adjustments_customer_id` (`customer_id`),
  KEY `ix_customer_return_adjustments_invoice_id` (`invoice_id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_return_adjustments`
--

LOCK TABLES `customer_return_adjustments` WRITE;
/*!40000 ALTER TABLE `customer_return_adjustments` DISABLE KEYS */;
INSERT INTO `customer_return_adjustments` VALUES (1,8,16,27,'Invoice Adjustment',60.00,'Completed','Adjusted invoice INV-20260611-003 for return RET-008.','2026-06-11 17:49:21'),(2,8,16,27,'Credit Note',60.00,'Completed','Credit note created for return RET-008.','2026-06-11 17:49:21'),(3,8,16,27,'Refund',60.00,'Completed','refundedd','2026-06-11 17:53:12'),(4,11,9,30,'Invoice Adjustment',0.00,'Completed','Adjusted invoice INV-20260618-001 for return RET-011.','2026-06-19 10:38:54'),(5,11,9,30,'Credit Note',0.00,'Completed','Credit note created for return RET-011.','2026-06-19 10:38:54'),(6,4,1,16,'Invoice Adjustment',1350.00,'Completed','Adjusted invoice INV-20260714-002 for return RET-004.','2026-07-15 10:49:13'),(7,4,1,16,'Credit Note',1350.00,'Completed','Credit note created for return RET-004.','2026-07-15 10:49:13'),(8,5,4,17,'Invoice Adjustment',2700.00,'Completed','Adjusted invoice INV-20260715-001 for return RET-005.','2026-07-15 10:56:35'),(9,5,4,17,'Credit Note',2700.00,'Completed','Credit note created for return RET-005.','2026-07-15 10:56:35'),(10,5,4,17,'Refund',2700.00,'Completed','Refund processed via Return Details','2026-07-15 11:02:24'),(11,6,4,18,'Invoice Adjustment',24426.00,'Completed','Adjusted invoice INV-20260715-002 for return RET-006.','2026-07-15 11:23:54'),(12,6,4,18,'Credit Note',24426.00,'Completed','Credit note created for return RET-006.','2026-07-15 11:23:54'),(13,6,4,18,'Refund',24426.00,'Completed','Refund processed against invoice INV-20260715-002.','2026-07-15 11:23:55'),(14,7,3,7,'Invoice Adjustment',1350.00,'Completed','Adjusted invoice INV-20260703-001 for return RET-007.','2026-07-15 11:48:24'),(15,7,3,7,'Credit Note',1350.00,'Completed','Credit note created for return RET-007.','2026-07-15 11:48:24'),(16,8,3,8,'Invoice Adjustment',2790.00,'Completed','Adjusted invoice INV-20260703-002 for return RET-008.','2026-07-15 11:48:55'),(17,8,3,8,'Credit Note',2790.00,'Completed','Credit note created for return RET-008.','2026-07-15 11:48:55'),(18,9,4,19,'Invoice Adjustment',138048.20,'Completed','Adjusted invoice INV-20260715-003 for return RET-009.','2026-07-15 12:05:28'),(19,9,4,19,'Credit Note',138048.20,'Completed','Credit note created for return RET-009.','2026-07-15 12:05:28'),(20,9,4,19,'Refund',138048.20,'Completed','Refund processed against invoice INV-20260715-003.','2026-07-15 12:05:28'),(21,10,3,10,'Invoice Adjustment',3292.20,'Completed','Adjusted invoice INV-20260706-002 for return RET-010.','2026-07-15 12:10:03'),(22,10,3,10,'Credit Note',3292.20,'Completed','Credit note created for return RET-010.','2026-07-15 12:10:03'),(23,10,3,10,'Exchange Refund Due',1942.20,'Pending','Settlement for exchange EXC-009.','2026-07-15 12:10:04'),(24,11,3,8,'Invoice Adjustment',2790.00,'Completed','Adjusted invoice INV-20260703-002 for return RET-011.','2026-07-15 12:10:34'),(25,11,3,8,'Credit Note',2790.00,'Completed','Credit note created for return RET-011.','2026-07-15 12:10:34'),(26,11,3,8,'Exchange Refund Due',1440.00,'Pending','Settlement for exchange EXC-010.','2026-07-15 12:10:35'),(27,12,2,9,'Invoice Adjustment',1274.40,'Completed','Adjusted invoice INV-20260706-001 for return RET-012.','2026-07-15 12:21:35'),(28,12,2,9,'Credit Note',1274.40,'Completed','Credit note created for return RET-012.','2026-07-15 12:21:35'),(29,12,2,9,'Exchange Collection Due',1515.60,'Pending','Settlement for exchange EXC-011.','2026-07-15 12:21:35');
/*!40000 ALTER TABLE `customer_return_adjustments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customers`
--

DROP TABLE IF EXISTS `customers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customers` (
  `customer_id` int NOT NULL AUTO_INCREMENT,
  `customer_code` varchar(50) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `gst_number` varchar(50) DEFAULT NULL,
  `pan_number` varchar(20) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `company` varchar(150) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `credit_limit` decimal(12,2) DEFAULT '0.00',
  `outstanding_balance` decimal(12,2) DEFAULT '0.00',
  PRIMARY KEY (`customer_id`),
  UNIQUE KEY `customer_code` (`customer_code`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customers`
--

LOCK TABLES `customers` WRITE;
/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
INSERT INTO `customers` VALUES (1,'CUST-000001','ravikiran','','','9856345678','','active','2026-08-04 01:22:25','2026-08-04 01:58:33','','',0.00,0.00);
/*!40000 ALTER TABLE `customers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cycle_counts`
--

DROP TABLE IF EXISTS `cycle_counts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cycle_counts` (
  `cycle_id` int NOT NULL AUTO_INCREMENT,
  `warehouse_id` int DEFAULT NULL,
  `frequency` enum('daily','weekly','monthly') DEFAULT NULL,
  `last_run` date DEFAULT NULL,
  `next_run` date DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  PRIMARY KEY (`cycle_id`),
  KEY `warehouse_id` (`warehouse_id`),
  CONSTRAINT `cycle_counts_ibfk_1` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cycle_counts`
--

LOCK TABLES `cycle_counts` WRITE;
/*!40000 ALTER TABLE `cycle_counts` DISABLE KEYS */;
/*!40000 ALTER TABLE `cycle_counts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `damages`
--

DROP TABLE IF EXISTS `damages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `damages` (
  `damage_id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `inspection_id` int DEFAULT NULL,
  `product_id` int NOT NULL,
  `damage_quantity` int NOT NULL DEFAULT '1',
  `sku` varchar(100) DEFAULT NULL,
  `damage_type` varchar(100) DEFAULT NULL,
  `severity` varchar(50) DEFAULT NULL,
  `action_taken` varchar(100) DEFAULT NULL,
  `assessed_by` varchar(150) DEFAULT NULL,
  `remarks` text,
  `status` varchar(50) DEFAULT 'Pending',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`damage_id`),
  KEY `fk_damage_return` (`return_id`),
  KEY `fk_damage_inspection` (`inspection_id`),
  CONSTRAINT `fk_damage_inspection` FOREIGN KEY (`inspection_id`) REFERENCES `inspections` (`inspection_id`) ON DELETE SET NULL,
  CONSTRAINT `fk_damage_return` FOREIGN KEY (`return_id`) REFERENCES `sales_returns` (`return_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `damages`
--

LOCK TABLES `damages` WRITE;
/*!40000 ALTER TABLE `damages` DISABLE KEYS */;
/*!40000 ALTER TABLE `damages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exchanges`
--

DROP TABLE IF EXISTS `exchanges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exchanges` (
  `ExchangeId` int NOT NULL AUTO_INCREMENT,
  `ReturnId` int NOT NULL,
  `CustomerId` int NOT NULL,
  `OldProductId` int NOT NULL,
  `OldQty` decimal(18,2) NOT NULL,
  `OldProductValue` decimal(18,2) NOT NULL,
  `NewProductId` int NOT NULL,
  `NewQty` decimal(18,2) NOT NULL,
  `NewProductValue` decimal(18,2) NOT NULL,
  `DifferenceAmount` decimal(18,2) NOT NULL,
  `SettlementType` varchar(50) DEFAULT NULL,
  `SettlementAmount` decimal(18,2) DEFAULT NULL,
  `Status` varchar(50) DEFAULT 'Pending',
  `CreatedAt` datetime DEFAULT CURRENT_TIMESTAMP,
  `UpdatedAt` datetime DEFAULT NULL,
  PRIMARY KEY (`ExchangeId`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exchanges`
--

LOCK TABLES `exchanges` WRITE;
/*!40000 ALTER TABLE `exchanges` DISABLE KEYS */;
INSERT INTO `exchanges` VALUES (2,1,1,1,1.00,0.00,2,1.00,0.00,0.00,'Collect',5000.00,'Approved','2026-06-19 09:05:43','2026-06-19 09:07:27'),(3,11,9,331,1.00,0.00,331,1.00,0.00,0.00,'No Adjustment',0.00,'Completed','2026-06-19 10:39:39','2026-06-19 10:47:47'),(4,1,1,1,1.00,0.00,1,1.00,0.00,0.00,'Collect',0.00,'Approved','2026-06-29 11:53:32','2026-07-10 11:38:49'),(5,0,0,0,0.00,0.00,0,0.00,0.00,0.00,NULL,0.00,'Pending','2026-06-29 11:53:35',NULL),(6,2,1,3,1.00,0.00,3,1.00,0.00,0.00,'None',0.00,'Approved','2026-06-29 12:01:09','2026-07-14 06:14:49'),(7,2,1,3,1.00,0.00,1,1.00,0.00,0.00,'Refund',10349.00,'Approved','2026-07-10 13:53:12','2026-07-10 13:53:45'),(8,2,1,2,1.00,0.00,3,1.00,0.00,0.00,'Collect',8909.00,'Pending','2026-07-14 06:15:51',NULL),(9,10,3,2,1.00,3292.20,1,1.00,1350.00,1942.20,'Refund',1942.20,'Approved','2026-07-15 12:10:04',NULL),(10,11,3,2,1.00,2790.00,1,1.00,1350.00,1440.00,'Refund',1440.00,'Completed','2026-07-15 12:10:35','2026-07-15 12:26:13'),(11,12,2,1,1.00,1274.40,2,1.00,2790.00,1515.60,'Collect',1515.60,'Completed','2026-07-15 12:21:35','2026-07-15 12:25:09');
/*!40000 ALTER TABLE `exchanges` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `goods_receipt_items`
--

DROP TABLE IF EXISTS `goods_receipt_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `goods_receipt_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `grn_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `quantity_received` decimal(10,2) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `grn_id` (`grn_id`),
  CONSTRAINT `goods_receipt_items_ibfk_1` FOREIGN KEY (`grn_id`) REFERENCES `goods_receipts` (`grn_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `goods_receipt_items`
--

LOCK TABLES `goods_receipt_items` WRITE;
/*!40000 ALTER TABLE `goods_receipt_items` DISABLE KEYS */;
INSERT INTO `goods_receipt_items` VALUES (1,1,1,NULL,20.00,2000.00);
/*!40000 ALTER TABLE `goods_receipt_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `goods_receipts`
--

DROP TABLE IF EXISTS `goods_receipts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `goods_receipts` (
  `grn_id` int NOT NULL AUTO_INCREMENT,
  `po_id` int DEFAULT NULL,
  `supplier_id` int DEFAULT NULL,
  `warehouse_id` int DEFAULT NULL,
  `receipt_date` datetime DEFAULT NULL,
  `status` enum('pending','completed') DEFAULT 'pending',
  `notes` text,
  `is_cancelled` tinyint(1) NOT NULL DEFAULT '0',
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` text,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `grn_number` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`grn_id`),
  UNIQUE KEY `IX_goods_receipts_grn_number` (`grn_number`),
  KEY `po_id` (`po_id`),
  KEY `supplier_id` (`supplier_id`),
  CONSTRAINT `goods_receipts_ibfk_1` FOREIGN KEY (`po_id`) REFERENCES `purchase_orders` (`po_id`),
  CONSTRAINT `goods_receipts_ibfk_2` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `goods_receipts`
--

LOCK TABLES `goods_receipts` WRITE;
/*!40000 ALTER TABLE `goods_receipts` DISABLE KEYS */;
INSERT INTO `goods_receipts` VALUES (1,1,2,2,'2026-08-04 00:00:00','completed','',0,NULL,NULL,0,NULL,NULL,'GRN-000001');
/*!40000 ALTER TABLE `goods_receipts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inspections`
--

DROP TABLE IF EXISTS `inspections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inspections` (
  `inspection_id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `inspector_name` varchar(150) DEFAULT NULL,
  `inspection_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `product_condition` varchar(100) DEFAULT NULL,
  `decision` varchar(100) DEFAULT NULL,
  `final_action` varchar(100) DEFAULT NULL,
  `remarks` text,
  `photo_path` varchar(500) DEFAULT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'Pending',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`inspection_id`),
  KEY `fk_inspection_return` (`return_id`),
  CONSTRAINT `fk_inspection_return` FOREIGN KEY (`return_id`) REFERENCES `sales_returns` (`return_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inspections`
--

LOCK TABLES `inspections` WRITE;
/*!40000 ALTER TABLE `inspections` DISABLE KEYS */;
/*!40000 ALTER TABLE `inspections` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoice_items`
--

DROP TABLE IF EXISTS `invoice_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoice_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `invoice_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `total` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `invoice_id` (`invoice_id`),
  KEY `product_id` (`product_id`),
  KEY `variant_id` (`variant_id`),
  CONSTRAINT `invoice_items_ibfk_1` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`invoice_id`),
  CONSTRAINT `invoice_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `invoice_items_ibfk_3` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoice_items`
--

LOCK TABLES `invoice_items` WRITE;
/*!40000 ALTER TABLE `invoice_items` DISABLE KEYS */;
INSERT INTO `invoice_items` VALUES (1,1,1,NULL,1.00,1350.00,1350.00),(2,2,1,NULL,5.00,1350.00,6750.00),(3,3,1,NULL,1.00,1350.00,1350.00),(4,4,1,NULL,1.00,1350.00,1350.00),(5,5,1,NULL,1.00,1350.00,1350.00),(6,6,1,NULL,1.00,1350.00,1350.00),(7,7,1,NULL,1.00,1350.00,1350.00),(8,8,2,NULL,3.00,2790.00,8370.00),(9,8,3,NULL,5.00,11699.00,58495.00),(10,9,1,NULL,1.00,1274.40,1274.40),(11,10,2,NULL,1.00,3292.20,3292.20),(12,11,2,NULL,1.00,3292.20,3292.20),(13,12,2,NULL,1.00,3292.20,3292.20),(14,13,3,NULL,1.00,13804.82,13804.82),(15,14,2,NULL,1.00,3292.20,3292.20),(16,15,4,NULL,5.00,1770.00,8850.00),(17,16,1,NULL,1.00,1593.00,1593.00),(18,17,1,NULL,2.00,1593.00,3186.00),(19,18,2,NULL,5.00,3292.20,16461.00),(20,18,1,NULL,5.00,1593.00,7965.00),(21,19,3,NULL,10.00,13804.82,138048.20),(22,20,5,NULL,1.00,3492.80,3492.80),(23,21,5,NULL,10.00,3492.80,34928.00),(24,22,6,NULL,1.00,12978.82,12978.82),(25,1,1,NULL,4.00,2962.98,11851.92),(26,2,1,NULL,1.00,3292.20,3292.20);
/*!40000 ALTER TABLE `invoice_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoices`
--

DROP TABLE IF EXISTS `invoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoices` (
  `invoice_id` int NOT NULL AUTO_INCREMENT,
  `so_id` int DEFAULT NULL,
  `customer_id` int DEFAULT NULL,
  `invoice_number` varchar(100) DEFAULT NULL,
  `invoice_date` datetime DEFAULT NULL,
  `due_date` date DEFAULT NULL,
  `status` varchar(32) NOT NULL DEFAULT 'Sent',
  `total_amount` decimal(12,2) DEFAULT NULL,
  `paid_amount` decimal(12,2) DEFAULT '0.00',
  `balance_amount` decimal(12,2) DEFAULT NULL,
  `is_cancelled` tinyint(1) NOT NULL DEFAULT '0',
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` text,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`invoice_id`),
  UNIQUE KEY `invoice_number` (`invoice_number`),
  KEY `so_id` (`so_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `invoices_ibfk_1` FOREIGN KEY (`so_id`) REFERENCES `sales_orders` (`so_id`),
  CONSTRAINT `invoices_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoices`
--

LOCK TABLES `invoices` WRITE;
/*!40000 ALTER TABLE `invoices` DISABLE KEYS */;
INSERT INTO `invoices` VALUES (1,NULL,1,'INV-20260804-001','2026-08-04 00:00:00','2026-08-19','Cancelled',11851.92,0.00,11851.92,1,'2026-08-04 06:58:07',NULL,0,NULL,NULL),(2,NULL,1,'INV-20260804-002','2026-08-04 00:00:00','2026-08-19','Cancelled',3292.20,0.00,3292.20,1,'2026-08-04 07:28:33',NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `invoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `location_movements`
--

DROP TABLE IF EXISTS `location_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `location_movements` (
  `movement_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `warehouse_id` int DEFAULT NULL,
  `from_bin_id` int DEFAULT NULL,
  `to_bin_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  `movement_date` datetime DEFAULT NULL,
  PRIMARY KEY (`movement_id`),
  KEY `product_id` (`product_id`),
  KEY `variant_id` (`variant_id`),
  KEY `warehouse_id` (`warehouse_id`),
  KEY `from_bin_id` (`from_bin_id`),
  KEY `to_bin_id` (`to_bin_id`),
  CONSTRAINT `location_movements_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `location_movements_ibfk_2` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`),
  CONSTRAINT `location_movements_ibfk_3` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`),
  CONSTRAINT `location_movements_ibfk_4` FOREIGN KEY (`from_bin_id`) REFERENCES `bins` (`bin_id`),
  CONSTRAINT `location_movements_ibfk_5` FOREIGN KEY (`to_bin_id`) REFERENCES `bins` (`bin_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `location_movements`
--

LOCK TABLES `location_movements` WRITE;
/*!40000 ALTER TABLE `location_movements` DISABLE KEYS */;
/*!40000 ALTER TABLE `location_movements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `login_history`
--

DROP TABLE IF EXISTS `login_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `login_history` (
  `LoginHistoryId` int NOT NULL AUTO_INCREMENT,
  `UserId` int NOT NULL,
  `LoginTime` datetime DEFAULT CURRENT_TIMESTAMP,
  `DeviceInfo` varchar(255) DEFAULT NULL,
  `IpAddress` varchar(100) DEFAULT NULL,
  `LogoutTime` datetime DEFAULT NULL,
  `Browser` varchar(100) DEFAULT NULL,
  `OperatingSystem` varchar(100) DEFAULT NULL,
  `LogoutType` varchar(50) DEFAULT NULL,
  `IsCurrentSession` bit(1) NOT NULL DEFAULT b'0',
  PRIMARY KEY (`LoginHistoryId`),
  KEY `UserId` (`UserId`),
  CONSTRAINT `login_history_ibfk_1` FOREIGN KEY (`UserId`) REFERENCES `users` (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=1788 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `login_history`
--

LOCK TABLES `login_history` WRITE;
/*!40000 ALTER TABLE `login_history` DISABLE KEYS */;
INSERT INTO `login_history` VALUES (1060,44,'2026-07-11 13:48:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1061,44,'2026-07-11 13:56:21','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1063,44,'2026-07-11 14:10:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1064,44,'2026-07-11 14:11:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1067,44,'2026-07-11 16:46:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1068,44,'2026-07-11 17:01:35','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1069,44,'2026-07-11 17:21:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1070,44,'2026-07-11 17:39:51','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1071,44,'2026-07-12 04:22:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1072,44,'2026-07-12 10:23:32','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1073,44,'2026-07-12 10:37:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-12 10:38:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1074,44,'2026-07-12 10:38:57','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1075,44,'2026-07-12 11:18:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1076,44,'2026-07-12 12:30:40','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1077,44,'2026-07-12 13:06:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1078,44,'2026-07-12 13:43:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1079,44,'2026-07-12 14:54:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1080,44,'2026-07-12 15:29:40','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1081,44,'2026-07-12 15:55:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1082,44,'2026-07-12 16:26:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1083,44,'2026-07-12 16:53:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1084,44,'2026-07-12 18:14:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1085,44,'2026-07-12 19:01:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1086,44,'2026-07-12 19:05:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1087,44,'2026-07-12 19:20:53','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1088,44,'2026-07-13 04:03:43','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:04:32','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1089,44,'2026-07-13 04:04:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:59:58','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1090,44,'2026-07-13 04:08:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:59:58','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1091,44,'2026-07-13 04:41:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:59:58','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1092,44,'2026-07-13 04:41:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:59:58','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1093,44,'2026-07-13 04:41:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-13 04:59:58','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1094,44,'2026-07-13 04:51:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:59:58','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1095,44,'2026-07-13 04:57:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-13 04:59:58','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1096,44,'2026-07-13 04:59:49','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-13 04:59:58','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1097,44,'2026-07-13 05:00:01','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1098,44,'2026-07-13 05:00:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1099,44,'2026-07-13 05:37:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1100,44,'2026-07-13 05:59:17','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1101,44,'2026-07-13 06:03:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1102,44,'2026-07-13 06:07:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1103,44,'2026-07-13 06:35:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1104,44,'2026-07-13 06:36:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1105,44,'2026-07-13 06:46:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1106,44,'2026-07-13 06:53:28','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1107,44,'2026-07-13 08:57:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1108,44,'2026-07-13 09:06:22','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1109,44,'2026-07-13 09:12:35','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1110,44,'2026-07-13 09:14:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1111,44,'2026-07-13 09:41:21','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1112,44,'2026-07-13 09:52:17','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1113,44,'2026-07-13 10:13:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1114,44,'2026-07-13 10:16:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1115,44,'2026-07-13 10:22:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1116,44,'2026-07-13 10:23:35','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1117,44,'2026-07-13 10:33:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1118,44,'2026-07-13 10:43:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1119,44,'2026-07-13 10:43:26','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1120,44,'2026-07-13 10:43:43','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1121,44,'2026-07-13 10:48:59','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1122,44,'2026-07-13 10:49:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1125,44,'2026-07-13 11:00:53','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1127,44,'2026-07-13 11:04:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1128,44,'2026-07-13 11:05:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1129,44,'2026-07-13 11:26:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1130,44,'2026-07-13 11:26:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1132,44,'2026-07-13 11:26:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1133,44,'2026-07-13 11:58:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1135,44,'2026-07-13 12:16:21','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1136,44,'2026-07-13 12:32:25','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1150,44,'2026-07-14 03:31:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1152,44,'2026-07-14 03:54:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1154,44,'2026-07-14 04:39:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1156,44,'2026-07-14 05:12:36','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1158,44,'2026-07-14 05:24:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1160,44,'2026-07-14 06:02:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1162,44,'2026-07-14 06:17:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1165,44,'2026-07-14 08:00:51','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1166,44,'2026-07-14 08:25:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1169,44,'2026-07-14 09:07:09','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1173,44,'2026-07-14 09:44:53','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1175,44,'2026-07-14 09:59:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1177,44,'2026-07-14 10:42:43','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1178,44,'2026-07-14 10:58:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1180,44,'2026-07-14 11:15:47','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1181,44,'2026-07-14 11:31:53','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1183,44,'2026-07-14 11:49:32','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1186,44,'2026-07-14 12:13:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1187,44,'2026-07-14 12:33:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1189,44,'2026-07-14 13:45:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1191,44,'2026-07-14 14:03:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1193,44,'2026-07-14 14:20:21','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1199,44,'2026-07-14 14:33:02','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1208,44,'2026-07-15 03:04:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1209,44,'2026-07-15 03:41:25','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1212,44,'2026-07-15 04:45:59','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1214,44,'2026-07-15 05:02:26','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1216,44,'2026-07-15 05:21:49','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1218,44,'2026-07-15 05:49:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1219,44,'2026-07-15 06:38:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1220,44,'2026-07-15 06:59:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1222,44,'2026-07-15 07:14:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1223,44,'2026-07-15 07:33:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1224,44,'2026-07-15 07:48:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1225,44,'2026-07-15 08:05:17','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1228,44,'2026-07-15 09:02:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1229,44,'2026-07-15 09:12:36','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1231,44,'2026-07-15 09:19:25','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1232,44,'2026-07-15 09:19:47','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1234,44,'2026-07-15 09:44:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1236,44,'2026-07-15 09:53:40','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1238,44,'2026-07-15 09:57:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1239,44,'2026-07-15 10:13:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1240,44,'2026-07-15 10:13:28','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1242,44,'2026-07-15 10:14:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1244,44,'2026-07-15 10:31:09','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1245,44,'2026-07-15 10:33:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1246,44,'2026-07-15 10:36:25','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1248,44,'2026-07-15 10:46:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1249,44,'2026-07-15 10:53:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1250,44,'2026-07-15 10:57:09','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1252,44,'2026-07-15 11:03:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1253,44,'2026-07-15 11:13:34','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1254,44,'2026-07-15 11:16:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1256,44,'2026-07-15 11:19:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1258,44,'2026-07-15 11:30:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1260,44,'2026-07-15 11:35:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1261,44,'2026-07-15 11:39:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1263,44,'2026-07-15 11:50:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1265,44,'2026-07-15 11:51:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1266,44,'2026-07-15 11:52:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1267,44,'2026-07-15 11:54:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1269,44,'2026-07-15 12:11:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1270,44,'2026-07-15 12:18:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1273,44,'2026-07-15 12:32:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1274,44,'2026-07-15 12:42:01','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1276,44,'2026-07-15 12:47:22','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1278,44,'2026-07-15 13:06:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1279,44,'2026-07-15 13:07:02','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1281,44,'2026-07-15 13:13:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1282,44,'2026-07-15 13:22:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1283,44,'2026-07-15 13:22:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1284,44,'2026-07-15 13:29:10','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1285,44,'2026-07-15 13:42:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1286,44,'2026-07-15 13:57:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1287,44,'2026-07-15 14:18:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1289,44,'2026-07-15 14:41:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1290,44,'2026-07-15 15:14:07','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1291,44,'2026-07-15 15:31:35','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1292,44,'2026-07-15 15:58:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1293,44,'2026-07-15 16:18:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1295,44,'2026-07-15 16:24:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1296,44,'2026-07-15 16:34:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1297,44,'2026-07-15 16:39:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1298,44,'2026-07-15 16:50:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1299,44,'2026-07-15 16:54:06','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1300,44,'2026-07-15 16:59:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1301,44,'2026-07-15 17:07:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1302,44,'2026-07-15 17:10:01','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1303,44,'2026-07-15 17:14:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1305,44,'2026-07-15 17:26:53','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1306,44,'2026-07-15 17:32:01','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1307,44,'2026-07-15 17:33:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1308,44,'2026-07-15 17:43:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1309,44,'2026-07-15 17:58:40','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1310,44,'2026-07-15 17:59:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1311,44,'2026-07-15 18:07:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1312,44,'2026-07-15 18:08:47','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1313,44,'2026-07-15 18:17:32','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1314,44,'2026-07-15 18:32:57','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1315,44,'2026-07-15 18:48:06','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1316,44,'2026-07-15 19:03:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1317,44,'2026-07-15 19:18:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1318,44,'2026-07-15 19:34:24','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1319,44,'2026-07-15 19:52:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1320,44,'2026-07-15 20:08:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1321,44,'2026-07-16 03:38:49','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1323,44,'2026-07-16 03:45:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1325,44,'2026-07-16 03:55:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1326,44,'2026-07-16 04:03:40','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1328,44,'2026-07-16 04:14:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1329,44,'2026-07-16 04:23:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1330,44,'2026-07-16 04:41:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1331,44,'2026-07-16 04:44:26','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1333,44,'2026-07-16 05:23:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1334,44,'2026-07-16 05:24:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1336,44,'2026-07-16 05:40:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1337,44,'2026-07-16 05:40:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1339,44,'2026-07-16 05:57:43','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1340,44,'2026-07-16 06:00:40','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1341,44,'2026-07-16 06:02:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1342,44,'2026-07-16 06:02:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1343,44,'2026-07-16 06:39:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1345,44,'2026-07-16 06:43:09','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1346,44,'2026-07-16 06:54:45','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1347,44,'2026-07-16 06:59:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1348,44,'2026-07-16 07:06:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1349,44,'2026-07-16 07:11:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1352,44,'2026-07-16 07:18:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1353,44,'2026-07-16 07:20:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1355,44,'2026-07-16 07:34:06','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1356,44,'2026-07-16 08:40:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1357,44,'2026-07-16 08:40:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1358,44,'2026-07-16 08:41:34','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1360,44,'2026-07-16 08:54:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1361,44,'2026-07-16 08:57:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1362,44,'2026-07-16 08:57:40','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1364,44,'2026-07-16 09:13:53','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1365,44,'2026-07-16 09:18:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1366,44,'2026-07-16 09:29:06','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1367,44,'2026-07-16 09:33:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1368,44,'2026-07-16 09:41:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1369,44,'2026-07-16 09:48:45','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1370,44,'2026-07-16 09:59:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1371,44,'2026-07-16 10:05:47','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1372,44,'2026-07-16 10:21:21','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1373,44,'2026-07-16 10:22:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1374,44,'2026-07-16 10:36:47','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1375,44,'2026-07-16 10:39:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1376,44,'2026-07-16 10:52:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1377,44,'2026-07-16 11:04:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1378,44,'2026-07-16 11:04:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1379,44,'2026-07-16 11:13:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1380,44,'2026-07-16 11:21:58','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1381,44,'2026-07-16 11:24:10','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1382,44,'2026-07-16 11:35:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1383,44,'2026-07-16 11:43:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1384,44,'2026-07-16 11:45:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1385,44,'2026-07-16 11:50:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1386,44,'2026-07-16 11:59:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1387,44,'2026-07-16 12:06:44','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1388,44,'2026-07-16 12:10:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1389,44,'2026-07-20 09:46:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1390,44,'2026-07-20 09:59:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1391,44,'2026-07-20 10:09:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1392,44,'2026-07-20 10:48:49','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-20 11:40:07','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1393,44,'2026-07-20 10:58:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1394,44,'2026-07-20 11:39:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:40:07','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1395,44,'2026-07-20 11:40:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-20 11:50:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1396,44,'2026-07-20 11:55:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1397,44,'2026-07-20 12:15:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1398,44,'2026-07-21 04:18:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1399,44,'2026-07-21 04:48:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1400,44,'2026-07-21 05:33:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1401,44,'2026-07-21 06:17:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1402,44,'2026-07-21 06:20:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1403,44,'2026-07-21 06:21:34','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1404,44,'2026-07-21 06:22:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1405,44,'2026-07-21 06:23:23','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1406,44,'2026-07-21 06:24:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1407,44,'2026-07-21 06:25:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1408,44,'2026-07-21 06:25:45','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1409,44,'2026-07-21 06:35:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1410,44,'2026-07-21 06:38:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1411,44,'2026-07-21 06:53:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1412,44,'2026-07-21 06:56:57','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1413,44,'2026-07-21 06:58:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1414,44,'2026-07-21 07:17:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1415,44,'2026-07-21 07:21:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1416,44,'2026-07-21 07:36:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1417,44,'2026-07-21 07:55:57','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1418,44,'2026-07-21 08:05:47','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1419,44,'2026-07-21 08:13:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1420,44,'2026-07-21 08:19:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1421,44,'2026-07-21 08:30:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1422,44,'2026-07-21 08:47:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1423,44,'2026-07-21 08:52:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1424,44,'2026-07-21 09:12:26','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1425,44,'2026-07-21 09:14:22','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1426,44,'2026-07-21 09:29:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1427,44,'2026-07-21 09:39:53','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1428,44,'2026-07-21 09:45:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1429,44,'2026-07-21 09:56:10','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1430,44,'2026-07-21 10:00:07','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1431,44,'2026-07-21 10:15:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1432,44,'2026-07-21 10:30:25','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1433,44,'2026-07-21 11:04:59','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1434,44,'2026-07-21 11:11:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1435,44,'2026-07-21 11:13:24','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1436,44,'2026-07-21 11:22:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1438,44,'2026-07-21 11:26:58','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1441,44,'2026-07-21 11:59:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1443,44,'2026-07-21 12:19:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1446,44,'2026-07-22 03:32:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1447,44,'2026-07-22 03:46:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1448,44,'2026-07-22 04:05:36','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1449,44,'2026-07-22 04:13:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1450,44,'2026-07-22 04:17:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1451,44,'2026-07-22 04:23:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1452,44,'2026-07-22 05:59:07','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1453,44,'2026-07-22 05:59:28','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1454,44,'2026-07-22 06:09:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1455,44,'2026-07-22 06:14:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1456,44,'2026-07-22 06:17:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1458,44,'2026-07-22 06:24:47','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1462,44,'2026-07-22 06:29:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1464,44,'2026-07-22 06:31:09','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 08:42:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1465,44,'2026-07-22 07:25:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1466,44,'2026-07-22 07:26:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1467,44,'2026-07-22 07:26:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1468,44,'2026-07-22 07:29:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 08:42:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1470,44,'2026-07-22 08:42:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 09:00:31','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1472,44,'2026-07-22 08:43:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:00:31','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1473,44,'2026-07-22 08:44:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 09:00:31','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1474,44,'2026-07-22 08:45:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:00:31','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1475,44,'2026-07-22 09:00:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 09:00:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1476,44,'2026-07-22 09:00:43','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:00:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1477,44,'2026-07-22 09:00:44','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:00:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1478,44,'2026-07-22 09:01:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:01:18','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1479,44,'2026-07-22 09:01:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 09:01:18','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1480,44,'2026-07-22 09:01:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:01:18','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1481,44,'2026-07-22 09:01:24','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 09:01:51','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1482,44,'2026-07-22 09:01:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:01:51','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1483,44,'2026-07-22 09:01:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:01:51','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1484,44,'2026-07-22 09:02:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:02:53','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1485,44,'2026-07-22 09:02:02','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 09:02:53','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1486,44,'2026-07-22 09:02:09','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:02:53','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1487,44,'2026-07-22 09:02:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:03:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1488,44,'2026-07-22 09:02:57','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 09:03:41','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1489,44,'2026-07-22 09:03:45','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 10:10:11','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1490,44,'2026-07-22 09:03:45','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 10:10:11','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1491,44,'2026-07-22 09:07:02','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 09:14:42','Google Chrome','Windows','Manual',_binary '\0'),(1492,44,'2026-07-22 09:15:43','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 09:17:13','Google Chrome','Windows','Manual',_binary '\0'),(1494,44,'2026-07-22 10:01:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 10:10:11','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1495,44,'2026-07-22 10:10:24','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 12:26:27','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1496,44,'2026-07-22 10:54:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-22 12:26:27','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1497,44,'2026-07-22 10:54:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-22 12:26:27','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1499,44,'2026-07-22 16:23:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1500,44,'2026-07-22 17:24:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1501,44,'2026-07-22 17:55:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1502,44,'2026-07-22 18:03:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1503,44,'2026-07-23 05:23:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1504,44,'2026-07-23 05:24:34','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1505,44,'2026-07-23 05:25:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1506,44,'2026-07-23 05:29:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1507,44,'2026-07-23 05:31:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1508,44,'2026-07-23 05:32:28','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1509,44,'2026-07-23 05:33:57','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1510,44,'2026-07-23 05:45:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-23 05:45:19','Microsoft Edge','Windows','Manual',_binary '\0'),(1511,44,'2026-07-23 05:45:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1512,44,'2026-07-23 05:47:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-23 05:48:20','Microsoft Edge','Windows','Manual',_binary '\0'),(1513,44,'2026-07-23 05:48:36','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1514,44,'2026-07-23 05:52:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1515,44,'2026-07-23 06:07:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1516,44,'2026-07-23 06:18:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1517,44,'2026-07-23 06:25:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1518,44,'2026-07-23 06:39:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1519,44,'2026-07-23 06:41:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1520,44,'2026-07-23 06:58:10','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1521,44,'2026-07-23 06:59:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1522,44,'2026-07-23 07:08:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1523,44,'2026-07-23 07:10:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1524,44,'2026-07-23 07:14:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1525,44,'2026-07-23 07:23:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1526,44,'2026-07-23 07:30:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1527,44,'2026-07-23 07:33:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1528,44,'2026-07-23 07:52:28','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1529,44,'2026-07-23 08:01:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1530,44,'2026-07-23 08:01:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1531,44,'2026-07-23 08:29:22','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1532,44,'2026-07-23 12:31:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1533,44,'2026-07-23 12:33:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1534,44,'2026-07-23 12:41:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1535,44,'2026-07-23 12:42:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1536,44,'2026-07-23 12:49:36','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1537,44,'2026-07-23 12:50:26','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1538,44,'2026-07-23 12:52:51','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1539,44,'2026-07-23 13:04:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1541,44,'2026-07-23 13:05:43','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1542,44,'2026-07-24 03:05:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1543,44,'2026-07-24 03:06:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1544,44,'2026-07-24 03:58:25','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1545,44,'2026-07-24 04:03:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1546,44,'2026-07-24 04:13:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1547,44,'2026-07-24 04:21:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 04:27:09','Google Chrome','Windows','Manual',_binary '\0'),(1548,44,'2026-07-24 04:27:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 04:28:06','Google Chrome','Windows','Manual',_binary '\0'),(1549,44,'2026-07-24 04:30:26','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1550,44,'2026-07-24 04:46:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1551,44,'2026-07-24 05:31:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1552,44,'2026-07-24 05:32:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:23:50','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1553,44,'2026-07-24 06:23:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:23:50','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1554,44,'2026-07-24 06:25:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:53:43','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1555,44,'2026-07-24 06:37:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:53:43','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1556,44,'2026-07-24 06:38:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 06:53:43','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1557,44,'2026-07-24 06:53:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 06:53:43','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1559,44,'2026-07-24 07:31:09','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 07:31:28','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1560,44,'2026-07-24 07:39:45','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 09:26:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1561,44,'2026-07-24 07:39:49','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 09:26:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1562,44,'2026-07-24 07:40:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 09:26:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1563,44,'2026-07-24 07:43:02','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 09:26:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1564,44,'2026-07-24 07:44:01','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 09:26:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1565,44,'2026-07-24 07:49:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 09:26:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1566,44,'2026-07-24 07:50:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 09:26:36','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1567,44,'2026-07-24 09:26:02','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 09:26:36','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1568,44,'2026-07-24 09:26:44','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 09:27:02','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1570,44,'2026-07-24 09:30:58','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 11:28:54','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1571,44,'2026-07-24 10:06:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 11:28:54','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1572,44,'2026-07-24 11:28:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 11:28:54','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1573,44,'2026-07-24 11:30:59','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 12:17:56','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1574,44,'2026-07-24 11:51:35','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 12:17:56','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1575,44,'2026-07-24 11:59:51','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 12:17:56','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1576,44,'2026-07-24 12:00:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-24 12:17:56','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1577,44,'2026-07-24 12:14:10','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 12:17:56','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1578,44,'2026-07-24 12:20:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 12:33:31','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1580,44,'2026-07-24 12:35:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 12:41:56','Google Chrome','Windows','Manual',_binary '\0'),(1581,44,'2026-07-24 12:46:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1583,44,'2026-07-24 12:46:28','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-24 12:46:42','Google Chrome','Windows','Manual',_binary '\0'),(1584,44,'2026-07-24 12:49:36','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1585,44,'2026-07-24 15:03:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1586,44,'2026-07-24 15:04:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1587,44,'2026-07-24 15:04:26','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1588,44,'2026-07-27 03:42:53','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1589,44,'2026-07-27 03:44:32','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1590,44,'2026-07-27 03:46:02','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1591,44,'2026-07-27 04:02:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1592,44,'2026-07-27 04:08:23','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1593,44,'2026-07-27 04:11:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1594,44,'2026-07-27 04:14:47','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 04:20:29','Microsoft Edge','Windows','Manual',_binary '\0'),(1595,44,'2026-07-27 04:20:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 04:20:44','Google Chrome','Windows','Manual',_binary '\0'),(1598,44,'2026-07-27 04:27:01','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1600,44,'2026-07-27 04:28:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 04:30:07','Google Chrome','Windows','Manual',_binary '\0'),(1604,44,'2026-07-27 04:44:24','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1605,44,'2026-07-27 04:45:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1606,44,'2026-07-27 04:46:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1607,44,'2026-07-27 04:48:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 04:48:17','Google Chrome','Windows','Manual',_binary '\0'),(1608,44,'2026-07-27 04:49:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 04:49:34','Google Chrome','Windows','Manual',_binary '\0'),(1609,44,'2026-07-27 05:28:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1610,44,'2026-07-27 05:28:32','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1611,44,'2026-07-27 05:30:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1612,44,'2026-07-27 05:30:36','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1613,44,'2026-07-27 05:30:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1614,44,'2026-07-27 05:31:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1615,44,'2026-07-27 05:39:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:39:22','Google Chrome','Windows','Manual',_binary '\0'),(1616,44,'2026-07-27 05:45:52','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:55:30','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1617,44,'2026-07-27 05:46:01','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 05:46:01','Google Chrome','Windows','Manual',_binary '\0'),(1618,44,'2026-07-27 05:47:22','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 05:55:30','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1621,44,'2026-07-27 06:01:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 06:01:51','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1622,44,'2026-07-27 06:04:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 06:04:38','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1623,44,'2026-07-27 06:13:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1624,44,'2026-07-27 06:24:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 09:11:09','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1625,44,'2026-07-27 06:24:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 09:11:09','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1626,44,'2026-07-27 06:32:21','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1627,44,'2026-07-27 06:32:28','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 06:32:44','Google Chrome','Windows','Manual',_binary '\0'),(1628,44,'2026-07-27 06:35:26','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1629,44,'2026-07-27 06:36:36','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1630,44,'2026-07-27 06:37:09','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 06:38:45','Google Chrome','Windows','Manual',_binary '\0'),(1631,95,'2026-07-27 06:38:57','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 06:40:34','Google Chrome','Windows','Manual',_binary '\0'),(1632,95,'2026-07-27 06:41:01','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1633,95,'2026-07-27 07:02:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 07:02:38','Google Chrome','Windows','Manual',_binary '\0'),(1634,44,'2026-07-27 07:17:32','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1635,44,'2026-07-27 07:18:17','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1636,44,'2026-07-27 07:27:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1637,44,'2026-07-27 07:28:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1638,44,'2026-07-27 07:33:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1639,44,'2026-07-27 07:33:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1640,44,'2026-07-27 07:34:02','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1641,44,'2026-07-27 08:25:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1642,44,'2026-07-27 08:25:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1644,95,'2026-07-27 08:27:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1645,44,'2026-07-27 08:42:32','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1646,44,'2026-07-27 08:51:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1647,44,'2026-07-27 08:52:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1649,44,'2026-07-27 08:58:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:11:09','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1650,95,'2026-07-27 09:06:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-27 09:15:55','Google Chrome','Windows','Manual',_binary '\0'),(1651,44,'2026-07-27 09:11:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:30:52','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1652,44,'2026-07-27 09:14:32','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:30:52','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1653,44,'2026-07-27 09:15:17','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:30:52','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1655,95,'2026-07-27 09:17:57','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1656,44,'2026-07-27 09:26:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:30:52','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1657,44,'2026-07-27 09:31:07','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:32:14','Microsoft Edge','Windows','Manual',_binary '\0'),(1660,99,'2026-07-27 09:38:39','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-27 09:38:49','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1661,44,'2026-07-27 09:38:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1662,44,'2026-07-27 09:54:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1663,44,'2026-07-27 10:09:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1664,44,'2026-07-27 10:24:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1665,95,'2026-07-27 10:38:29','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1666,44,'2026-07-27 10:44:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1667,44,'2026-07-27 11:00:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1668,95,'2026-07-27 11:11:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1669,44,'2026-07-27 11:16:50','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1670,95,'2026-07-27 11:31:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1671,44,'2026-07-27 11:32:58','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1672,95,'2026-07-27 11:46:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1673,44,'2026-07-27 12:04:57','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1674,95,'2026-07-27 12:10:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1675,95,'2026-07-27 12:26:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1676,95,'2026-07-28 03:56:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1677,44,'2026-07-28 04:34:22','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1678,44,'2026-07-28 04:35:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1679,95,'2026-07-28 04:38:51','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1680,44,'2026-07-28 06:42:17','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1681,44,'2026-07-28 06:43:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1682,44,'2026-07-28 06:44:25','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1683,44,'2026-07-28 07:25:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1684,44,'2026-07-28 07:37:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1685,44,'2026-07-28 07:43:34','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-07-28 07:57:04','Microsoft Edge','Windows','Manual',_binary '\0'),(1686,95,'2026-07-28 07:48:58','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1687,95,'2026-07-28 07:50:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1688,95,'2026-07-28 07:52:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1689,95,'2026-07-28 07:53:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1690,95,'2026-07-28 07:54:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1691,95,'2026-07-28 07:57:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-28 08:24:55','Google Chrome','Windows','Manual',_binary '\0'),(1692,44,'2026-07-28 08:14:32','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-28 08:16:43','Google Chrome','Windows','Manual',_binary '\0'),(1694,95,'2026-07-28 08:25:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-07-28 08:25:41','Google Chrome','Windows','Manual',_binary '\0'),(1696,95,'2026-07-28 08:26:51','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1697,44,'2026-07-28 09:45:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1698,44,'2026-07-28 09:46:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1699,44,'2026-07-28 10:04:30','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1700,44,'2026-07-28 10:05:23','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1701,44,'2026-07-28 10:08:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1702,95,'2026-07-28 10:19:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1703,95,'2026-07-28 10:28:34','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1704,44,'2026-07-28 10:36:19','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1705,44,'2026-07-28 10:37:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1706,44,'2026-07-28 10:38:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1707,44,'2026-07-28 10:39:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1708,44,'2026-07-28 11:58:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1709,44,'2026-07-28 11:59:31','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1710,44,'2026-07-28 12:14:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1711,44,'2026-07-28 12:15:36','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1712,44,'2026-07-28 12:18:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1713,44,'2026-07-28 12:19:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1714,44,'2026-07-29 03:30:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1715,95,'2026-07-29 05:49:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1716,44,'2026-07-29 07:31:42','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1717,44,'2026-07-29 07:58:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1718,44,'2026-07-29 07:59:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1719,44,'2026-07-29 08:01:55','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1720,44,'2026-07-29 08:03:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1721,44,'2026-07-29 08:09:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1722,44,'2026-07-29 08:09:51','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1723,95,'2026-07-29 08:36:10','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1724,95,'2026-07-29 08:38:48','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1725,95,'2026-07-29 09:06:06','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1726,95,'2026-07-29 09:10:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1727,95,'2026-07-29 09:12:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1728,95,'2026-07-29 09:18:10','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1729,95,'2026-07-29 09:24:07','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1730,95,'2026-07-29 09:24:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1731,95,'2026-07-29 09:26:00','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1732,44,'2026-07-29 09:55:35','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1733,44,'2026-07-29 10:36:46','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1734,95,'2026-07-29 13:06:17','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1735,95,'2026-07-29 13:07:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1736,95,'2026-07-29 15:33:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1737,95,'2026-07-30 08:02:22','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1738,95,'2026-07-30 15:34:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1739,95,'2026-07-30 15:36:40','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1740,95,'2026-07-31 06:12:15','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1741,95,'2026-07-31 06:13:26','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1742,44,'2026-07-31 07:53:38','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1743,44,'2026-07-31 08:49:01','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1744,44,'2026-07-31 08:50:44','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1745,44,'2026-07-31 08:51:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1746,44,'2026-07-31 08:51:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1747,44,'2026-07-31 08:56:47','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1748,44,'2026-07-31 09:44:44','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1749,44,'2026-07-31 09:58:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1750,44,'2026-07-31 09:59:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1751,44,'2026-07-31 11:54:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1752,44,'2026-07-31 13:11:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1753,44,'2026-07-31 13:12:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1754,44,'2026-08-03 01:52:13','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1755,44,'2026-08-03 01:54:41','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1756,44,'2026-08-03 01:57:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1757,44,'2026-08-03 02:00:35','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 02:28:52','Google Chrome','Windows','Manual',_binary '\0'),(1758,44,'2026-08-03 02:29:09','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1759,44,'2026-08-03 02:30:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1760,44,'2026-08-03 03:51:11','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36 Edg/151.0.0.0','::1','2026-08-03 13:08:24','Microsoft Edge','Windows','Logout All Devices',_binary '\0'),(1761,44,'2026-08-03 05:25:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1762,44,'2026-08-03 05:26:20','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1763,44,'2026-08-03 05:27:37','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36 Edg/151.0.0.0','::1','2026-08-03 06:16:56','Microsoft Edge','Windows','Manual',_binary '\0'),(1764,44,'2026-08-03 06:17:16','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1765,44,'2026-08-03 06:25:08','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1766,44,'2026-08-03 06:26:12','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 07:16:48','Google Chrome','Windows','Manual',_binary '\0'),(1767,44,'2026-08-03 07:53:22','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 10:14:16','Google Chrome','Windows','Manual',_binary '\0'),(1768,44,'2026-08-03 10:14:33','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1769,44,'2026-08-03 10:14:35','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1770,44,'2026-08-03 10:15:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 10:40:30','Google Chrome','Windows','Manual',_binary '\0'),(1771,44,'2026-08-03 10:40:45','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1772,44,'2026-08-03 10:46:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1773,44,'2026-08-03 10:47:27','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 11:42:51','Google Chrome','Windows','Manual',_binary '\0'),(1774,44,'2026-08-03 11:43:14','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:08:24','Google Chrome','Windows','Logout All Devices',_binary '\0'),(1775,44,'2026-08-03 13:08:28','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1','2026-08-03 13:13:21','Google Chrome','Windows','Manual',_binary '\0'),(1776,44,'2026-08-03 13:13:45','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1777,44,'2026-08-03 13:15:10','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1778,44,'2026-08-03 13:25:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1779,44,'2026-08-03 13:26:05','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1780,44,'2026-08-04 03:49:40','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1781,44,'2026-08-04 03:50:34','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1782,44,'2026-08-04 03:50:56','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1783,44,'2026-08-04 04:27:03','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36 Edg/151.0.0.0','::1',NULL,'Microsoft Edge','Windows',NULL,_binary ''),(1784,44,'2026-08-04 04:55:54','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1785,44,'2026-08-04 06:11:25','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1786,44,'2026-08-04 08:31:04','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary ''),(1787,44,'2026-08-04 08:31:18','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36','::1',NULL,'Google Chrome','Windows',NULL,_binary '');
/*!40000 ALTER TABLE `login_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `modules`
--

DROP TABLE IF EXISTS `modules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `modules` (
  `ModuleId` int NOT NULL AUTO_INCREMENT,
  `ModuleKey` varchar(100) NOT NULL,
  `ModuleName` varchar(100) NOT NULL,
  `Category` varchar(100) DEFAULT NULL,
  `Description` varchar(255) DEFAULT NULL,
  `DisplayOrder` int DEFAULT '0',
  `IsActive` bit(1) DEFAULT b'1',
  `CreatedAt` datetime DEFAULT CURRENT_TIMESTAMP,
  `UpdatedAt` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`ModuleId`),
  UNIQUE KEY `ModuleKey` (`ModuleKey`)
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `modules`
--

LOCK TABLES `modules` WRITE;
/*!40000 ALTER TABLE `modules` DISABLE KEYS */;
INSERT INTO `modules` VALUES (1,'dashboard','Dashboard','Dashboard','Dashboard module',1,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(2,'products','Products','Masters','Manage products',2,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(3,'categories','Categories','Masters','Manage categories',3,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(4,'subCategories','Sub Categories','Masters','Manage sub categories',4,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(5,'brands','Brands','Masters','Manage brands',5,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(6,'units','Units','Masters','Manage units',6,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(7,'productAttributes','Product Attributes','Masters','Manage product attributes',7,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(8,'productVariants','Product Variants','Masters','Manage product variants',8,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(9,'stock','Stock','Inventory','Stock register',9,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(10,'stockMovements','Stock Movements','Inventory','Stock movement history',10,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(11,'stockLedger','Stock Ledger','Inventory','Stock ledger',11,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(12,'stockAdjustments','Stock Adjustments','Inventory','Stock adjustments',12,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(13,'stockAdjustmentItems','Stock Adjustment Items','Inventory','Stock adjustment items',13,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(14,'stockTransfers','Stock Transfers','Inventory','Stock transfers',14,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(15,'stockTransferItems','Stock Transfer Items','Inventory','Stock transfer items',15,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(16,'stockAudits','Stock Audits','Inventory','Stock audits',16,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(17,'stockAuditItems','Stock Audit Items','Inventory','Stock audit items',17,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(18,'goodsReceipts','Goods Receipts','Inventory','Goods receipt',18,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(19,'purchases','Purchases','Inventory','Purchase management',19,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(20,'sales','Sales','Inventory','Sales management',20,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(21,'inventoryAudit','Inventory Audit','Inventory','Inventory audit',21,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(22,'barcode','Barcode / QR','Inventory','Barcode management',22,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(23,'suppliers','Suppliers','Masters','Supplier management',23,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(24,'customers','Customers','Masters','Customer management',24,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(25,'customerPayments','Customer Payments','Billing','Customer payments',25,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(26,'supplierPayments','Supplier Payments','Billing','Supplier payments',26,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(27,'warehouses','Warehouses','Management','Warehouse management',27,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(28,'reports','Reports','Management','Reports',28,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(29,'notifications','Notifications','Management','Notifications',29,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(30,'accounting','Accounting','Management','Accounting',30,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(31,'returns','Returns & Exchanges','Returns','Returns management',31,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(32,'users','Users','Administration','User management',32,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(33,'roles','Roles','Administration','Role management',33,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(34,'auditLogs','Audit Logs','Administration','Audit logs',34,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08'),(35,'systemSettings','System Settings','Administration','System settings',35,_binary '','2026-07-04 00:17:08','2026-07-04 00:17:08');
/*!40000 ALTER TABLE `modules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `notification_id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `message` text,
  `type` varchar(50) DEFAULT NULL,
  `is_read` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notification_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES (1,'Invoice Created','Invoice INV-20260804-001 created for ravikiran.','action',0,'2026-08-04 01:24:03'),(2,'Invoice Created','Invoice INV-20260804-002 created for ravikiran.','action',0,'2026-08-04 01:33:42');
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `otps`
--

DROP TABLE IF EXISTS `otps`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `otps` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `Email` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Code` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ExpiryTime` datetime(6) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL DEFAULT '0001-01-01 00:00:00.000000',
  `IsUsed` tinyint(1) NOT NULL DEFAULT '0',
  `Purpose` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UserId` int DEFAULT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_otps_UserId` (`UserId`),
  CONSTRAINT `FK_otps_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `users` (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `otps`
--

LOCK TABLES `otps` WRITE;
/*!40000 ALTER TABLE `otps` DISABLE KEYS */;
INSERT INTO `otps` VALUES (1,'veeravishnu679@gmail.com','526991','2026-04-27 17:48:31.367890','0001-01-01 00:00:00.000000',0,'',NULL),(2,'admin@test.com','727816','2026-04-30 17:35:53.639292','0001-01-01 00:00:00.000000',0,'',NULL),(3,'nandhuchebattina@gmail.com','394250','2026-06-17 05:53:56.486591','0001-01-01 00:00:00.000000',0,'',NULL);
/*!40000 ALTER TABLE `otps` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pendingusers`
--

DROP TABLE IF EXISTS `pendingusers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pendingusers` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `Name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PhoneNumber` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Role` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `EmailVerificationToken` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `EmailVerificationTokenExpiry` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pendingusers`
--

LOCK TABLES `pendingusers` WRITE;
/*!40000 ALTER TABLE `pendingusers` DISABLE KEYS */;
INSERT INTO `pendingusers` VALUES (15,'TestTemp3','testtemp3@gmail.com','9999999993','$2a$11$7S.Qx3NlNWyNFiwzMz3M5egyXwgEi9oITU.c3wGGUoh.uow5Kj67G','User','dae3636cb166423bb44d1b2be03fe924','2026-07-28 09:19:10.666361'),(20,'Test Admin','testadmin@example.com','9876543210','$2a$11$Oxfnrp9HJIPaIUr6bh8ny.TThlIx3c8f2c3MP6MbPPrd91XgyWg3y','User','883e3addcf654d168252b1b55d816d41','2026-08-01 11:07:19.645984');
/*!40000 ALTER TABLE `pendingusers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_images`
--

DROP TABLE IF EXISTS `product_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_images` (
  `image_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `is_primary` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`image_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `product_images_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_images`
--

LOCK TABLES `product_images` WRITE;
/*!40000 ALTER TABLE `product_images` DISABLE KEYS */;
/*!40000 ALTER TABLE `product_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_variants`
--

DROP TABLE IF EXISTS `product_variants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_variants` (
  `variant_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int DEFAULT NULL,
  `variant_name` varchar(255) DEFAULT NULL,
  `sku` varchar(100) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `cost_price` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`variant_id`),
  UNIQUE KEY `sku` (`sku`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `product_variants_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_variants`
--

LOCK TABLES `product_variants` WRITE;
/*!40000 ALTER TABLE `product_variants` DISABLE KEYS */;
INSERT INTO `product_variants` VALUES (1,1,'Default','SD-AV-20211115',2790.00,2000.00),(2,2,'Default','AM-KSNM-2021749',6900.00,6000.00);
/*!40000 ALTER TABLE `product_variants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `product_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `sku` varchar(100) NOT NULL,
  `category_id` int DEFAULT NULL,
  `brand_id` int DEFAULT NULL,
  `unit_id` int DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `cost_price` decimal(10,2) DEFAULT NULL,
  `barcode` varchar(100) DEFAULT NULL,
  `description` text,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `reorder_level` int DEFAULT NULL,
  `stock` int DEFAULT NULL,
  `supplier_id` int DEFAULT NULL,
  `warehouse_id` int DEFAULT NULL,
  `is_deleted` bit(1) DEFAULT b'0',
  `image_url` varchar(500) DEFAULT NULL,
  `sub_category_id` int DEFAULT NULL,
  `is_archived` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`product_id`),
  UNIQUE KEY `sku` (`sku`),
  KEY `category_id` (`category_id`),
  KEY `brand_id` (`brand_id`),
  KEY `unit_id` (`unit_id`),
  KEY `fk_products_subcategory` (`sub_category_id`),
  KEY `idx_products_is_archived` (`is_archived`),
  CONSTRAINT `fk_products_subcategory` FOREIGN KEY (`sub_category_id`) REFERENCES `sub_categories` (`sub_category_id`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`),
  CONSTRAINT `products_ibfk_2` FOREIGN KEY (`brand_id`) REFERENCES `brands` (`brand_id`),
  CONSTRAINT `products_ibfk_3` FOREIGN KEY (`unit_id`) REFERENCES `units` (`unit_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,'Made in India AV-5A Hand Wheel Hoe with Attachment','SD-AV-20211115',1,1,1,2790.00,2000.00,'BAR-20260803-143452382','A common weeding equipment for intercultural weeding in row crops is the wheel hoe. It is a long-handled tool that is pulled and pushed.','active','2026-08-03 03:38:19','2026-08-04 01:58:33',1,NULL,NULL,NULL,_binary '\0','/uploads/products/64fb0a22-88ba-4915-a200-4ff02923810d.png',1,0),(2,'KSNM Direct Paddy Seeder 8-Row Manual Seeder with 20x20 cm Spacing Efficient Rice Planting Agricultural Tool','AM-KSNM-2021749',1,2,1,6900.00,6000.00,'BAR-20260803-143830128','The Direct rice Drum Seeder is an innovative piece of equipment that has altered the way rice seeds are sown in wetland fields. Direct paddy drum seeder has reduced the need for transplantation and hours of human labor, which would literally break the backs of farmers involved in sowing paddy seeds in the field. With a single operator effort, it can cover 8 rows of 20 cm row-to-row spacing at once.','active','2026-08-03 03:41:23','2026-08-03 04:09:48',1,NULL,NULL,NULL,_binary '\0','/uploads/products/6b37df26-17c0-4f8f-b553-65ffef566af6.png',1,0);
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_debit_notes`
--

DROP TABLE IF EXISTS `purchase_debit_notes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_debit_notes` (
  `debit_note_id` int NOT NULL AUTO_INCREMENT,
  `debit_note_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `return_id` int NOT NULL,
  `supplier_id` int DEFAULT NULL,
  `issue_date` datetime(6) NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `tax_amount` decimal(18,2) NOT NULL,
  `total_amount` decimal(18,2) NOT NULL,
  `reason` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `notes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`debit_note_id`),
  UNIQUE KEY `IX_purchase_debit_notes_debit_note_number` (`debit_note_number`),
  KEY `IX_purchase_debit_notes_return_id` (`return_id`),
  KEY `IX_purchase_debit_notes_supplier_id` (`supplier_id`),
  CONSTRAINT `FK_purchase_debit_notes_purchase_returns_return_id` FOREIGN KEY (`return_id`) REFERENCES `purchase_returns` (`return_id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_purchase_debit_notes_suppliers_supplier_id` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_debit_notes`
--

LOCK TABLES `purchase_debit_notes` WRITE;
/*!40000 ALTER TABLE `purchase_debit_notes` DISABLE KEYS */;
/*!40000 ALTER TABLE `purchase_debit_notes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_indent_items`
--

DROP TABLE IF EXISTS `purchase_indent_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_indent_items` (
  `purchase_indent_item_id` int NOT NULL AUTO_INCREMENT,
  `purchase_indent_id` int NOT NULL,
  `product_id` int NOT NULL,
  `required_qty` decimal(18,2) NOT NULL,
  `unit_id` int NOT NULL,
  `available_stock` decimal(18,2) NOT NULL,
  `required_date` datetime(6) NOT NULL,
  `remarks` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`purchase_indent_item_id`),
  KEY `IX_purchase_indent_items_purchase_indent_id` (`purchase_indent_id`),
  CONSTRAINT `FK_purchase_indent_items_purchase_indents_purchase_indent_id` FOREIGN KEY (`purchase_indent_id`) REFERENCES `purchase_indents` (`purchase_indent_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_indent_items`
--

LOCK TABLES `purchase_indent_items` WRITE;
/*!40000 ALTER TABLE `purchase_indent_items` DISABLE KEYS */;
INSERT INTO `purchase_indent_items` VALUES (1,1,1,20.00,1,0.00,'2026-08-04 00:00:00.000000','');
/*!40000 ALTER TABLE `purchase_indent_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_indents`
--

DROP TABLE IF EXISTS `purchase_indents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_indents` (
  `purchase_indent_id` int NOT NULL AUTO_INCREMENT,
  `indent_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `indent_date` datetime(6) NOT NULL,
  `required_date` datetime(6) NOT NULL,
  `requested_by` int NOT NULL,
  `department_id` int NOT NULL,
  `supplier_id` int DEFAULT NULL,
  `approved_by` int DEFAULT NULL,
  `priority` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `remarks` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `total_items` int NOT NULL,
  `total_quantity` decimal(18,2) NOT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `is_deleted` tinyint(1) NOT NULL,
  `deleted_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`purchase_indent_id`),
  UNIQUE KEY `IX_purchase_indents_indent_number` (`indent_number`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_indents`
--

LOCK TABLES `purchase_indents` WRITE;
/*!40000 ALTER TABLE `purchase_indents` DISABLE KEYS */;
INSERT INTO `purchase_indents` VALUES (1,'IND-20260804-001','2026-08-04 00:00:00.000000','2026-08-13 00:00:00.000000',99,3,2,44,'High','Converted','',1,20.00,'2026-08-04 05:41:46.411651','2026-08-04 05:42:13.916630',0,NULL);
/*!40000 ALTER TABLE `purchase_indents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_order_items`
--

DROP TABLE IF EXISTS `purchase_order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_order_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `po_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  `received_quantity` decimal(10,2) DEFAULT '0.00',
  `price` decimal(10,2) DEFAULT NULL,
  `total` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `po_id` (`po_id`),
  CONSTRAINT `purchase_order_items_ibfk_1` FOREIGN KEY (`po_id`) REFERENCES `purchase_orders` (`po_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_order_items`
--

LOCK TABLES `purchase_order_items` WRITE;
/*!40000 ALTER TABLE `purchase_order_items` DISABLE KEYS */;
INSERT INTO `purchase_order_items` VALUES (1,1,1,NULL,20.00,0.00,0.00,0.00);
/*!40000 ALTER TABLE `purchase_order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_orders`
--

DROP TABLE IF EXISTS `purchase_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_orders` (
  `po_id` int NOT NULL AUTO_INCREMENT,
  `supplier_id` int DEFAULT NULL,
  `po_number` varchar(100) DEFAULT NULL,
  `order_date` date DEFAULT NULL,
  `expected_date` date DEFAULT NULL,
  `status` varchar(50) DEFAULT NULL,
  `total_amount` decimal(12,2) DEFAULT NULL,
  `notes` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `is_cancelled` tinyint(1) NOT NULL DEFAULT '0',
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` text,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  `receiving_status` varchar(50) NOT NULL DEFAULT 'pending',
  `payment_status` varchar(50) NOT NULL DEFAULT 'Unpaid',
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`po_id`),
  UNIQUE KEY `po_number` (`po_number`),
  KEY `supplier_id` (`supplier_id`),
  CONSTRAINT `purchase_orders_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_orders`
--

LOCK TABLES `purchase_orders` WRITE;
/*!40000 ALTER TABLE `purchase_orders` DISABLE KEYS */;
INSERT INTO `purchase_orders` VALUES (1,2,'PO-20260804-001','2026-08-04','2026-08-13','ordered',0.00,'Source Purchase Indent: IND-20260804-001 (ID 1)','2026-08-04 00:12:14',0,NULL,NULL,0,'pending','Unpaid',NULL);
/*!40000 ALTER TABLE `purchase_orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_return_attachments`
--

DROP TABLE IF EXISTS `purchase_return_attachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_return_attachments` (
  `attachment_id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `file_name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `file_path` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `file_type` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `file_size` bigint DEFAULT NULL,
  `uploaded_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `uploaded_at` datetime(6) NOT NULL,
  `PurchaseReturnReturnId` int DEFAULT NULL,
  PRIMARY KEY (`attachment_id`),
  KEY `IX_purchase_return_attachments_PurchaseReturnReturnId` (`PurchaseReturnReturnId`),
  CONSTRAINT `FK_purchase_return_attachments_purchase_returns_PurchaseReturnR~` FOREIGN KEY (`PurchaseReturnReturnId`) REFERENCES `purchase_returns` (`return_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_return_attachments`
--

LOCK TABLES `purchase_return_attachments` WRITE;
/*!40000 ALTER TABLE `purchase_return_attachments` DISABLE KEYS */;
/*!40000 ALTER TABLE `purchase_return_attachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_return_inspections`
--

DROP TABLE IF EXISTS `purchase_return_inspections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_return_inspections` (
  `inspection_id` int NOT NULL AUTO_INCREMENT,
  `inspection_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `return_id` int NOT NULL,
  `product_id` int DEFAULT NULL,
  `supplier_id` int DEFAULT NULL,
  `quantity` int NOT NULL,
  `inspector_name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `inspection_date` datetime(6) NOT NULL,
  `condition` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `result` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `recommended_action` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `notes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`inspection_id`),
  UNIQUE KEY `IX_purchase_return_inspections_inspection_number` (`inspection_number`),
  KEY `IX_purchase_return_inspections_product_id` (`product_id`),
  KEY `IX_purchase_return_inspections_return_id` (`return_id`),
  KEY `IX_purchase_return_inspections_supplier_id` (`supplier_id`),
  CONSTRAINT `FK_purchase_return_inspections_products_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_purchase_return_inspections_purchase_returns_return_id` FOREIGN KEY (`return_id`) REFERENCES `purchase_returns` (`return_id`) ON DELETE CASCADE,
  CONSTRAINT `FK_purchase_return_inspections_suppliers_supplier_id` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_return_inspections`
--

LOCK TABLES `purchase_return_inspections` WRITE;
/*!40000 ALTER TABLE `purchase_return_inspections` DISABLE KEYS */;
INSERT INTO `purchase_return_inspections` VALUES (1,'PIN-00001',1,1,2,4,'Bhargava','2026-08-04 00:00:00.000000','Damaged','Approved for return','Exchange',NULL,'Completed','SK','2026-08-04 05:54:54.373324','2026-08-04 06:13:59.564528');
/*!40000 ALTER TABLE `purchase_return_inspections` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_return_items`
--

DROP TABLE IF EXISTS `purchase_return_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_return_items` (
  `item_id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `unit_id` int DEFAULT NULL,
  `received_qty` decimal(18,2) NOT NULL,
  `returned_qty` decimal(18,2) NOT NULL,
  `available_qty` decimal(18,2) NOT NULL,
  `return_qty` decimal(18,2) NOT NULL,
  `unit_cost` decimal(18,2) NOT NULL,
  `tax_percent` decimal(5,2) NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `reason` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `condition` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`item_id`),
  KEY `IX_purchase_return_items_product_id` (`product_id`),
  KEY `IX_purchase_return_items_return_id` (`return_id`),
  CONSTRAINT `FK_purchase_return_items_products_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_purchase_return_items_purchase_returns_return_id` FOREIGN KEY (`return_id`) REFERENCES `purchase_returns` (`return_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_return_items`
--

LOCK TABLES `purchase_return_items` WRITE;
/*!40000 ALTER TABLE `purchase_return_items` DISABLE KEYS */;
INSERT INTO `purchase_return_items` VALUES (1,1,1,NULL,1,0.00,0.00,0.00,4.00,2000.00,0.00,8000.00,'Damaged on arrival','Damaged','2026-08-04 05:47:44.033142');
/*!40000 ALTER TABLE `purchase_return_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_return_shipments`
--

DROP TABLE IF EXISTS `purchase_return_shipments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_return_shipments` (
  `shipment_id` int NOT NULL AUTO_INCREMENT,
  `shipment_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `return_id` int NOT NULL,
  `supplier_id` int DEFAULT NULL,
  `warehouse_id` int DEFAULT NULL,
  `carrier_name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `tracking_number` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `shipment_date` datetime(6) DEFAULT NULL,
  `expected_delivery_date` datetime(6) DEFAULT NULL,
  `delivered_date` datetime(6) DEFAULT NULL,
  `status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `notes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `packages` int DEFAULT NULL,
  `qty` decimal(65,30) DEFAULT NULL,
  `freight` decimal(65,30) DEFAULT NULL,
  PRIMARY KEY (`shipment_id`),
  UNIQUE KEY `IX_purchase_return_shipments_shipment_number` (`shipment_number`),
  KEY `IX_purchase_return_shipments_return_id` (`return_id`),
  KEY `IX_purchase_return_shipments_supplier_id` (`supplier_id`),
  KEY `IX_purchase_return_shipments_warehouse_id` (`warehouse_id`),
  CONSTRAINT `FK_purchase_return_shipments_purchase_returns_return_id` FOREIGN KEY (`return_id`) REFERENCES `purchase_returns` (`return_id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_purchase_return_shipments_suppliers_supplier_id` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_purchase_return_shipments_warehouses_warehouse_id` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_return_shipments`
--

LOCK TABLES `purchase_return_shipments` WRITE;
/*!40000 ALTER TABLE `purchase_return_shipments` DISABLE KEYS */;
/*!40000 ALTER TABLE `purchase_return_shipments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_returns`
--

DROP TABLE IF EXISTS `purchase_returns`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_returns` (
  `return_id` int NOT NULL AUTO_INCREMENT,
  `return_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `grn_id` int DEFAULT NULL,
  `po_id` int DEFAULT NULL,
  `supplier_id` int DEFAULT NULL,
  `warehouse_id` int DEFAULT NULL,
  `return_date` datetime(6) NOT NULL,
  `return_type` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `return_reason` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `reference_number` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `remarks` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `subtotal` decimal(18,2) NOT NULL,
  `tax_reversal` decimal(18,2) NOT NULL,
  `total_return_amount` decimal(18,2) NOT NULL,
  `status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `approved_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `approved_at` datetime(6) DEFAULT NULL,
  `rejected_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `rejected_at` datetime(6) DEFAULT NULL,
  `dispatched_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `dispatched_at` datetime(6) DEFAULT NULL,
  `is_deleted` tinyint(1) NOT NULL,
  PRIMARY KEY (`return_id`),
  UNIQUE KEY `IX_purchase_returns_return_number` (`return_number`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_returns`
--

LOCK TABLES `purchase_returns` WRITE;
/*!40000 ALTER TABLE `purchase_returns` DISABLE KEYS */;
INSERT INTO `purchase_returns` VALUES (1,'PR-00001',1,1,2,2,'2026-08-04 00:00:00.000000','Replacement','damaged product recived',NULL,NULL,8000.00,0.00,8000.00,'Approved','SK','2026-08-04 05:47:44.037709','2026-08-04 06:13:19.191923','SK','2026-08-04 06:13:19.191923',NULL,NULL,NULL,NULL,0);
/*!40000 ALTER TABLE `purchase_returns` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `putaway_audits`
--

DROP TABLE IF EXISTS `putaway_audits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `putaway_audits` (
  `putaway_audit_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `variant_id` int DEFAULT NULL,
  `warehouse_id` int NOT NULL,
  `rack_id` int NOT NULL,
  `bin_id` int NOT NULL,
  `quantity` decimal(18,2) NOT NULL,
  `user_id` int DEFAULT NULL,
  `user_name` varchar(256) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`putaway_audit_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `putaway_audits`
--

LOCK TABLES `putaway_audits` WRITE;
/*!40000 ALTER TABLE `putaway_audits` DISABLE KEYS */;
INSERT INTO `putaway_audits` VALUES (1,1,NULL,2,1,16,20.00,1,'admin@ims.com','2026-06-26 11:26:17'),(2,1,NULL,2,1,16,15.00,1,'admin@ims.com','2026-06-26 11:28:43'),(3,1,NULL,1,2,17,10.00,95,'elugam Rithvik','2026-07-29 06:37:11'),(4,1,1,1,2,17,1.00,44,'SK','2026-07-29 10:48:17'),(5,1,1,1,2,17,39.00,44,'SK','2026-07-31 12:59:21'),(6,2,2,1,7,20,8.00,44,'SK','2026-08-03 09:41:55'),(7,2,2,1,7,20,8.00,44,'SK','2026-08-04 05:05:29'),(8,1,1,2,6,19,20.00,44,'SK','2026-08-04 05:46:22');
/*!40000 ALTER TABLE `putaway_audits` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `racks`
--

DROP TABLE IF EXISTS `racks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `racks` (
  `rack_id` int NOT NULL AUTO_INCREMENT,
  `warehouse_id` int DEFAULT NULL,
  `zone_id` int DEFAULT NULL,
  `rack_code` varchar(50) DEFAULT NULL,
  `description` text,
  PRIMARY KEY (`rack_id`),
  KEY `warehouse_id` (`warehouse_id`),
  KEY `zone_id` (`zone_id`),
  CONSTRAINT `racks_ibfk_1` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`),
  CONSTRAINT `racks_ibfk_2` FOREIGN KEY (`zone_id`) REFERENCES `warehouse_zones` (`zone_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `racks`
--

LOCK TABLES `racks` WRITE;
/*!40000 ALTER TABLE `racks` DISABLE KEYS */;
INSERT INTO `racks` VALUES (6,2,NULL,'RACK-A',''),(7,1,NULL,'RACK-A','');
/*!40000 ALTER TABLE `racks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `refresh_tokens`
--

DROP TABLE IF EXISTS `refresh_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `refresh_tokens` (
  `RefreshTokenId` int NOT NULL AUTO_INCREMENT,
  `UserId` int NOT NULL,
  `Token` varchar(500) NOT NULL,
  `ExpiresAt` datetime NOT NULL,
  `CreatedAt` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `RevokedAt` datetime DEFAULT NULL,
  `CreatedByIp` varchar(100) DEFAULT NULL,
  `DeviceName` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`RefreshTokenId`),
  KEY `IX_RefreshTokens_UserId` (`UserId`),
  KEY `IX_RefreshTokens_Token` (`Token`),
  CONSTRAINT `FK_RefreshTokens_Users` FOREIGN KEY (`UserId`) REFERENCES `users` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1011 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `refresh_tokens`
--

LOCK TABLES `refresh_tokens` WRITE;
/*!40000 ALTER TABLE `refresh_tokens` DISABLE KEYS */;
INSERT INTO `refresh_tokens` VALUES (925,95,'eS9mS0qjI04JIDOoSHQvidR7X0gr3jfWL+T6woEYdXf/5VHg3IcM4jRnUD17JGtsPD1mOAxI9IFSVAALMQXe6A==','2026-08-04 10:19:38','2026-07-28 10:19:38',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(926,95,'FKfy8opGQV+j0C55TErMzsnbZLEHq92JxA4cxiiOAKnk8NOmD2jKpVHbmOiExqCmIADU9NhcSz/vRGpRJOokLQ==','2026-08-04 10:28:34','2026-07-28 10:28:34',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(938,95,'bbuk9bq2zsjiyhWLXZrxIV12dJaNx5F6KSrpZK204AbH6JHSQ9lne1mu38+dhdIG9LhVJ0/P6i+wtZZ2zCQybw==','2026-08-05 05:49:00','2026-07-29 05:49:00',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(946,95,'76L92fmRyKZUnlQv1yh1p7OdJRFHA1jBN03Jftahzsup0UYbYpjr0D0E4BM+udSwZmSCGkbZYeTGqGzL11D3Kg==','2026-08-05 08:36:10','2026-07-29 08:36:10',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(947,95,'vTEgTrfswtdX8BsEuedwjoG8Yow+lDWtPagrMgnA2asRmFIqKTjtXKBOwANbEUN+RCiMc6f19vRvyvMRJEbWEg==','2026-08-05 08:38:48','2026-07-29 08:38:48',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(948,95,'B1lIPZk1bA9DBP59I+aW+D9ZX7ElWw9Fh9tdFrahw8Xxfbv5QdOVJUp48IBO58dONQbT5ENs4HAW+QA0T5phMw==','2026-08-05 09:06:06','2026-07-29 09:06:06',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(949,95,'uwish9NdYqJijbid4HQ4pAkQ5V/XY/KhGkxo/Te3Gxul7K7S/uq/wEXT6yUk5M9c8TeLp1MXoIMimY9W5sTvnw==','2026-08-05 09:10:14','2026-07-29 09:10:14',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(950,95,'dZfLfCW6DzRt2LbbSoVGpx8dMSXxPVeOTl1SpKevSbPn3JcZmdhWCSOfX/ngv4JQ/53s4tyawdtAVuc0Wt3b3g==','2026-08-05 09:12:33','2026-07-29 09:12:33',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(951,95,'T5CEqwO4hoFlwK9jLXJYgcM8FnYIw8BkzAnc2ZR92qUaNgE+RiCT8e1hkY9FxD2/p+u3VMCVHqD8z8MZg6Wlqg==','2026-08-05 09:18:10','2026-07-29 09:18:10',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(952,95,'NUVa0mAv40yp4oLG8RDO6wwn2SE+qLfNb6y6c+I9zTf/ghIctu1Z8Rd6P6lpngQqV3OzeFDv6ZzO6ZssHS8Jxg==','2026-08-05 09:24:08','2026-07-29 09:24:08',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(953,95,'ZAV1GAYuZDPp2bKwQC+8yyLEMAfVg7AYRDyryyvek4U/sb7+w4UHG/Ib5jotCfWyN+9VaP42nZIqRpCFwoXsxg==','2026-08-05 09:24:16','2026-07-29 09:24:16',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(954,95,'EqvQH1vBOCSHZ8ElCVjjXezgpWbQD12E7JZ38RtTS/Q8rCYeC5UgtdEw5U6OUInVvyIsYPr/yJdgh+M0eE4r/Q==','2026-08-05 09:26:00','2026-07-29 09:26:00',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(957,95,'FdHC9LEIIIOVYZUwSZ5rkepNtV30cCrvgQ1WDN/bQLbepncSiMip7Z4CZXKGIpT1nn1JKkfl69sZ+c4MomxMtw==','2026-08-05 13:06:17','2026-07-29 13:06:17',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(958,95,'NgpR1cL0ormLTiSFL31lpdONEN7cYocnujrfVnNZLuHxR5m+ayrLcE/8IAOjI2bTSp0G0AJTzdwFZ8jwjd+zxA==','2026-08-05 13:07:03','2026-07-29 13:07:03',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(959,95,'TXTEz2ga9c0RZlTDMikYdgtVWs4tG2SRDWD0SQvMrtphdpFjkUTVZtr67IWbGRDZ6mRHD91RFV6bYioCpXdMGw==','2026-08-05 15:33:27','2026-07-29 15:33:27',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(960,95,'C8BGu8tasjwaOJxC7R0xw5RV0+yU4f2XiPHfWJl/YCht7Q3MXTFqXeGOQU0GpEa0K5b7nx/itZ02G7R/Qxu5ug==','2026-08-06 08:02:23','2026-07-30 08:02:23',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(961,95,'sEc/W5qC5POB6uMduWy3M/OdGPCFuHQYWh3W3RBBWBMXK+HuM0Ygud1WG6C9Ts2p2ULwWp0+gGvcgKORnKexHw==','2026-08-06 15:34:14','2026-07-30 15:34:14',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(962,95,'ng5anWmhd1QzcI/MQDvUFdlrO2fz1P/EC01jLxvhhHKZuuX8Qnyg+V5EqDoIIm+1/QTTXYczNntiUVBKNg3jXw==','2026-08-06 15:36:40','2026-07-30 15:36:40',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(963,95,'HZDv/doQBV0vvy8AuqiLOhfVDXIJ69YUf+rezJcC0271bvBToogjrRGhJiFbCJ34X/FqbK/5GSQnjNrlmpfO1Q==','2026-08-07 06:12:15','2026-07-31 06:12:15',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(964,95,'vc/X7aWxy9qJeva+UfSSIwa8oKxnjE5fXFQOQTdEkzdY48G3EI80Pcq7dQdem8AKdi9nOZNsltYIRzyo+Sz32Q==','2026-08-07 06:13:26','2026-07-31 06:13:26',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36 Edg/150.0.0.0'),(998,44,'4pPnO3Dz+cpd3gg2mSoGBcV/tFnLC3PYBZqgyv/0stbKRP8kdkYnnxX3AIzKp3FeKSBm2YyFlHwDtsf0GsYGEw==','2026-08-10 13:08:28','2026-08-03 13:08:28',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(999,44,'/wQekoX/kFCsoiDfWgtBs8lfnveYGyLFS5XfSVoSCWYWSZfU/nGi+E1EZ7x40h3bGkOllfaoSQmVOx1phw/RLw==','2026-08-10 13:13:45','2026-08-03 13:13:45',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1000,44,'/gKPEhhDlF4DhGK+EASQsKX7AhCdrADsxq3IR4y26bUqT8xrVJowOml1iK93kBf8n9XE1O/kkXccAiNgD8dT+Q==','2026-08-10 13:15:10','2026-08-03 13:15:10',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1001,44,'VW66RprLpk64qsrzKCx8v2ECf/flecv190tgxE4v+mD3cyPpTsafOn/40pM1KVCBvdJ7hqgfitlWVDUuNKVdlw==','2026-08-10 13:25:04','2026-08-03 13:25:04',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1002,44,'GPIiZnSYyqW1JTAD3bj5OrIwSEoW5qi5IaEPhkqmtV8P3Ds5xOh2vrV3r6vnIkQkHB3ueRvixw3P2qZwQXlOnA==','2026-08-10 13:26:05','2026-08-03 13:26:05',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1003,44,'lsCuTJRgi0xaFL9LCncWSUhzHHaXfYUDiosx7xdAY1ywOjyHXLg3miWsjl/NStj3O025n0iaTj85chG7nOxEsA==','2026-08-11 03:49:41','2026-08-04 03:49:41',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1004,44,'XHycsQwFvReKFKvyhuO2ktefSUu2dXKOZJpSO1E7iPHe9qxv9rcBi2YjCdrT0Vc5CiTmh4XIkZG+U9KHSLC5YQ==','2026-08-11 03:50:34','2026-08-04 03:50:34',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1005,44,'fHQTJqN2IZcHDZbTfhO0Bn57jNooH2eEUc0tFd1Om1C7f4u5uqvnpuys2X00Dfdp74VGt4AvlX40DbPTVuWgCA==','2026-08-11 03:50:56','2026-08-04 03:50:56',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1006,44,'l/dOo9sjTf1Igez77mwlOjuC6CBEaJlmuqu4IL2FJ/hGe+RqtaszzR3q8KuocehWAiIVlyFV/3DQ0pt5VCXjtg==','2026-08-11 04:27:03','2026-08-04 04:27:03',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36 Edg/151.0.0.0'),(1007,44,'4a4SVASotTGF9LlQRtfsTAHd1HrhaFK1aGRZ0v/sOlbNACf5mvrdv4lNqh6JtlfLYpi7ycumP63XDUDjNZUTfg==','2026-08-11 04:55:54','2026-08-04 04:55:54',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1008,44,'xCJ7bYFcOsN9LOBd6GuAstxNaCtneU93b+42x+FtvS1g1mSf7KuBrPVNLQim5CUE984tKxzV+ro91s/ydgHAhA==','2026-08-11 06:11:25','2026-08-04 06:11:25',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1009,44,'xQvQtnCXlRp3/AKxBYNc6qgtSDFHv+6B2p9UCybs5OZyu2joRIGz4y7jqKHVEG4LFaN74lIbjvaS2fL+PgnDpw==','2026-08-11 08:31:04','2026-08-04 08:31:04',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36'),(1010,44,'K4g3fbkOTUSH6TNhqmQ35kHD4MyanbjtLcKLeyaW+DLlTRkgOVZFFMImkNhbgoH+EaVY00wsWSaKfyehcXGVmg==','2026-08-11 08:31:18','2026-08-04 08:31:18',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36');
/*!40000 ALTER TABLE `refresh_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `refund_transactions`
--

DROP TABLE IF EXISTS `refund_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `refund_transactions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `customer_id` int DEFAULT NULL,
  `invoice_id` int DEFAULT NULL,
  `refund_amount` decimal(18,2) NOT NULL,
  `refund_method` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `refund_date` datetime NOT NULL,
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pending',
  `notes` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_refund_transactions_return_id` (`return_id`),
  KEY `ix_refund_transactions_customer_id` (`customer_id`),
  KEY `ix_refund_transactions_invoice_id` (`invoice_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `refund_transactions`
--

LOCK TABLES `refund_transactions` WRITE;
/*!40000 ALTER TABLE `refund_transactions` DISABLE KEYS */;
INSERT INTO `refund_transactions` VALUES (1,5,4,17,2700.00,'Bank Transfer','2026-07-15 11:02:24','Completed','Refund processed via Return Details','2026-07-15 11:02:24'),(2,6,4,18,24426.00,'Bank Transfer','2026-07-15 11:23:55','Completed','Refund processed against invoice INV-20260715-002.','2026-07-15 11:23:55'),(3,9,4,19,138048.20,'Bank Transfer','2026-07-15 12:05:28','Completed','Refund processed against invoice INV-20260715-003.','2026-07-15 12:05:28');
/*!40000 ALTER TABLE `refund_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `refunds`
--

DROP TABLE IF EXISTS `refunds`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `refunds` (
  `refund_id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `customer_id` int NOT NULL,
  `refund_reference` varchar(100) NOT NULL,
  `refund_method` varchar(50) NOT NULL,
  `refund_date` datetime NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `status` varchar(50) DEFAULT 'Pending',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`refund_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `refunds`
--

LOCK TABLES `refunds` WRITE;
/*!40000 ALTER TABLE `refunds` DISABLE KEYS */;
/*!40000 ALTER TABLE `refunds` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `return_attachments`
--

DROP TABLE IF EXISTS `return_attachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `return_attachments` (
  `return_attachment_id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `original_file_name` varchar(255) NOT NULL,
  `stored_file_name` varchar(255) NOT NULL,
  `file_path` varchar(500) NOT NULL,
  `file_size` bigint DEFAULT NULL,
  `content_type` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`return_attachment_id`),
  KEY `fk_return_attachment_return` (`return_id`),
  CONSTRAINT `fk_return_attachment_return` FOREIGN KEY (`return_id`) REFERENCES `sales_returns` (`return_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `return_attachments`
--

LOCK TABLES `return_attachments` WRITE;
/*!40000 ALTER TABLE `return_attachments` DISABLE KEYS */;
/*!40000 ALTER TABLE `return_attachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `return_history`
--

DROP TABLE IF EXISTS `return_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `return_history` (
  `id` int NOT NULL AUTO_INCREMENT,
  `return_id` int NOT NULL,
  `old_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `new_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `action` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `actor` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `comments` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_return_history_return_id` (`return_id`)
) ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `return_history`
--

LOCK TABLES `return_history` WRITE;
/*!40000 ALTER TABLE `return_history` DISABLE KEYS */;
INSERT INTO `return_history` VALUES (2,2,NULL,'Pending','Created','m.prasadk45@gmail.com','Damaged Product','2026-06-25 17:15:04'),(3,2,'Pending','Approved','Approved','m.prasadk45@gmail.com',NULL,'2026-06-26 03:10:01'),(4,2,'Approved','Processed','Processed','m.prasadk45@gmail.com','Stock restored and invoice adjusted.','2026-06-26 03:11:20'),(5,3,NULL,'Pending','Created','m.prasadk45@gmail.com','Wrong Product','2026-07-02 04:14:57'),(6,3,'Pending','Rejected','Rejected','m.prasadk45@gmail.com',NULL,'2026-07-02 04:19:13'),(7,3,'Pending','Rejected','Rejected','prasadmpk45@gmail.com','Rejected through delete request.','2026-07-15 10:46:29'),(8,3,'Pending','Rejected','Rejected','prasadmpk45@gmail.com','Rejected through delete request.','2026-07-15 10:46:42'),(9,4,NULL,'Pending','Created','prasadmpk45@gmail.com','Damaged Product','2026-07-15 10:48:41'),(10,4,'Pending','Approved','Approved','prasadmpk45@gmail.com','','2026-07-15 10:49:01'),(11,4,'Approved','Processed','Processed','prasadmpk45@gmail.com','','2026-07-15 10:49:13'),(12,5,NULL,'Pending','Created','prasadmpk45@gmail.com','Damaged Product','2026-07-15 10:55:51'),(13,5,'Pending','Approved','Approved','prasadmpk45@gmail.com','','2026-07-15 10:56:19'),(14,5,'Approved','Processed','Processed','prasadmpk45@gmail.com','','2026-07-15 10:56:35'),(15,5,'Processed','Refunded','Refunded','prasadmpk45@gmail.com','Refund processed via Return Details','2026-07-15 11:02:24'),(16,6,NULL,'Pending','Created','prasadmpk45@gmail.com','Damaged Product','2026-07-15 11:23:53'),(17,6,'Pending','Approved','Approved','prasadmpk45@gmail.com','Refund approved from invoice workflow.','2026-07-15 11:23:54'),(18,6,'Approved','Processed','Processed','prasadmpk45@gmail.com','Refund processed from invoice workflow.','2026-07-15 11:23:54'),(19,6,'Processed','Refunded','Refunded','prasadmpk45@gmail.com','Refund processed against invoice INV-20260715-002.','2026-07-15 11:23:55'),(20,7,NULL,'Pending','Created','prasadmpk45@gmail.com','Color Mismatch','2026-07-15 11:48:23'),(21,7,'Pending','Approved','Approved','prasadmpk45@gmail.com','Return approved from invoice workflow.','2026-07-15 11:48:24'),(22,7,'Approved','Processed','Processed','prasadmpk45@gmail.com','Return processed from invoice workflow.','2026-07-15 11:48:24'),(23,8,NULL,'Pending','Created','prasadmpk45@gmail.com','Color Mismatch','2026-07-15 11:48:55'),(24,8,'Pending','Approved','Approved','prasadmpk45@gmail.com','Return approved from invoice workflow.','2026-07-15 11:48:55'),(25,8,'Approved','Processed','Processed','prasadmpk45@gmail.com','Return processed from invoice workflow.','2026-07-15 11:48:55'),(26,9,NULL,'Pending','Created','prasadmpk45@gmail.com','Wrong Product','2026-07-15 12:05:28'),(27,9,'Pending','Approved','Approved','prasadmpk45@gmail.com','Refund approved from invoice workflow.','2026-07-15 12:05:28'),(28,9,'Approved','Processed','Processed','prasadmpk45@gmail.com','Refund processed from invoice workflow.','2026-07-15 12:05:28'),(29,9,'Processed','Refunded','Refunded','prasadmpk45@gmail.com','Refund processed against invoice INV-20260715-003.','2026-07-15 12:05:28'),(30,10,NULL,'Pending','Created','prasadmpk45@gmail.com','Damaged Product','2026-07-15 12:10:03'),(31,10,'Pending','Approved','Approved','prasadmpk45@gmail.com','Exchange approved from invoice workflow.','2026-07-15 12:10:03'),(32,10,'Approved','Processed','Processed','prasadmpk45@gmail.com','Exchange processed from invoice workflow.','2026-07-15 12:10:03'),(33,10,'Processed','Processed','Exchange Created','Bunny','Exchange EXC-009 created for invoice-linked return RET-010.','2026-07-15 12:10:04'),(34,11,NULL,'Pending','Created','prasadmpk45@gmail.com','Damaged Product','2026-07-15 12:10:34'),(35,11,'Pending','Approved','Approved','prasadmpk45@gmail.com','Exchange approved from invoice workflow.','2026-07-15 12:10:34'),(36,11,'Approved','Processed','Processed','prasadmpk45@gmail.com','Exchange processed from invoice workflow.','2026-07-15 12:10:34'),(37,11,'Processed','Processed','Exchange Created','Bunny','Exchange EXC-010 created for invoice-linked return RET-011.','2026-07-15 12:10:35'),(38,12,NULL,'Pending','Created','prasadmpk45@gmail.com','Damaged Product','2026-07-15 12:21:34'),(39,12,'Pending','Approved','Approved','prasadmpk45@gmail.com','Exchange approved from invoice workflow.','2026-07-15 12:21:35'),(40,12,'Approved','Processed','Processed','prasadmpk45@gmail.com','Exchange processed from invoice workflow.','2026-07-15 12:21:35'),(41,12,'Processed','Processed','Exchange Created','Bunny','Exchange EXC-011 created for invoice-linked return RET-012.','2026-07-15 12:21:35');
/*!40000 ALTER TABLE `return_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permissions`
--

DROP TABLE IF EXISTS `role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permissions` (
  `PermissionId` int NOT NULL AUTO_INCREMENT,
  `RoleId` int NOT NULL,
  `ModuleId` int NOT NULL,
  `CanView` bit(1) DEFAULT b'0',
  `CanAdd` bit(1) DEFAULT b'0',
  `CanEdit` bit(1) DEFAULT b'0',
  `CanDelete` bit(1) DEFAULT b'0',
  `CreatedAt` datetime DEFAULT CURRENT_TIMESTAMP,
  `UpdatedAt` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`PermissionId`),
  KEY `FK_RolePermissions_Roles` (`RoleId`),
  KEY `FK_RolePermissions_Modules` (`ModuleId`),
  CONSTRAINT `FK_RolePermissions_Modules` FOREIGN KEY (`ModuleId`) REFERENCES `modules` (`ModuleId`) ON DELETE CASCADE,
  CONSTRAINT `FK_RolePermissions_Roles` FOREIGN KEY (`RoleId`) REFERENCES `roles` (`role_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=176 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permissions`
--

LOCK TABLES `role_permissions` WRITE;
/*!40000 ALTER TABLE `role_permissions` DISABLE KEYS */;
INSERT INTO `role_permissions` VALUES (1,3,30,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(3,5,30,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(4,7,30,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(5,2,30,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(6,3,34,_binary '',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-09 10:12:05'),(8,5,34,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(9,7,34,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(10,2,34,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(11,3,22,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(13,5,22,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(14,7,22,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(15,2,22,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(16,3,5,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(18,5,5,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(19,7,5,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(20,2,5,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-14 19:43:27'),(21,3,3,_binary '',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-09 10:12:05'),(23,5,3,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(24,7,3,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-27 15:15:30'),(25,2,3,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-09 10:11:01'),(26,3,25,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(28,5,25,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(29,7,25,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(30,2,25,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(31,3,24,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(33,5,24,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(34,7,24,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(35,2,24,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(36,3,1,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-27 14:51:27'),(38,5,1,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-07 09:58:46'),(39,7,1,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-21 17:32:35'),(40,2,1,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-21 13:26:48'),(41,3,18,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(43,5,18,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(44,7,18,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(45,2,18,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(46,3,21,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(48,5,21,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(49,7,21,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(50,2,21,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(51,3,29,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(53,5,29,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(54,7,29,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(55,2,29,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(56,3,7,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(58,5,7,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(59,7,7,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(60,2,7,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(61,3,2,_binary '',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-09 10:12:05'),(63,5,2,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 20:02:47'),(64,7,2,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 20:02:47'),(65,2,2,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-21 13:34:45'),(66,3,8,_binary '',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-09 10:12:05'),(68,5,8,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(69,7,8,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(70,2,8,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(71,3,19,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(73,5,19,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(74,7,19,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(75,2,19,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-23 12:35:45'),(76,3,28,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(78,5,28,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(79,7,28,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(80,2,28,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-06 14:51:51'),(81,3,31,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(83,5,31,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(84,7,31,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(85,2,31,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(86,3,33,_binary '',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-09 10:12:05'),(88,5,33,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(89,7,33,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(90,2,33,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(91,3,20,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(93,5,20,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(94,7,20,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(95,2,20,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(96,3,9,_binary '',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-09 10:12:05'),(98,5,9,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(99,7,9,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(100,2,9,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-06 10:31:44'),(101,3,13,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(103,5,13,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(104,7,13,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(105,2,13,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(106,3,12,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(108,5,12,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(109,7,12,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(110,2,12,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(111,3,17,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(113,5,17,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(114,7,17,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(115,2,17,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(116,3,16,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(118,5,16,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(119,7,16,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(120,2,16,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(121,3,11,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(123,5,11,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(124,7,11,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(125,2,11,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(126,3,10,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(128,5,10,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(129,7,10,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(130,2,10,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(131,3,15,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(133,5,15,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(134,7,15,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(135,2,15,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(136,3,14,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(138,5,14,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(139,7,14,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(140,2,14,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(141,3,4,_binary '',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-09 10:12:05'),(143,5,4,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(144,7,4,_binary '',_binary '\0',_binary '\0',_binary '','2026-07-04 07:33:52','2026-07-21 17:32:35'),(145,2,4,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-09 09:34:24'),(146,3,26,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(148,5,26,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(149,7,26,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(150,2,26,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(151,3,23,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(153,5,23,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(154,7,23,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(155,2,23,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-06 10:29:57'),(156,3,35,_binary '',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-09 10:12:05'),(158,5,35,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(159,7,35,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-27 15:15:49'),(160,2,35,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-05 23:04:30'),(161,3,6,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(163,5,6,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(164,7,6,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(165,2,6,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37'),(166,3,32,_binary '',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-09 10:12:05'),(168,5,32,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(169,7,32,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(170,2,32,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-06 14:51:35'),(171,3,27,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(173,5,27,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(174,7,27,_binary '\0',_binary '\0',_binary '\0',_binary '\0','2026-07-04 07:33:52','2026-07-04 07:33:52'),(175,2,27,_binary '',_binary '',_binary '',_binary '','2026-07-04 07:33:52','2026-07-04 07:35:37');
/*!40000 ALTER TABLE `role_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permissions_backup`
--

DROP TABLE IF EXISTS `role_permissions_backup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permissions_backup` (
  `PermissionId` int NOT NULL DEFAULT '0',
  `role_id` int NOT NULL,
  `ModuleName` varchar(100) NOT NULL,
  `ModuleDescription` varchar(255) DEFAULT NULL,
  `CanView` tinyint(1) DEFAULT '0',
  `CanAdd` tinyint(1) DEFAULT '0',
  `CanEdit` tinyint(1) DEFAULT '0',
  `CanDelete` tinyint(1) DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permissions_backup`
--

LOCK TABLES `role_permissions_backup` WRITE;
/*!40000 ALTER TABLE `role_permissions_backup` DISABLE KEYS */;
INSERT INTO `role_permissions_backup` VALUES (1,2,'Dashboard','Dashboard',1,1,1,1),(2,2,'Products','Products',1,1,1,1),(3,2,'Categories','Categories',1,1,1,1),(4,2,'SubCategories','SubCategories',1,1,1,1),(5,2,'Brands','Brands',1,1,1,1),(6,2,'Units','Units',1,1,1,1),(7,2,'Warehouses','Warehouses',1,1,1,1),(8,2,'Suppliers','Suppliers',1,1,1,1),(9,2,'Customers','Customers',1,1,1,1),(10,2,'Invoices','Invoices',1,1,1,1),(11,2,'Reports','Reports',1,1,1,1),(12,2,'Settings','Settings',1,1,1,1),(13,2,'Users','Users',1,1,1,1);
/*!40000 ALTER TABLE `role_permissions_backup` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `role_id` int NOT NULL AUTO_INCREMENT,
  `role_name` varchar(100) NOT NULL,
  `description` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `IsActive` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`role_id`),
  UNIQUE KEY `role_name` (`role_name`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (2,'Admin','System Administrator','2026-06-24 07:52:04',1),(3,'WH Manager','Warehouse Manager manages warehouse operations, inventory, stock movement, receiving, storage, and dispatch to ensure efficient inventory control.','2026-06-26 03:42:31',1),(5,'manager','Manager oversees overall business operations, manages inventory, sales, purchases, payments, reports, and supervises staff to ensure smooth business operations.','2026-07-02 00:46:45',1),(7,'Assistant Manager','Assistant Manager oversees daily inventory operations, manages stock, purchases, sales, payments, and reports while ensuring smooth business operations and team coordination.','2026-07-02 06:07:05',1);
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_order_items`
--

DROP TABLE IF EXISTS `sales_order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales_order_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `so_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  `delivered_quantity` decimal(10,2) DEFAULT '0.00',
  `price` decimal(10,2) DEFAULT NULL,
  `total` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `so_id` (`so_id`),
  KEY `product_id` (`product_id`),
  KEY `variant_id` (`variant_id`),
  CONSTRAINT `sales_order_items_ibfk_1` FOREIGN KEY (`so_id`) REFERENCES `sales_orders` (`so_id`),
  CONSTRAINT `sales_order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `sales_order_items_ibfk_3` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_order_items`
--

LOCK TABLES `sales_order_items` WRITE;
/*!40000 ALTER TABLE `sales_order_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_orders`
--

DROP TABLE IF EXISTS `sales_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales_orders` (
  `so_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int DEFAULT NULL,
  `so_number` varchar(100) DEFAULT NULL,
  `order_date` date DEFAULT NULL,
  `status` enum('draft','confirmed','shipped','delivered','cancelled') DEFAULT 'draft',
  `total_amount` decimal(12,2) DEFAULT NULL,
  `notes` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`so_id`),
  UNIQUE KEY `so_number` (`so_number`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `sales_orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_orders`
--

LOCK TABLES `sales_orders` WRITE;
/*!40000 ALTER TABLE `sales_orders` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_return_items`
--

DROP TABLE IF EXISTS `sales_return_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales_return_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `return_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `return_id` (`return_id`),
  KEY `product_id` (`product_id`),
  KEY `variant_id` (`variant_id`),
  CONSTRAINT `sales_return_items_ibfk_1` FOREIGN KEY (`return_id`) REFERENCES `sales_returns` (`return_id`),
  CONSTRAINT `sales_return_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `sales_return_items_ibfk_3` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_return_items`
--

LOCK TABLES `sales_return_items` WRITE;
/*!40000 ALTER TABLE `sales_return_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_return_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_return_items_backup`
--

DROP TABLE IF EXISTS `sales_return_items_backup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales_return_items_backup` (
  `id` int NOT NULL DEFAULT '0',
  `return_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_return_items_backup`
--

LOCK TABLES `sales_return_items_backup` WRITE;
/*!40000 ALTER TABLE `sales_return_items_backup` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_return_items_backup` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_returns`
--

DROP TABLE IF EXISTS `sales_returns`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales_returns` (
  `return_id` int NOT NULL AUTO_INCREMENT,
  `invoice_id` int DEFAULT NULL,
  `customer_id` int DEFAULT NULL,
  `return_date` datetime DEFAULT NULL,
  `total_amount` decimal(12,2) DEFAULT NULL,
  `reason` text,
  `status` varchar(32) NOT NULL DEFAULT 'Processed',
  `created_by` varchar(160) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `approved_by` varchar(160) DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `rejected_by` varchar(160) DEFAULT NULL,
  `rejected_at` datetime DEFAULT NULL,
  `processed_by` varchar(160) DEFAULT NULL,
  `processed_at` datetime DEFAULT NULL,
  `refunded_by` varchar(160) DEFAULT NULL,
  `refunded_at` datetime DEFAULT NULL,
  `invoice_adjustment_amount` decimal(18,2) NOT NULL DEFAULT '0.00',
  `refunded_amount` decimal(18,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`return_id`),
  KEY `invoice_id` (`invoice_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `sales_returns_ibfk_1` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`invoice_id`),
  CONSTRAINT `sales_returns_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_returns`
--

LOCK TABLES `sales_returns` WRITE;
/*!40000 ALTER TABLE `sales_returns` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_returns` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_returns_backup`
--

DROP TABLE IF EXISTS `sales_returns_backup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales_returns_backup` (
  `return_id` int NOT NULL DEFAULT '0',
  `invoice_id` int DEFAULT NULL,
  `customer_id` int DEFAULT NULL,
  `return_date` datetime DEFAULT NULL,
  `total_amount` decimal(12,2) DEFAULT NULL,
  `reason` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_returns_backup`
--

LOCK TABLES `sales_returns_backup` WRITE;
/*!40000 ALTER TABLE `sales_returns_backup` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_returns_backup` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `settings`
--

DROP TABLE IF EXISTS `settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `settings` (
  `SettingId` int NOT NULL AUTO_INCREMENT,
  `CompanyName` varchar(150) DEFAULT NULL,
  `CompanyLogo` varchar(255) DEFAULT NULL,
  `EmailAddress` varchar(150) DEFAULT NULL,
  `PhoneNumber` varchar(20) DEFAULT NULL,
  `Address` text,
  `LowStockAlertLimit` int DEFAULT '10',
  `DefaultUnitType` varchar(50) DEFAULT 'Pieces',
  `BarcodeManagement` tinyint(1) DEFAULT '1',
  `AutoStockUpdate` tinyint(1) DEFAULT '1',
  `LowStockAlerts` tinyint(1) DEFAULT '0',
  `OrderNotifications` tinyint(1) DEFAULT '0',
  `SupplierPaymentReminder` tinyint(1) DEFAULT '0',
  `TwoStepVerification` tinyint(1) DEFAULT '0',
  `ThemeMode` varchar(50) DEFAULT 'Light',
  `UpdatedAt` datetime DEFAULT CURRENT_TIMESTAMP,
  `Language` varchar(50) DEFAULT 'English',
  `CollapseSidebar` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`SettingId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `settings`
--

LOCK TABLES `settings` WRITE;
/*!40000 ALTER TABLE `settings` DISABLE KEYS */;
/*!40000 ALTER TABLE `settings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock`
--

DROP TABLE IF EXISTS `stock`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock` (
  `stock_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `warehouse_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT '0.00',
  `reserved_quantity` decimal(10,2) DEFAULT '0.00',
  `available_quantity` decimal(10,2) GENERATED ALWAYS AS ((`quantity` - `reserved_quantity`)) STORED,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`stock_id`),
  UNIQUE KEY `product_id` (`product_id`,`variant_id`,`warehouse_id`),
  KEY `variant_id` (`variant_id`),
  KEY `warehouse_id` (`warehouse_id`),
  CONSTRAINT `stock_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `stock_ibfk_2` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`),
  CONSTRAINT `stock_ibfk_3` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock`
--

LOCK TABLES `stock` WRITE;
/*!40000 ALTER TABLE `stock` DISABLE KEYS */;
INSERT INTO `stock` (`stock_id`, `product_id`, `variant_id`, `warehouse_id`, `quantity`, `reserved_quantity`, `is_deleted`, `created_at`, `updated_at`) VALUES (1,1,1,2,20.00,0.00,0,NULL,NULL);
/*!40000 ALTER TABLE `stock` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_adjustment_items`
--

DROP TABLE IF EXISTS `stock_adjustment_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_adjustment_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `adjustment_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `adjustment_id` (`adjustment_id`),
  KEY `product_id` (`product_id`),
  KEY `variant_id` (`variant_id`),
  CONSTRAINT `stock_adjustment_items_ibfk_1` FOREIGN KEY (`adjustment_id`) REFERENCES `stock_adjustments` (`adjustment_id`),
  CONSTRAINT `stock_adjustment_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `stock_adjustment_items_ibfk_3` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_adjustment_items`
--

LOCK TABLES `stock_adjustment_items` WRITE;
/*!40000 ALTER TABLE `stock_adjustment_items` DISABLE KEYS */;
INSERT INTO `stock_adjustment_items` VALUES (1,1,1,1,20.00);
/*!40000 ALTER TABLE `stock_adjustment_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_adjustments`
--

DROP TABLE IF EXISTS `stock_adjustments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_adjustments` (
  `adjustment_id` int NOT NULL AUTO_INCREMENT,
  `warehouse_id` int DEFAULT NULL,
  `adjustment_type` enum('increase','decrease') DEFAULT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`adjustment_id`),
  KEY `warehouse_id` (`warehouse_id`),
  CONSTRAINT `stock_adjustments_ibfk_1` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_adjustments`
--

LOCK TABLES `stock_adjustments` WRITE;
/*!40000 ALTER TABLE `stock_adjustments` DISABLE KEYS */;
INSERT INTO `stock_adjustments` VALUES (1,2,'increase','Added 20','2026-08-04 05:44:26');
/*!40000 ALTER TABLE `stock_adjustments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_audit_items`
--

DROP TABLE IF EXISTS `stock_audit_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_audit_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `audit_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `bin_id` int DEFAULT NULL,
  `system_quantity` decimal(10,2) DEFAULT NULL,
  `physical_quantity` decimal(10,2) DEFAULT NULL,
  `difference` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `audit_id` (`audit_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `stock_audit_items_ibfk_1` FOREIGN KEY (`audit_id`) REFERENCES `stock_audits` (`audit_id`),
  CONSTRAINT `stock_audit_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_audit_items`
--

LOCK TABLES `stock_audit_items` WRITE;
/*!40000 ALTER TABLE `stock_audit_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `stock_audit_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_audits`
--

DROP TABLE IF EXISTS `stock_audits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_audits` (
  `audit_id` int NOT NULL AUTO_INCREMENT,
  `warehouse_id` int DEFAULT NULL,
  `audit_date` date DEFAULT NULL,
  `audit_type` enum('full','cycle') DEFAULT 'full',
  `status` enum('pending','in_progress','completed') DEFAULT 'pending',
  `created_by` int DEFAULT NULL,
  `approved_by` int DEFAULT NULL,
  `notes` text,
  PRIMARY KEY (`audit_id`),
  KEY `warehouse_id` (`warehouse_id`),
  CONSTRAINT `stock_audits_ibfk_1` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_audits`
--

LOCK TABLES `stock_audits` WRITE;
/*!40000 ALTER TABLE `stock_audits` DISABLE KEYS */;
/*!40000 ALTER TABLE `stock_audits` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_ledger`
--

DROP TABLE IF EXISTS `stock_ledger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_ledger` (
  `ledger_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `warehouse_id` int DEFAULT NULL,
  `opening_qty` decimal(10,2) DEFAULT NULL,
  `change_qty` decimal(10,2) DEFAULT NULL,
  `closing_qty` decimal(10,2) DEFAULT NULL,
  `transaction_type` varchar(50) DEFAULT NULL,
  `transaction_id` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `is_cancelled` tinyint(1) NOT NULL DEFAULT '0',
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`ledger_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_ledger`
--

LOCK TABLES `stock_ledger` WRITE;
/*!40000 ALTER TABLE `stock_ledger` DISABLE KEYS */;
INSERT INTO `stock_ledger` VALUES (1,1,1,2,0.00,20.00,20.00,'ADJUSTMENT_IN',1,'2026-08-04 00:15:41',0,NULL,NULL,0),(2,1,1,2,20.00,-4.00,16.00,'sale',1,'2026-08-04 01:24:03',0,NULL,NULL,0),(3,1,1,2,16.00,4.00,20.00,'invoice_reversal',1,'2026-08-04 01:28:07',0,NULL,NULL,0),(4,1,1,2,20.00,-1.00,19.00,'sale',2,'2026-08-04 01:33:42',0,NULL,NULL,0),(5,1,1,2,19.00,1.00,20.00,'invoice_reversal',2,'2026-08-04 01:58:33',0,NULL,NULL,0);
/*!40000 ALTER TABLE `stock_ledger` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_movements`
--

DROP TABLE IF EXISTS `stock_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_movements` (
  `movement_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `warehouse_id` int DEFAULT NULL,
  `movement_type` varchar(50) DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  `reference_id` int DEFAULT NULL,
  `reference_type` varchar(50) DEFAULT NULL,
  `notes` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `is_cancelled` tinyint(1) NOT NULL DEFAULT '0',
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`movement_id`),
  KEY `product_id` (`product_id`),
  KEY `variant_id` (`variant_id`),
  KEY `warehouse_id` (`warehouse_id`),
  CONSTRAINT `stock_movements_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `stock_movements_ibfk_2` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`),
  CONSTRAINT `stock_movements_ibfk_3` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_movements`
--

LOCK TABLES `stock_movements` WRITE;
/*!40000 ALTER TABLE `stock_movements` DISABLE KEYS */;
INSERT INTO `stock_movements` VALUES (1,1,NULL,2,'PURCHASE',20.00,1,'goods_receipt','Stock added from goods receipt','2026-08-04 00:13:27',0,NULL,NULL,0),(2,1,1,2,'ADJUSTMENT',20.00,1,'adjustment_in','Added 20','2026-08-04 00:15:41',0,NULL,NULL,0),(3,1,1,2,'Putaway',20.00,NULL,'putaway','Putaway Product 1, Variant 1 to Rack RACK-A / Bin BIN-A1','2026-08-04 00:16:22',0,NULL,NULL,0),(4,1,1,2,'sale',4.00,1,'invoice','Stock deducted for invoice INV-20260804-001','2026-08-04 01:24:03',0,NULL,NULL,0),(5,1,1,2,'sale',-4.00,1,'invoice_reversal','Reversal for invoice INV-20260804-001','2026-08-04 01:28:07',0,NULL,NULL,0),(6,1,1,2,'sale',1.00,2,'invoice','Stock deducted for invoice INV-20260804-002','2026-08-04 01:33:42',0,NULL,NULL,0),(7,1,1,2,'sale',-1.00,2,'invoice_reversal','Reversal for invoice INV-20260804-002','2026-08-04 01:58:33',0,NULL,NULL,0);
/*!40000 ALTER TABLE `stock_movements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_transfer_items`
--

DROP TABLE IF EXISTS `stock_transfer_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_transfer_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `transfer_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `transfer_id` (`transfer_id`),
  KEY `product_id` (`product_id`),
  KEY `variant_id` (`variant_id`),
  CONSTRAINT `stock_transfer_items_ibfk_1` FOREIGN KEY (`transfer_id`) REFERENCES `stock_transfers` (`transfer_id`),
  CONSTRAINT `stock_transfer_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `stock_transfer_items_ibfk_3` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_transfer_items`
--

LOCK TABLES `stock_transfer_items` WRITE;
/*!40000 ALTER TABLE `stock_transfer_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `stock_transfer_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_transfers`
--

DROP TABLE IF EXISTS `stock_transfers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_transfers` (
  `transfer_id` int NOT NULL AUTO_INCREMENT,
  `from_warehouse_id` int DEFAULT NULL,
  `to_warehouse_id` int DEFAULT NULL,
  `transfer_date` datetime DEFAULT NULL,
  `status` enum('pending','completed','cancelled') DEFAULT 'pending',
  PRIMARY KEY (`transfer_id`),
  KEY `from_warehouse_id` (`from_warehouse_id`),
  KEY `to_warehouse_id` (`to_warehouse_id`),
  CONSTRAINT `stock_transfers_ibfk_1` FOREIGN KEY (`from_warehouse_id`) REFERENCES `warehouses` (`warehouse_id`),
  CONSTRAINT `stock_transfers_ibfk_2` FOREIGN KEY (`to_warehouse_id`) REFERENCES `warehouses` (`warehouse_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_transfers`
--

LOCK TABLES `stock_transfers` WRITE;
/*!40000 ALTER TABLE `stock_transfers` DISABLE KEYS */;
/*!40000 ALTER TABLE `stock_transfers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sub_categories`
--

DROP TABLE IF EXISTS `sub_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sub_categories` (
  `sub_category_id` int NOT NULL AUTO_INCREMENT,
  `category_id` int NOT NULL,
  `name` varchar(150) NOT NULL,
  `description` text,
  `status` varchar(50) DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`sub_category_id`),
  KEY `fk_sub_category_category` (`category_id`),
  CONSTRAINT `fk_sub_category_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sub_categories`
--

LOCK TABLES `sub_categories` WRITE;
/*!40000 ALTER TABLE `sub_categories` DISABLE KEYS */;
INSERT INTO `sub_categories` VALUES (1,1,'Special Farm Tools','',NULL,'2026-08-03 09:03:53',0);
/*!40000 ALTER TABLE `sub_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supplier_addresses`
--

DROP TABLE IF EXISTS `supplier_addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier_addresses` (
  `address_id` int NOT NULL AUTO_INCREMENT,
  `supplier_id` int DEFAULT NULL,
  `address_type` enum('billing','shipping','office') DEFAULT 'office',
  `address_line` text,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `pincode` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`address_id`),
  KEY `supplier_id` (`supplier_id`),
  CONSTRAINT `supplier_addresses_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier_addresses`
--

LOCK TABLES `supplier_addresses` WRITE;
/*!40000 ALTER TABLE `supplier_addresses` DISABLE KEYS */;
/*!40000 ALTER TABLE `supplier_addresses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supplier_bank_details`
--

DROP TABLE IF EXISTS `supplier_bank_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier_bank_details` (
  `bank_id` int NOT NULL AUTO_INCREMENT,
  `supplier_id` int DEFAULT NULL,
  `account_name` varchar(150) DEFAULT NULL,
  `account_number` varchar(50) DEFAULT NULL,
  `bank_name` varchar(150) DEFAULT NULL,
  `ifsc_code` varchar(20) DEFAULT NULL,
  `branch` varchar(100) DEFAULT NULL,
  `bank_state` varchar(100) DEFAULT NULL,
  `bank_city` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`bank_id`),
  KEY `supplier_id` (`supplier_id`),
  CONSTRAINT `supplier_bank_details_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier_bank_details`
--

LOCK TABLES `supplier_bank_details` WRITE;
/*!40000 ALTER TABLE `supplier_bank_details` DISABLE KEYS */;
/*!40000 ALTER TABLE `supplier_bank_details` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supplier_contacts`
--

DROP TABLE IF EXISTS `supplier_contacts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier_contacts` (
  `contact_id` int NOT NULL AUTO_INCREMENT,
  `supplier_id` int DEFAULT NULL,
  `name` varchar(150) DEFAULT NULL,
  `designation` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `is_primary` tinyint(1) DEFAULT '0',
  `department` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`contact_id`),
  KEY `supplier_id` (`supplier_id`),
  CONSTRAINT `supplier_contacts_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier_contacts`
--

LOCK TABLES `supplier_contacts` WRITE;
/*!40000 ALTER TABLE `supplier_contacts` DISABLE KEYS */;
INSERT INTO `supplier_contacts` VALUES (1,1,'Jai Kissan','','9986767543','jaikissan@gmail.com',1,''),(2,2,'Jai Jawaan','','8186898399','prasadkumar.madiga@pirnav.com',1,''),(3,3,'Ingco','','9084710199','indiaservice@ingco.com',1,''),(4,4,'KPT Industries','','9876543210','sales@kptindustries.com',1,''),(5,5,'Bharat Agricultural Tools Pvt Ltd','','9845378765','sales@bharatagritools.in',1,''),(6,1,'Bharat Agricultural Tools Pvtltd','','9873654789','sales@bharatagritools.in',1,''),(7,1,'Bharat Agricultural Tools Pvtltd','','9675687654','sales@bharatagritools.in',1,''),(8,2,'Greenfield Agro Supplies','','8726981467','sales@greenfieldagro.in',1,'');
/*!40000 ALTER TABLE `supplier_contacts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supplier_documents`
--

DROP TABLE IF EXISTS `supplier_documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier_documents` (
  `document_id` int NOT NULL AUTO_INCREMENT,
  `supplier_id` int DEFAULT NULL,
  `display_name` varchar(150) DEFAULT NULL,
  `file_path` varchar(255) DEFAULT NULL,
  `uploaded_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `document_type` varchar(50) DEFAULT NULL,
  `original_file_name` varchar(255) DEFAULT NULL,
  `stored_file_name` varchar(255) DEFAULT NULL,
  `content_type` varchar(100) DEFAULT NULL,
  `file_size_bytes` bigint DEFAULT NULL,
  `status` varchar(50) DEFAULT 'uploaded',
  `is_deleted` tinyint(1) DEFAULT '0',
  `deleted_at` timestamp NULL DEFAULT NULL,
  `is_temporary` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`document_id`),
  KEY `supplier_id` (`supplier_id`),
  KEY `idx_supplier_documents_supplier` (`supplier_id`),
  CONSTRAINT `supplier_documents_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier_documents`
--

LOCK TABLES `supplier_documents` WRITE;
/*!40000 ALTER TABLE `supplier_documents` DISABLE KEYS */;
/*!40000 ALTER TABLE `supplier_documents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supplier_exchanges`
--

DROP TABLE IF EXISTS `supplier_exchanges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier_exchanges` (
  `exchange_id` int NOT NULL AUTO_INCREMENT,
  `exchange_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `return_id` int NOT NULL,
  `supplier_id` int DEFAULT NULL,
  `original_product_id` int DEFAULT NULL,
  `replacement_product_id` int DEFAULT NULL,
  `quantity` int NOT NULL,
  `expected_date` datetime(6) DEFAULT NULL,
  `received_date` datetime(6) DEFAULT NULL,
  `status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `notes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`exchange_id`),
  UNIQUE KEY `IX_supplier_exchanges_exchange_number` (`exchange_number`),
  KEY `IX_supplier_exchanges_original_product_id` (`original_product_id`),
  KEY `IX_supplier_exchanges_replacement_product_id` (`replacement_product_id`),
  KEY `IX_supplier_exchanges_return_id` (`return_id`),
  KEY `IX_supplier_exchanges_supplier_id` (`supplier_id`),
  CONSTRAINT `FK_supplier_exchanges_products_original_product_id` FOREIGN KEY (`original_product_id`) REFERENCES `products` (`product_id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_supplier_exchanges_products_replacement_product_id` FOREIGN KEY (`replacement_product_id`) REFERENCES `products` (`product_id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_supplier_exchanges_purchase_returns_return_id` FOREIGN KEY (`return_id`) REFERENCES `purchase_returns` (`return_id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_supplier_exchanges_suppliers_supplier_id` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier_exchanges`
--

LOCK TABLES `supplier_exchanges` WRITE;
/*!40000 ALTER TABLE `supplier_exchanges` DISABLE KEYS */;
/*!40000 ALTER TABLE `supplier_exchanges` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supplier_payment_terms`
--

DROP TABLE IF EXISTS `supplier_payment_terms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier_payment_terms` (
  `term_id` int NOT NULL AUTO_INCREMENT,
  `supplier_id` int DEFAULT NULL,
  `credit_days` int DEFAULT '0',
  `credit_limit` decimal(12,2) DEFAULT '0.00',
  `payment_method` varchar(50) DEFAULT NULL,
  `notes` text,
  PRIMARY KEY (`term_id`),
  KEY `supplier_id` (`supplier_id`),
  CONSTRAINT `supplier_payment_terms_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier_payment_terms`
--

LOCK TABLES `supplier_payment_terms` WRITE;
/*!40000 ALTER TABLE `supplier_payment_terms` DISABLE KEYS */;
INSERT INTO `supplier_payment_terms` VALUES (1,1,30,NULL,'Bank Transfer',''),(2,2,30,NULL,'Bank Transfer',''),(3,3,30,NULL,'Bank Transfer',''),(4,4,30,NULL,'Bank Transfer',''),(5,5,30,NULL,'Bank Transfer',''),(6,1,30,NULL,'Bank Transfer',''),(7,1,30,NULL,'Bank Transfer',''),(8,2,30,NULL,'Bank Transfer','');
/*!40000 ALTER TABLE `supplier_payment_terms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supplier_payments`
--

DROP TABLE IF EXISTS `supplier_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier_payments` (
  `payment_id` int NOT NULL AUTO_INCREMENT,
  `supplier_id` int DEFAULT NULL,
  `po_id` int DEFAULT NULL,
  `amount` decimal(12,2) DEFAULT NULL,
  `payment_date` datetime DEFAULT NULL,
  `payment_method` varchar(50) DEFAULT NULL,
  `reference_number` varchar(100) DEFAULT NULL,
  `notes` text,
  `is_cancelled` tinyint(1) NOT NULL DEFAULT '0',
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` text,
  PRIMARY KEY (`payment_id`),
  KEY `supplier_id` (`supplier_id`),
  KEY `po_id` (`po_id`),
  CONSTRAINT `supplier_payments_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`),
  CONSTRAINT `supplier_payments_ibfk_2` FOREIGN KEY (`po_id`) REFERENCES `purchase_orders` (`po_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier_payments`
--

LOCK TABLES `supplier_payments` WRITE;
/*!40000 ALTER TABLE `supplier_payments` DISABLE KEYS */;
INSERT INTO `supplier_payments` VALUES (1,2,2,50000.00,'2026-07-02 00:00:00','Bank Transfer','','',0,NULL,NULL),(2,3,34,500.00,'2026-07-21 00:00:00','Bank Transfer','','',0,NULL,NULL);
/*!40000 ALTER TABLE `supplier_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supplier_performance`
--

DROP TABLE IF EXISTS `supplier_performance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier_performance` (
  `performance_id` int NOT NULL AUTO_INCREMENT,
  `supplier_id` int DEFAULT NULL,
  `total_orders` int DEFAULT '0',
  `on_time_deliveries` int DEFAULT '0',
  `delayed_deliveries` int DEFAULT '0',
  `rating` decimal(3,2) DEFAULT NULL,
  `last_updated` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`performance_id`),
  KEY `supplier_id` (`supplier_id`),
  CONSTRAINT `supplier_performance_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier_performance`
--

LOCK TABLES `supplier_performance` WRITE;
/*!40000 ALTER TABLE `supplier_performance` DISABLE KEYS */;
/*!40000 ALTER TABLE `supplier_performance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supplier_refunds`
--

DROP TABLE IF EXISTS `supplier_refunds`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier_refunds` (
  `refund_id` int NOT NULL AUTO_INCREMENT,
  `refund_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `return_id` int NOT NULL,
  `supplier_id` int DEFAULT NULL,
  `debit_note_id` int DEFAULT NULL,
  `refund_date` datetime(6) NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `refund_method` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `reference_number` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `notes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_by` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`refund_id`),
  UNIQUE KEY `IX_supplier_refunds_refund_number` (`refund_number`),
  KEY `IX_supplier_refunds_debit_note_id` (`debit_note_id`),
  KEY `IX_supplier_refunds_return_id` (`return_id`),
  KEY `IX_supplier_refunds_supplier_id` (`supplier_id`),
  CONSTRAINT `FK_supplier_refunds_purchase_debit_notes_debit_note_id` FOREIGN KEY (`debit_note_id`) REFERENCES `purchase_debit_notes` (`debit_note_id`) ON DELETE SET NULL,
  CONSTRAINT `FK_supplier_refunds_purchase_returns_return_id` FOREIGN KEY (`return_id`) REFERENCES `purchase_returns` (`return_id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_supplier_refunds_suppliers_supplier_id` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier_refunds`
--

LOCK TABLES `supplier_refunds` WRITE;
/*!40000 ALTER TABLE `supplier_refunds` DISABLE KEYS */;
/*!40000 ALTER TABLE `supplier_refunds` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `suppliers`
--

DROP TABLE IF EXISTS `suppliers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `suppliers` (
  `supplier_id` int NOT NULL AUTO_INCREMENT,
  `supplier_code` varchar(50) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `gst_number` varchar(50) DEFAULT NULL,
  `pan_number` varchar(20) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `website` varchar(150) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `category` varchar(100) DEFAULT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`supplier_id`),
  UNIQUE KEY `supplier_code` (`supplier_code`),
  KEY `idx_suppliers_is_deleted` (`is_deleted`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `suppliers`
--

LOCK TABLES `suppliers` WRITE;
/*!40000 ALTER TABLE `suppliers` DISABLE KEYS */;
INSERT INTO `suppliers` VALUES (1,'SUP-AGRI-001','Bharat Agricultural Tools Pvt. Ltd','','','9675687654','sales@bharatagritools.in','','active','2026-08-03 03:42:43',NULL,'Farm & Garden',0,NULL),(2,'SUP-AGRI-005','Greenfield Agro Supplies','','','8726981467','sales@greenfieldagro.in','','active','2026-08-03 03:43:50',NULL,'Farm & Garden',0,NULL);
/*!40000 ALTER TABLE `suppliers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `system_setting_rules`
--

DROP TABLE IF EXISTS `system_setting_rules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `system_setting_rules` (
  `rule_id` int NOT NULL AUTO_INCREMENT,
  `section_id` int NOT NULL,
  `rule_key` varchar(150) NOT NULL,
  `rule_name` varchar(200) NOT NULL,
  `rule_description` varchar(500) DEFAULT NULL,
  `rule_type` varchar(50) NOT NULL,
  `rule_value` varchar(500) DEFAULT NULL,
  `default_value` varchar(500) DEFAULT NULL,
  `is_enabled` tinyint(1) DEFAULT '1',
  `display_order` int NOT NULL,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`rule_id`),
  UNIQUE KEY `rule_key` (`rule_key`),
  KEY `section_id` (`section_id`),
  CONSTRAINT `system_setting_rules_ibfk_1` FOREIGN KEY (`section_id`) REFERENCES `system_setting_sections` (`section_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=102 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `system_setting_rules`
--

LOCK TABLES `system_setting_rules` WRITE;
/*!40000 ALTER TABLE `system_setting_rules` DISABLE KEYS */;
INSERT INTO `system_setting_rules` VALUES (1,1,'auto_generate_product_code','Auto Generate Product Code','Turn this rule on or off for the IMS workflow.','toggle',NULL,'true',0,1,'2026-07-27 15:03:02'),(2,1,'product_code_prefix','Product Code Prefix','Enter the default text value used for this rule.','text','PRDCT-','PRD-',1,2,'2026-07-27 15:03:02'),(3,1,'sku_prefix','SKU Prefix','Enter the default text value used for this rule.','text','NAD-','SKU-',1,3,'2026-07-27 15:03:02'),(4,1,'allow_product_variants','Allow Product Variants','Turn this rule on or off for the IMS workflow.','toggle',NULL,'true',1,4,'2026-07-27 15:03:02'),(5,1,'brand_required','Brand Required','Turn this rule on or off for the IMS workflow.','toggle',NULL,'true',0,5,'2026-07-27 15:03:02'),(6,1,'category_required','Category Required','Turn this rule on or off for the IMS workflow.','toggle',NULL,'true',0,6,'2026-07-27 15:03:02'),(7,1,'subcategory_required','SubCategory Required','Turn this rule on or off for the IMS workflow.','toggle',NULL,'false',0,7,'2026-07-27 15:03:02'),(8,1,'attribute_required_for_variants','Attribute Required For Variants','Turn this rule on or off for the IMS workflow.','toggle',NULL,'true',1,8,'2026-07-27 15:03:02'),(9,1,'hsn_code_required','HSN Code Required','Turn this rule on or off for the IMS workflow.','toggle',NULL,'false',0,9,'2026-07-27 15:03:02'),(10,1,'product_image_required','Product Image Required','Turn this rule on or off for the IMS workflow.','toggle',NULL,'false',0,10,'2026-07-27 15:03:02'),(11,1,'duplicate_product_name_allowed','Duplicate Product Name Allowed','Turn this rule on or off for the IMS workflow.','toggle',NULL,'false',0,11,'2026-07-27 15:03:02'),(12,2,'purchase_order_prefix','Purchase Order Prefix','Enter the default text value used for this rule.','text','PO-','PO-',0,1,'2026-07-14 20:00:48'),(13,2,'auto_generate_po_number','Auto Generate PO Number','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,2,'2026-07-14 20:00:48'),(14,2,'default_purchase_status','Default Purchase Status','Choose the default option used by this module.','dropdown','Pending','Pending',0,3,'2026-07-14 20:00:48'),(15,2,'purchase_approval_required','Purchase Approval Required','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,4,'2026-07-14 20:00:48'),(16,2,'supplier_approval_required','Supplier Approval Required','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,5,'2026-07-14 20:00:48'),(17,2,'goods_receipt_approval_required','Goods Receipt Approval Required','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,6,'2026-07-14 20:00:48'),(18,2,'allow_partial_goods_receipt','Allow Partial Goods Receipt','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,7,'2026-07-14 20:00:48'),(19,2,'allow_purchase_without_supplier','Allow Purchase Without Supplier','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,8,'2026-07-14 20:00:48'),(20,2,'allow_purchase_price_override','Allow Purchase Price Override','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,9,'2026-07-14 20:00:48'),(21,2,'require_attachment_for_purchase','Require Attachment For Purchase','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,10,'2026-07-14 20:00:48'),(22,3,'invoice_prefix','Invoice Prefix','Enter the default text value used for this rule.','text','INV-','INV-',1,1,'2026-07-16 14:30:36'),(23,3,'auto_generate_invoice_number','Auto Generate Invoice Number','Turn this rule on or off for the IMS workflow.','toggle',NULL,'true',1,2,'2026-07-16 14:30:36'),(24,3,'default_sales_status','Default Sales Status','Choose the default option used by this module.','dropdown','Pending','Pending',1,3,'2026-07-16 14:30:36'),(25,3,'default_payment_status','Default Payment Status','Choose the default option used by this module.','dropdown','Unpaid','Unpaid',1,4,'2026-07-16 14:30:36'),(26,3,'default_payment_terms','Default Payment Terms','Enter the default text value used for this rule.','text','Immediate','Immediate',1,5,'2026-07-16 14:30:36'),(27,3,'require_customer_for_sale','Require Customer For Sale','Turn this rule on or off for the IMS workflow.','toggle',NULL,'true',1,6,'2026-07-16 14:30:36'),(28,3,'allow_partial_payment','Allow Partial Payment','Turn this rule on or off for the IMS workflow.','toggle',NULL,'true',1,7,'2026-07-16 14:30:36'),(29,3,'allow_sales_without_stock','Allow Sales Without Stock','Turn this rule on or off for the IMS workflow.','toggle',NULL,'false',1,8,'2026-07-16 14:30:36'),(30,3,'discount_limit_percentage','Discount Limit Percentage','Enter the numeric value used for this rule.','number','10','10',1,9,'2026-07-16 14:30:36'),(31,3,'require_approval_for_high_discount','Require Approval For High Discount','Turn this rule on or off for the IMS workflow.','toggle',NULL,'true',1,10,'2026-07-16 14:30:36'),(32,4,'allow_sales_return','Allow Sales Return','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,1,'2026-07-14 20:00:50'),(33,4,'sales_return_days','Sales Return Days','Enter the numeric value used for this rule.','number','7','7',0,2,'2026-07-14 20:00:50'),(34,4,'return_approval_required','Return Approval Required','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,3,'2026-07-14 20:00:50'),(35,4,'refund_approval_required','Refund Approval Required','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,4,'2026-07-14 20:00:50'),(36,4,'auto_restock_returned_items','Auto Restock Returned Items','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,5,'2026-07-14 20:00:50'),(37,4,'require_return_reason','Require Return Reason','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,6,'2026-07-14 20:00:50'),(38,4,'allow_partial_return','Allow Partial Return','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,7,'2026-07-14 20:00:50'),(39,4,'return_number_prefix','Return Number Prefix','Enter the default text value used for this rule.','text','RET-','RET-',0,8,'2026-07-14 20:00:50'),(40,6,'gst_enabled','GST Enabled','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,1,'2026-07-14 20:00:50'),(41,6,'default_gst_percentage','Default GST Percentage','Enter the numeric value used for this rule.','number','18','18',0,2,'2026-07-14 20:00:50'),(42,6,'cgst_percentage','CGST Percentage','Enter the numeric value used for this rule.','number','9','9',0,3,'2026-07-14 20:00:50'),(43,6,'sgst_percentage','SGST Percentage','Enter the numeric value used for this rule.','number','9','9',0,4,'2026-07-14 20:00:50'),(44,6,'igst_percentage','IGST Percentage','Enter the numeric value used for this rule.','number','18','18',0,5,'2026-07-14 20:00:50'),(45,6,'tax_inclusive_pricing','Tax Inclusive Pricing','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,6,'2026-07-14 20:00:50'),(46,6,'show_tax_on_invoice','Show Tax On Invoice','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,7,'2026-07-14 20:00:50'),(47,6,'round_off_invoice_amount','Round Off Invoice Amount','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,8,'2026-07-14 20:00:50'),(48,6,'decimal_places_for_amount','Decimal Places For Amount','Enter the numeric value used for this rule.','number','2','2',0,9,'2026-07-14 20:00:50'),(49,7,'allow_negative_stock','Allow Negative Stock','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,1,'2026-07-14 20:00:51'),(50,7,'stock_adjustment_approval_required','Stock Adjustment Approval Required','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,2,'2026-07-14 20:00:51'),(51,7,'stock_transfer_approval_required','Stock Transfer Approval Required','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,3,'2026-07-14 20:00:51'),(52,7,'stock_audit_approval_required','Stock Audit Approval Required','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,4,'2026-07-14 20:00:51'),(53,7,'batch_number_required','Batch Number Required','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,5,'2026-07-14 20:00:51'),(54,7,'expiry_tracking_enabled','Expiry Tracking Enabled','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,6,'2026-07-14 20:00:51'),(55,7,'damage_stock_tracking_enabled','Damage Stock Tracking Enabled','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,7,'2026-07-14 20:00:51'),(56,7,'require_reason_for_stock_adjustment','Require Reason For Stock Adjustment','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,8,'2026-07-14 20:00:51'),(57,7,'allow_backdated_stock_entry','Allow Backdated Stock Entry','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,9,'2026-07-14 20:00:51'),(58,7,'stock_movement_lock_after_days','Stock Movement Lock After Days','Enter the numeric value used for this rule.','number','7','7',0,10,'2026-07-14 20:00:51'),(59,8,'warehouse_required_for_stock','Warehouse Required For Stock','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,1,'2026-07-14 20:00:53'),(60,8,'bin_required_for_stock','Bin Required For Stock','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,2,'2026-07-14 20:00:53'),(61,8,'rack_required_for_stock','Rack Required For Stock','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,3,'2026-07-14 20:00:53'),(62,8,'auto_assign_bin','Auto Assign Bin','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,4,'2026-07-14 20:00:53'),(63,8,'auto_putaway_enabled','Auto Putaway Enabled','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,5,'2026-07-14 20:00:53'),(64,8,'allow_inter_warehouse_transfer','Allow Inter-Warehouse Transfer','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,6,'2026-07-14 20:00:53'),(65,8,'require_approval_for_warehouse_transfer','Require Approval For Warehouse Transfer','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,7,'2026-07-14 20:00:53'),(66,8,'allow_stock_in_inactive_warehouse','Allow Stock In Inactive Warehouse','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,8,'2026-07-14 20:00:53'),(67,9,'enable_audit_logs','Enable Audit Logs','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,1,'2026-07-14 20:00:54'),(68,9,'track_user_login','Track User Login','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,2,'2026-07-14 20:00:54'),(69,9,'track_product_changes','Track Product Changes','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,3,'2026-07-14 20:00:54'),(70,9,'track_stock_changes','Track Stock Changes','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,4,'2026-07-14 20:00:54'),(71,9,'track_purchase_changes','Track Purchase Changes','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,5,'2026-07-14 20:00:54'),(72,9,'track_sales_changes','Track Sales Changes','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,6,'2026-07-14 20:00:54'),(73,9,'track_payment_changes','Track Payment Changes','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,7,'2026-07-14 20:00:54'),(74,9,'track_settings_changes','Track Settings Changes','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,8,'2026-07-14 20:00:54'),(75,9,'log_retention_days','Log Retention Days','Enter the numeric value used for this rule.','number','180','180',0,9,'2026-07-14 20:00:54'),(76,9,'allow_export_logs','Allow Export Logs','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,10,'2026-07-14 20:00:54'),(77,10,'default_report_date_range','Default Report Date Range','Choose the default option used by this module.','dropdown','This Month','This Month',0,1,'2026-07-14 20:00:55'),(78,10,'default_export_format','Default Export Format','Choose the default option used by this module.','dropdown','Excel','Excel',0,2,'2026-07-14 20:00:55'),(79,10,'enable_pdf_export','Enable PDF Export','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,3,'2026-07-14 20:00:55'),(80,10,'enable_excel_export','Enable Excel Export','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,4,'2026-07-14 20:00:55'),(81,10,'show_company_details_on_reports','Show Company Details On Reports','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,5,'2026-07-14 20:00:55'),(82,10,'show_tax_details_on_reports','Show Tax Details On Reports','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,6,'2026-07-14 20:00:55'),(83,10,'report_decimal_places','Report Decimal Places','Enter the numeric value used for this rule.','number','2','2',0,7,'2026-07-14 20:00:55'),(84,10,'allow_report_download','Allow Report Download','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,8,'2026-07-14 20:00:55'),(85,11,'session_timeout_minutes','Session Timeout Minutes','Enter the numeric value used for this rule.','number','30','30',0,1,'2026-07-14 20:00:56'),(86,11,'max_login_attempts','Max Login Attempts','Enter the numeric value used for this rule.','number','5','5',0,2,'2026-07-14 20:00:56'),(87,11,'account_lock_duration_minutes','Account Lock Duration Minutes','Enter the numeric value used for this rule.','number','15','15',0,3,'2026-07-14 20:00:56'),(88,11,'password_expiry_days','Password Expiry Days','Enter the numeric value used for this rule.','number','90','90',0,4,'2026-07-14 20:00:56'),(89,11,'minimum_password_length','Minimum Password Length','Enter the numeric value used for this rule.','number','8','8',0,5,'2026-07-14 20:00:56'),(90,11,'require_strong_password','Require Strong Password','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,6,'2026-07-14 20:00:56'),(91,11,'auto_logout_on_inactivity','Auto Logout On Inactivity','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,7,'2026-07-14 20:00:56'),(92,11,'force_relogin_after_password_change','Force Re-login After Password Change','Turn this rule on or off for the IMS workflow.','toggle','true','true',1,8,'2026-07-14 20:00:56'),(93,12,'pos_integration_enabled','POS Integration Enabled','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,1,'2026-07-14 20:00:57'),(94,12,'payment_gateway_enabled','Payment Gateway Enabled','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,2,'2026-07-14 20:00:57'),(95,12,'email_smtp_enabled','Email SMTP Enabled','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,3,'2026-07-14 20:00:57'),(96,12,'sms_gateway_enabled','SMS Gateway Enabled','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,4,'2026-07-14 20:00:57'),(97,12,'whatsapp_notification_enabled','WhatsApp Notification Enabled','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,5,'2026-07-14 20:00:57'),(98,12,'external_sync_enabled','External Sync Enabled','Turn this rule on or off for the IMS workflow.','toggle','false','false',0,6,'2026-07-14 20:00:57'),(99,12,'sync_frequency','Sync Frequency','Enter the default text value used for this rule.','text','Daily','Daily',0,7,'2026-07-14 20:00:57'),(100,12,'api_key','API Key','Enter the default text value used for this rule.','text','','',0,8,'2026-07-14 20:00:57'),(101,12,'webhook_url','Webhook URL','Enter the default text value used for this rule.','text','','',0,9,'2026-07-14 20:00:57');
/*!40000 ALTER TABLE `system_setting_rules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `system_setting_sections`
--

DROP TABLE IF EXISTS `system_setting_sections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `system_setting_sections` (
  `section_id` int NOT NULL AUTO_INCREMENT,
  `section_key` varchar(100) NOT NULL,
  `section_name` varchar(150) NOT NULL,
  `display_order` int NOT NULL,
  `is_active` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`section_id`),
  UNIQUE KEY `section_key` (`section_key`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `system_setting_sections`
--

LOCK TABLES `system_setting_sections` WRITE;
/*!40000 ALTER TABLE `system_setting_sections` DISABLE KEYS */;
INSERT INTO `system_setting_sections` VALUES (1,'product_rules','Product Rules',1,1),(2,'purchase_goods_receipt','Purchase & Goods Receipt',2,1),(3,'sales_invoice','Sales & Invoice',3,1),(4,'return_refund','Return & Refund',4,1),(6,'tax_billing','Tax & Billing',5,1),(7,'advanced_stock_control','Advanced Stock Control',6,1),(8,'warehouse_bin_rack','Warehouse / Bin / Rack',7,1),(9,'audit_log_rules','Audit Log Rules',8,1),(10,'report_export','Report & Export',9,1),(11,'system_security_policy','System Security Policy',10,1),(12,'integration_settings','Integration Settings',11,1);
/*!40000 ALTER TABLE `system_setting_sections` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `system_settings`
--

DROP TABLE IF EXISTS `system_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `system_settings` (
  `setting_id` int NOT NULL AUTO_INCREMENT,
  `company_name` varchar(255) DEFAULT NULL,
  `company_email` varchar(255) DEFAULT NULL,
  `company_phone` varchar(50) DEFAULT NULL,
  `company_address` text,
  `gst_number` varchar(100) DEFAULT NULL,
  `currency` varchar(20) DEFAULT NULL,
  `timezone` varchar(100) DEFAULT NULL,
  `invoice_prefix` varchar(20) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `allow_negative_stock` tinyint(1) DEFAULT '0',
  `default_reorder_level` int DEFAULT '10',
  `stock_valuation_method` varchar(20) DEFAULT 'FIFO',
  `invoice_start_number` int DEFAULT '1000',
  `enable_audit_logs` tinyint(1) DEFAULT '1',
  `audit_retention_days` int DEFAULT '365',
  `low_stock_alert` tinyint(1) DEFAULT '1',
  `default_unit_type` varchar(100) DEFAULT NULL,
  `enable_barcode` tinyint(1) NOT NULL DEFAULT '0',
  `auto_stock_update` tinyint(1) NOT NULL DEFAULT '0',
  `email_notifications` tinyint(1) NOT NULL DEFAULT '1',
  `low_stock_notifications` tinyint(1) NOT NULL DEFAULT '1',
  `purchase_notifications` tinyint(1) NOT NULL DEFAULT '1',
  `sales_notifications` tinyint(1) NOT NULL DEFAULT '1',
  `system_alerts` tinyint(1) NOT NULL DEFAULT '1',
  `enable_two_factor_auth` tinyint(1) NOT NULL DEFAULT '0',
  `company_logo` varchar(500) DEFAULT NULL,
  `theme_mode` varchar(50) DEFAULT NULL,
  `language` varchar(50) DEFAULT NULL,
  `collapse_sidebar` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`setting_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `system_settings`
--

LOCK TABLES `system_settings` WRITE;
/*!40000 ALTER TABLE `system_settings` DISABLE KEYS */;
/*!40000 ALTER TABLE `system_settings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `units`
--

DROP TABLE IF EXISTS `units`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `units` (
  `unit_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `short_name` varchar(20) NOT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`unit_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `units`
--

LOCK TABLES `units` WRITE;
/*!40000 ALTER TABLE `units` DISABLE KEYS */;
INSERT INTO `units` VALUES (1,'Piece','Piece',0);
/*!40000 ALTER TABLE `units` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_tokens`
--

DROP TABLE IF EXISTS `user_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_tokens` (
  `TokenId` int NOT NULL AUTO_INCREMENT,
  `UserId` int NOT NULL,
  `Token` text NOT NULL,
  `IsActive` tinyint(1) DEFAULT '1',
  `CreatedAt` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`TokenId`),
  KEY `UserId` (`UserId`),
  CONSTRAINT `user_tokens_ibfk_1` FOREIGN KEY (`UserId`) REFERENCES `users` (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_tokens`
--

LOCK TABLES `user_tokens` WRITE;
/*!40000 ALTER TABLE `user_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `Name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Role` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `PhoneNumber` varchar(20) DEFAULT NULL,
  `EmployeeId` varchar(50) DEFAULT NULL,
  `Department` varchar(100) DEFAULT NULL,
  `Warehouse` varchar(100) DEFAULT NULL,
  `ProfilePhoto` varchar(255) DEFAULT NULL,
  `LastLogin` datetime DEFAULT NULL,
  `CreatedAt` datetime DEFAULT CURRENT_TIMESTAMP,
  `UpdatedAt` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `TokenVersion` int NOT NULL DEFAULT '1',
  `FailedLoginAttempts` int NOT NULL DEFAULT '0',
  `LockoutEnd` datetime(6) DEFAULT NULL,
  `EmailVerificationToken` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `EmailVerificationTokenExpiry` datetime(6) DEFAULT NULL,
  `IsEmailVerified` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=103 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (44,'SK','m.prasad4595@gmail.com','$2a$11$.ToW0gbmGe4yZh6xlfq9M.OgAXSv8qsxKbvSCbA6DqqJzaAxaCkLO','Admin',1,'8186898399','IMS-ADM-001','Inventory Management','Main Warehouse - Hyderabad',NULL,NULL,NULL,'2026-08-03 18:38:23',29,0,NULL,NULL,NULL,1),(95,'elugam Rithvik','kannyrithvik@gmail.com','$2a$11$y2hVX1XPBzU/IZD2WP.nAe51NCHec/rw95E1VjyO.ozo5/PEGtWhe','Admin',1,'08897918860',NULL,NULL,NULL,NULL,NULL,'2026-07-27 06:38:38','2026-07-27 06:39:50',1,0,NULL,NULL,NULL,1),(99,'Nuthangi Suresh','sureshnuthangi999@gmail.com','$2a$11$Rn/qG1iUxpv9YEANffg.C.CJGpW3XffOvPuJczmM25uJ0MBBG9jjC','User',1,'7981882513',NULL,NULL,NULL,NULL,NULL,'2026-07-27 09:37:54','2026-07-27 15:08:49',2,0,NULL,NULL,NULL,1),(102,'rithvik','elugamrithvik123@gmail.com','$2a$11$FOEHIwBuVdLU8R0fQFb4ze31NQTZW4jHhXZFHDN4QthD5h3rIp6hy','User',1,'9492925751',NULL,NULL,NULL,NULL,NULL,'2026-07-28 10:28:29','2026-07-28 10:28:29',1,0,NULL,NULL,NULL,1);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `variant_attribute_values`
--

DROP TABLE IF EXISTS `variant_attribute_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `variant_attribute_values` (
  `id` int NOT NULL AUTO_INCREMENT,
  `variant_id` int DEFAULT NULL,
  `attribute_id` int DEFAULT NULL,
  `value_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `variant_id` (`variant_id`),
  KEY `attribute_id` (`attribute_id`),
  KEY `value_id` (`value_id`),
  CONSTRAINT `variant_attribute_values_ibfk_1` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`),
  CONSTRAINT `variant_attribute_values_ibfk_2` FOREIGN KEY (`attribute_id`) REFERENCES `attributes` (`attribute_id`),
  CONSTRAINT `variant_attribute_values_ibfk_3` FOREIGN KEY (`value_id`) REFERENCES `attribute_values` (`value_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `variant_attribute_values`
--

LOCK TABLES `variant_attribute_values` WRITE;
/*!40000 ALTER TABLE `variant_attribute_values` DISABLE KEYS */;
/*!40000 ALTER TABLE `variant_attribute_values` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `warehouse_transfer_audits`
--

DROP TABLE IF EXISTS `warehouse_transfer_audits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `warehouse_transfer_audits` (
  `warehouse_transfer_audit_id` int NOT NULL AUTO_INCREMENT,
  `transfer_id` int NOT NULL,
  `product_id` int NOT NULL,
  `variant_id` int DEFAULT NULL,
  `from_warehouse_id` int NOT NULL,
  `to_warehouse_id` int NOT NULL,
  `quantity` decimal(18,2) NOT NULL,
  `user_id` int DEFAULT NULL,
  `user_name` varchar(256) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`warehouse_transfer_audit_id`),
  KEY `idx_warehouse_transfer_audits_transfer` (`transfer_id`),
  KEY `idx_warehouse_transfer_audits_product` (`product_id`),
  KEY `idx_warehouse_transfer_audits_from_warehouse` (`from_warehouse_id`),
  KEY `idx_warehouse_transfer_audits_to_warehouse` (`to_warehouse_id`),
  KEY `idx_warehouse_transfer_audits_created_at` (`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `warehouse_transfer_audits`
--

LOCK TABLES `warehouse_transfer_audits` WRITE;
/*!40000 ALTER TABLE `warehouse_transfer_audits` DISABLE KEYS */;
INSERT INTO `warehouse_transfer_audits` VALUES (1,1,1,NULL,2,1,10.00,1,'admin@ims.com','2026-06-26 11:21:09'),(2,2,5,NULL,2,1,20.00,44,'SK','2026-07-22 11:44:57'),(3,3,5,NULL,2,1,20.00,44,'SK','2026-07-22 11:44:57');
/*!40000 ALTER TABLE `warehouse_transfer_audits` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `warehouse_users`
--

DROP TABLE IF EXISTS `warehouse_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `warehouse_users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `warehouse_id` int DEFAULT NULL,
  `user_id` int DEFAULT NULL,
  `role` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `warehouse_id` (`warehouse_id`),
  CONSTRAINT `warehouse_users_ibfk_1` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `warehouse_users`
--

LOCK TABLES `warehouse_users` WRITE;
/*!40000 ALTER TABLE `warehouse_users` DISABLE KEYS */;
/*!40000 ALTER TABLE `warehouse_users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `warehouse_zones`
--

DROP TABLE IF EXISTS `warehouse_zones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `warehouse_zones` (
  `zone_id` int NOT NULL AUTO_INCREMENT,
  `warehouse_id` int DEFAULT NULL,
  `zone_name` varchar(100) DEFAULT NULL,
  `description` text,
  PRIMARY KEY (`zone_id`),
  KEY `warehouse_id` (`warehouse_id`),
  CONSTRAINT `warehouse_zones_ibfk_1` FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`warehouse_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `warehouse_zones`
--

LOCK TABLES `warehouse_zones` WRITE;
/*!40000 ALTER TABLE `warehouse_zones` DISABLE KEYS */;
/*!40000 ALTER TABLE `warehouse_zones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `warehouses`
--

DROP TABLE IF EXISTS `warehouses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `warehouses` (
  `warehouse_id` int NOT NULL AUTO_INCREMENT,
  `warehouse_code` varchar(50) NOT NULL,
  `name` varchar(150) NOT NULL,
  `location` varchar(255) NOT NULL,
  `manager_name` varchar(150) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `email` varchar(255) NOT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `is_deleted` bit(1) NOT NULL DEFAULT b'0',
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`warehouse_id`),
  UNIQUE KEY `uq_warehouse_name` (`name`),
  UNIQUE KEY `uq_warehouse_code` (`warehouse_code`),
  UNIQUE KEY `uq_warehouse_email` (`email`),
  KEY `idx_warehouse_status` (`status`),
  KEY `idx_warehouse_location` (`location`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `warehouses`
--

LOCK TABLES `warehouses` WRITE;
/*!40000 ALTER TABLE `warehouses` DISABLE KEYS */;
INSERT INTO `warehouses` VALUES (1,'WH-HYD-345','Hyderabad Main Warehouse','Hyderabad','Raju','9878675656','hyderabadmainwarehouse@gmail.com','active','2026-08-03 03:56:37','2026-08-03 09:27:37',_binary '\0',NULL),(2,'WH-HYD-736','Hyderabad Center Warehouse','Hyderabad','Nandhitha','9878564567','hyderabadcenterwarehouse@gmail.com','active','2026-08-03 03:57:13',NULL,_binary '\0',NULL);
/*!40000 ALTER TABLE `warehouses` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-08-04 14:02:59
