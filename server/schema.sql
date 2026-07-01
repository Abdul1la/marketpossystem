-- Market POS cloud backend schema (Node.js + MySQL/MariaDB)
CREATE DATABASE IF NOT EXISTS market_pos
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE market_pos;

-- App users: owner (can sync/manage) and employees (price check only)
CREATE TABLE IF NOT EXISTS users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  username      VARCHAR(80) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name     VARCHAR(120) NOT NULL DEFAULT '',
  role          ENUM('owner','employee') NOT NULL DEFAULT 'employee',
  is_active     TINYINT(1) NOT NULL DEFAULT 1,
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Products mirrored from the POS (for price checking)
CREATE TABLE IF NOT EXISTS products (
  id          BIGINT PRIMARY KEY,
  barcode     VARCHAR(64) UNIQUE,
  name        VARCHAR(255) NOT NULL,
  sale_price  DECIMAL(14,2) NOT NULL DEFAULT 0,
  current_qty DECIMAL(14,3) NOT NULL DEFAULT 0,
  is_active   TINYINT(1) NOT NULL DEFAULT 1,
  updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_products_barcode (barcode)
) ENGINE=InnoDB;
