-- Phần 1: Tạo CSDL và các bảng

CREATE DATABASE FUELS_SYSTEM;
USE FUELS_SYSTEM;

CREATE TABLE FuelTypes(
	fuel_type_id VARCHAR(5) PRIMARY KEY NOT NULL,
    fuel_name VARCHAR(100) NOT NULL,
    supplier VARCHAR(100) NOT NULL,
    current_stock DECIMAL(10,2) NOT NULL,
    price_per_liter DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL
);

CREATE TABLE Pumps(
	pump_id VARCHAR(5) PRIMARY KEY NOT NULL,
    pump_location VARCHAR(100) NOT NULL,
    fuel_type_id VARCHAR(5) NOT NULL,
    last_maintenance DATE,
    pump_type VARCHAR(50) NOT NULL,
    FOREIGN KEY (fuel_type_id) REFERENCES FuelTypes(fuel_type_id)
);

CREATE TABLE Transactions(
	transaction_id INT PRIMARY KEY NOT NULL,
    pump_id VARCHAR(5) NOT NULL,
    customer_name VARCHAR(100),
    transaction_date DATETIME NOT NULL,
    liters_sold DECIMAL(10,2) NOT NULL,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (pump_id) REFERENCES Pumps(pump_id)
);

CREATE TABLE Staff(
	staff_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    shift_type VARCHAR(50) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    base_salary DECIMAL(10,2) NOT NULL
);

-- Phần 2: Chèn dữ liệu và Thao tác

INSERT INTO FuelTypes VALUES
('F01', 'Xăng A95', 'Petrolimex', 5000.00, 24000.00, 'Available'), 
('F02', 'Xăng E5', 'PV Oil', 3000.00, 22500.00, 'Available'), 
('F03', 'Dầu Diesel', 'Petrolimex', 2000.00, 21000.00, 'Available'), 
('F04', 'Xăng A97', 'SGS', 500.00, 28000.00, 'Out of stock'), 
('F05', 'Dầu Hỏa', 'PV Oil', 1000.00, 19000.00, 'Maintenance');

INSERT INTO Pumps VALUES
('P01', 'Khu A1', 'F01', '2025-01-10', 'Digital'), 
('P02', 'Khu A2', 'F02', '2025-01-12', 'Digital'), 
('P03', 'Khu B1', 'F03', '2025-02-15', 'High-Speed'), 
('P04', 'Khu B2', 'F01', '2025-03-01', 'Analog'), 
('P05', 'Khu C1', 'F02', '2025-03-10', 'Digital');

INSERT INTO Transactions VALUES
(1, 'P01', 'Nguyễn Văn An', '2025-11-10 08:30:00', 10.50, 252000.00),
(2, 'P03', 'Trần Thị Bình', '2025-11-12 14:00:00', 50.00, 1050000.00), 
(3, 'P05', 'Lê Minh Tâm', '2025-11-15 19:30:00', 5.00, 112500.00), 
(4, 'P01', 'Nguyễn Thu Hà', '2025-12-01 07:45:00', 20.00, 480000.00),
(5, 'P02', 'Phạm Bảo Nam', '2025-12-05 10:20:00', 15.00, 337500.00), 
(6, 'P03', 'Nguyễn Văn An', '2025-12-10 16:15:00', 40.00, 840000.00);

INSERT INTO Staff VALUES
('S01', 'Nguyễn Hùng Dũng', 'Morning', '0912345678', 8000000.00), 
('S02', 'Trần Hoài Nam', 'Afternoon', '0987654321', 8500000.00), 
('S03', 'Lê Thu Thủy', 'Night', '0978123456', 9500000.00), 
('S04', 'Phạm Minh Tú', 'Morning', '0909876543', 8000000.00), 
('S05', 'Hoàng Bảo Long', 'Afternoon', '0911222333', 8500000.00);


ALTER TABLE FuelTypes ADD CONSTRAINT chk_price_per_liter CHECK(price_per_liter > 0);
ALTER TABLE FuelTypes MODIFY status VARCHAR(20) DEFAULT 'Available';	
ALTER TABLE Staff ADD COLUMN rating INT;


-- Yêu cầu cập nhật/xóa:

UPDATE Staff
SET shift_type = 'Afternoon'
WHERE staff_id = 'SO2';

UPDATE FuelTypes
SET price_per_liter = price_per_liter * 0.98
WHERE supplier = 'Petrolimex';

DELETE FROM Transactions WHERE liters_sold < 10;

UPDATE FuelTypes
SET status = 'Out of stock'
WHERE current_stock < 1000;

UPDATE Transactions
SET customer_name = 'Khách vãng lai'
WHERE (transaction_date BETWEEN '2025-11-01 00:00:00' AND '2025-11-30 23:59:59') AND customer_name IS NULL;


-- Phần 3: Truy vấn dữ liệu
-- Cơ bản:
-- Câu 1:
SELECT * FROM FuelTypes
WHERE price_per_liter BETWEEN 20000 AND 25000;

-- Câu 2:
SELECT full_name, phone
FROM Staff
WHERE full_name LIKE 'Nguyễn%';

-- Câu 3:
SELECT fuel_name, supplier
FROM FuelTypes
ORDER BY current_stock DESC;

-- Câu 4:
SELECT * FROM Staff
ORDER BY base_salary DESC
LIMIT 3;

-- Câu 5:
SELECT * FROM Transactions
WHERE transaction_date BETWEEN '2025-11-01 00:00:00' AND '2025-11-30 23:59:59';

-- Câu 6: 
SELECT * FROM FuelTypes
WHERE fuel_name LIKE 'Xăng%' OR fuel_name LIKE '%Diesel';

-- Câu 7:
SELECT * FROM Transactions
WHERE liters_sold BETWEEN 15 AND 45;

-- Câu 8:
SELECT * FROM Staff
ORDER BY full_name ASC;

-- Nâng cao:
-- Câu 1:
SELECT t.transaction_id, t.customer_name, f.fuel_name, t.total_amount
FROM Transactions t
JOIN Pumps p ON t.pump_id = p.pump_id
JOIN FuelTypes f ON p.fuel_type_id = f.fuel_type_id
WHERE p.pump_type = 'Digital';

-- Câu 2:
SELECT supplier, COUNT(fuel_type_id) AS total_fuel_types
FROM FuelTypes
GROUP BY supplier;

-- Câu 3:
SELECT p.pump_id, IFNULL(SUM(t.liters_sold),0) AS total_liters_sold
FROM Pumps p
LEFT JOIN Transactions t ON p.pump_id = t.pump_id
GROUP BY p.pump_id;

-- Câu 4: 
SELECT fuel_name 
FROM FuelTypes
WHERE fuel_type_id NOT IN (
    SELECT DISTINCT p.fuel_type_id 
    FROM Pumps p 
    JOIN Transactions t ON p.pump_id = t.pump_id
);

-- Câu 5:
SELECT pump_id, SUM(total_amount) AS total_revenue
FROM Transactions
GROUP BY pump_id;

-- Câu 6:
SELECT t.customer_name
FROM Transactions t
JOIN Pumps p ON t.pump_id = p.pump_id
GROUP BY t.customer_name
HAVING COUNT(DISTINCT p.fuel_type_id) >= 2;

-- Câu 7:
SELECT * FROM FuelTypes
WHERE price_per_liter = (SELECT MAX(price_per_liter) FROM FuelTypes);

-- Câu 8:
SELECT DISTINCT p.*
FROM Pumps p
JOIN Transactions t ON p.pump_id = t.pump_id
WHERE p.pump_location LIKE 'Khu A%';




