-- CreateTable
CREATE TABLE `Owner` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `email` VARCHAR(191) NOT NULL,
    `password` VARCHAR(191) NOT NULL,
    `fullName` VARCHAR(191) NULL,

    UNIQUE INDEX `Owner_email_key`(`email`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Market` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `ownerId` INTEGER NOT NULL,
    `name` VARCHAR(191) NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `Market_ownerId_idx`(`ownerId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Device` (
    `id` VARCHAR(191) NOT NULL,
    `marketId` INTEGER NOT NULL,
    `name` VARCHAR(191) NULL,
    `tokenHash` VARCHAR(191) NOT NULL,
    `pairedAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `lastSeenAt` DATETIME(3) NULL,

    INDEX `Device_marketId_idx`(`marketId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `PairingCode` (
    `code` VARCHAR(191) NOT NULL,
    `marketId` INTEGER NOT NULL,
    `expiresAt` DATETIME(3) NOT NULL,
    `usedAt` DATETIME(3) NULL,

    PRIMARY KEY (`code`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SyncEvent` (
    `marketId` INTEGER NOT NULL,
    `deviceId` VARCHAR(191) NOT NULL,
    `seq` INTEGER NOT NULL,
    `appliedAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    PRIMARY KEY (`marketId`, `deviceId`, `seq`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Category` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `clientId` INTEGER NOT NULL,
    `name` VARCHAR(191) NOT NULL,
    `description` VARCHAR(191) NULL,
    `isActive` BOOLEAN NOT NULL DEFAULT true,

    UNIQUE INDEX `Category_marketId_clientId_key`(`marketId`, `clientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Product` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `clientId` INTEGER NOT NULL,
    `name` VARCHAR(191) NOT NULL,
    `barcode` VARCHAR(191) NULL,
    `purchasePrice` DOUBLE NOT NULL DEFAULT 0,
    `salePrice` DOUBLE NOT NULL DEFAULT 0,
    `currentQty` DOUBLE NOT NULL DEFAULT 0,
    `categoryClientId` INTEGER NULL,
    `expiryDate` DATETIME(3) NULL,
    `minQty` DOUBLE NOT NULL DEFAULT 0,
    `isActive` BOOLEAN NOT NULL DEFAULT true,
    `isDeleted` BOOLEAN NOT NULL DEFAULT false,

    UNIQUE INDEX `Product_marketId_clientId_key`(`marketId`, `clientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SyncUser` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `clientId` INTEGER NOT NULL,
    `fullName` VARCHAR(191) NOT NULL,
    `username` VARCHAR(191) NOT NULL,
    `role` VARCHAR(191) NOT NULL,
    `isActive` BOOLEAN NOT NULL DEFAULT true,

    UNIQUE INDEX `SyncUser_marketId_clientId_key`(`marketId`, `clientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Supplier` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `clientId` INTEGER NOT NULL,
    `name` VARCHAR(191) NOT NULL,
    `phone` VARCHAR(191) NULL,
    `address` VARCHAR(191) NULL,
    `notes` VARCHAR(191) NULL,
    `isActive` BOOLEAN NOT NULL DEFAULT true,

    UNIQUE INDEX `Supplier_marketId_clientId_key`(`marketId`, `clientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Setting` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `marketName` VARCHAR(191) NOT NULL,
    `address` VARCHAR(191) NULL,
    `phone` VARCHAR(191) NULL,
    `receiptFooter` VARCHAR(191) NULL,
    `updatedAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `Setting_marketId_key`(`marketId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Sale` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `clientId` INTEGER NOT NULL,
    `invoiceNo` VARCHAR(191) NOT NULL,
    `saleDatetime` DATETIME(3) NOT NULL,
    `totalFinal` DOUBLE NOT NULL DEFAULT 0,
    `paymentMethod` VARCHAR(191) NOT NULL,
    `createdByUserId` INTEGER NOT NULL,
    `status` VARCHAR(191) NOT NULL DEFAULT 'PAID',
    `notes` VARCHAR(191) NULL,
    `voidReason` VARCHAR(191) NULL,

    UNIQUE INDEX `Sale_marketId_clientId_key`(`marketId`, `clientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SaleItem` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `saleClientId` INTEGER NOT NULL,
    `productClientId` INTEGER NOT NULL,
    `qty` DOUBLE NOT NULL,
    `unitPrice` DOUBLE NOT NULL,
    `lineTotal` DOUBLE NOT NULL,

    INDEX `SaleItem_marketId_saleClientId_idx`(`marketId`, `saleClientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SaleReturn` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `clientId` INTEGER NOT NULL,
    `saleClientId` INTEGER NOT NULL,
    `returnDatetime` DATETIME(3) NOT NULL,
    `reason` VARCHAR(191) NULL,
    `processedByUserId` INTEGER NOT NULL,

    UNIQUE INDEX `SaleReturn_marketId_clientId_key`(`marketId`, `clientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `SaleReturnItem` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `saleReturnClientId` INTEGER NOT NULL,
    `productClientId` INTEGER NOT NULL,
    `qty` DOUBLE NOT NULL,
    `unitPrice` DOUBLE NOT NULL,
    `lineTotal` DOUBLE NOT NULL,

    INDEX `SaleReturnItem_marketId_saleReturnClientId_idx`(`marketId`, `saleReturnClientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Purchase` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `clientId` INTEGER NOT NULL,
    `supplierClientId` INTEGER NULL,
    `invoiceNo` VARCHAR(191) NULL,
    `purchaseDatetime` DATETIME(3) NOT NULL,
    `totalAmount` DOUBLE NOT NULL DEFAULT 0,
    `notes` VARCHAR(191) NULL,
    `createdByUserId` INTEGER NULL,
    `status` VARCHAR(191) NOT NULL DEFAULT 'POSTED',

    UNIQUE INDEX `Purchase_marketId_clientId_key`(`marketId`, `clientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `PurchaseItem` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `purchaseClientId` INTEGER NOT NULL,
    `productClientId` INTEGER NOT NULL,
    `qty` DOUBLE NOT NULL,
    `unitCost` DOUBLE NOT NULL,
    `lineTotal` DOUBLE NOT NULL,

    INDEX `PurchaseItem_marketId_purchaseClientId_idx`(`marketId`, `purchaseClientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `Alert` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `marketId` INTEGER NOT NULL,
    `clientId` INTEGER NOT NULL,
    `productClientId` INTEGER NOT NULL,
    `alertType` VARCHAR(191) NOT NULL,
    `message` VARCHAR(191) NOT NULL,
    `isResolved` BOOLEAN NOT NULL DEFAULT false,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `resolvedAt` DATETIME(3) NULL,

    UNIQUE INDEX `Alert_marketId_clientId_key`(`marketId`, `clientId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `Market` ADD CONSTRAINT `Market_ownerId_fkey` FOREIGN KEY (`ownerId`) REFERENCES `Owner`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SaleItem` ADD CONSTRAINT `SaleItem_marketId_saleClientId_fkey` FOREIGN KEY (`marketId`, `saleClientId`) REFERENCES `Sale`(`marketId`, `clientId`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `SaleReturnItem` ADD CONSTRAINT `SaleReturnItem_marketId_saleReturnClientId_fkey` FOREIGN KEY (`marketId`, `saleReturnClientId`) REFERENCES `SaleReturn`(`marketId`, `clientId`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `PurchaseItem` ADD CONSTRAINT `PurchaseItem_marketId_purchaseClientId_fkey` FOREIGN KEY (`marketId`, `purchaseClientId`) REFERENCES `Purchase`(`marketId`, `clientId`) ON DELETE CASCADE ON UPDATE CASCADE;

