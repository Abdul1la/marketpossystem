-- Minimal seed so the dashboard is usable immediately after import.
-- Run this AFTER mysql_schema.sql.
--
-- ⚠️ The owner password is PLAINTEXT here for the demo. Before real production,
--    switch the dashboard login to bcrypt and store a hashed password.

INSERT INTO `Owner` (`id`, `email`, `password`, `fullName`)
VALUES (1, 'owner@demo.com', 'demo1234', 'Demo Owner');

INSERT INTO `Market` (`id`, `ownerId`, `name`)
VALUES (1, 1, 'Sunrise Market');

INSERT INTO `Setting` (`marketId`, `marketName`, `address`, `phone`, `receiptFooter`)
VALUES (1, 'Sunrise Market', 'Main Road', '555-9000', 'Visit again soon.');

-- Pairing code the POS till enters once to bind to this market.
INSERT INTO `PairingCode` (`code`, `marketId`, `expiresAt`)
VALUES ('DEMO1234', 1, '2099-12-31 00:00:00');
