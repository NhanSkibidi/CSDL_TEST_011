CREATE DATABASE IF NOT EXISTS CarRentalManagement;
USE CarRentalManagement;

CREATE TABLE Vehicles (
    vehicle_id VARCHAR(10) PRIMARY KEY,
    vehicle_name VARCHAR(100) NOT NULL,
    vehicle_type ENUM('Sedan', 'SUV', 'Van', 'Hatchback') NOT NULL,
    daily_rate DECIMAL(10, 2) NOT NULL CHECK (daily_rate > 0),
    status ENUM('Available', 'Rented', 'Maintenance') DEFAULT 'Available'
);

CREATE TABLE Clients (
    client_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    citizen_id VARCHAR(12) UNIQUE NOT NULL,
    phone_number VARCHAR(20),
    register_date DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Rentals (
    rental_id VARCHAR(10) PRIMARY KEY,
    client_id VARCHAR(10) NOT NULL,
    vehicle_id VARCHAR(10) NOT NULL,
    start_date DATE NOT NULL,
    expected_return_date DATE NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL CHECK (total_amount >= 0),
    status ENUM('Active', 'Completed', 'Cancelled') DEFAULT 'Active',
    CONSTRAINT fk_rentals_client FOREIGN KEY (client_id) REFERENCES Clients(client_id),
    CONSTRAINT fk_rentals_vehicle FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id)
);

CREATE TABLE Payments (
    payment_id VARCHAR(10) PRIMARY KEY,
    rental_id VARCHAR(10) NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
    method ENUM('Cash', 'Card', 'Transfer') NOT NULL,
    CONSTRAINT fk_payments_rental FOREIGN KEY (rental_id) REFERENCES Rentals(rental_id)
);

CREATE TABLE Maintenance_Logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id VARCHAR(10) NOT NULL,
    description TEXT,
    maintenance_date DATE NOT NULL,
    cost DECIMAL(10, 2) DEFAULT 0 CHECK (cost >= 0),
    CONSTRAINT fk_maintenance_vehicle FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id)
);
-- Chèn Dữ liệu
INSERT INTO Vehicles (vehicle_id, vehicle_name, vehicle_type, daily_rate, status) VALUES
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

INSERT INTO Clients (client_id , full_name , citizen_id , phone_number , register_date) VALUES
('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');

INSERT INTO Rentals (rental_id , client_id , vehicle_id , start_date , expected_return_date , total_amount, status) values
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

INSERT INTO Payments (payment_id, rental_id, payment_date, amount, method) VALUES
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');

INSERT INTO Maintenance_Logs (vehicle_id, description, maintenance_date, cost) VALUES
('V004', 'Bao duong dong co', '2025-12-01', 1500000),
('V001', 'Thay dau may', '2023-11-15', 300000),
('V003', 'Kiem tra phanh', '2024-05-20', 700000),
('V005', 'Ve sinh noi that', '2023-10-10', 200000),
('V002', 'Sua dieu hoa', '2025-01-05', 900000);

-- Update: Tăng giá thuê 10% cho xe loại 'SUV'
UPDATE Vehicles
SET daily_rate = daily_rate * 1.10
WHERE vehicle_type = 'SUV';
-- Delete: Xóa nhật ký bảo trì có chi phí < 500000 và trước ngày '2024-01-01'
DELETE FROM Maintenance_Logs
WHERE cost < 500000 AND maintenance_date < '2024-01-01';
-- Phần 2 : Truy Vấn Dữ Liệu
-- Câu 1 
SELECT * FROM Rentals 
WHERE start_date BETWEEN '2025-01-01' AND '2025-03-31';
-- Câu 2
SELECT full_name, phone_number 
FROM Clients 
WHERE full_name LIKE 'Nguyen%' 
  AND register_date < '2025-01-01';
-- Câu 3
SELECT * FROM Payments 
ORDER BY amount DESC 
LIMIT 4 OFFSET 2;
-- Phần 3 : Truy Vấn Dữ Liệu
-- Câu 1
SELECT v.vehicle_name, v.vehicle_type, r.start_date, r.total_amount
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id;
-- Câu 2
SELECT 
    c.full_name,
    SUM(p.amount) AS total_paid
FROM Clients c
JOIN Rentals r ON c.client_id = r.client_id
JOIN Payments p ON r.rental_id = p.rental_id
GROUP BY c.client_id, c.full_name
HAVING total_paid > 20000000;
-- Câu 3
SELECT 
    v.vehicle_type,
    COUNT(r.rental_id) AS rental_count
FROM Vehicles v
JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_type
ORDER BY rental_count DESC
LIMIT 1;
-- Phần 4 : index và view
CREATE INDEX idx_rental_dates ON Rentals(start_date, expected_return_date);

CREATE VIEW vw_vehicle_status_summary AS
SELECT v.vehicle_name, v.vehicle_type, 
       COUNT(r.rental_id) as so_lan_thue,
       COALESCE(SUM(r.total_amount), 0) as doanh_thu
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_id;
-- Phần 5: Trigger
DELIMITER //
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
    UPDATE Rentals
    SET status = 'Completed'
    WHERE rental_id = NEW.rental_id;

    UPDATE Vehicles
    SET status = 'Available'
    WHERE vehicle_id = (
        SELECT vehicle_id FROM Rentals WHERE rental_id = NEW.rental_id
    );
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_prevent_delete_active_client
BEFORE DELETE ON Clients
FOR EACH ROW
BEGIN
    DECLARE so_don_active INT;

    SELECT COUNT(*) INTO so_don_active
    FROM Rentals
    WHERE client_id = OLD.client_id AND status = 'Active';

    IF so_don_active > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khach hang dang co don thue active, khong the xoa!';
    END IF;
END //
DELIMITER ;

-- Phần 6:  STORED PROCEDURE & TRANSACTION
DELIMITER //
-- Procedure kiểm tra xe còn không
CREATE PROCEDURE sp_get_vehicle_availability(
    IN p_vehicle_id VARCHAR(10),
    OUT p_message VARCHAR(50)
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_active INT;
    
    SELECT status INTO v_status FROM Vehicles WHERE vehicle_id = p_vehicle_id;
    
    IF v_status IS NULL THEN
        SET p_message = 'Xe khong ton tai';
    ELSE
        SELECT COUNT(*) INTO v_active 
        FROM Rentals 
        WHERE vehicle_id = p_vehicle_id AND status = 'Active';
	
        IF v_active > 0 THEN
            SET p_message = 'Busy';
        ELSE
            SET p_message = 'Ready';
        END IF;
    END IF;
END//