-- THIẾT KẾ CSDL
CREATE DATABASE customer_management ;
USE customer_management ;

-- THIẾT KẾ BẢNG 
CREATE TABLE Customers(
	Customer_ID	VARCHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(30) NOT NULL,
	Phone_Number VARCHAR(30) UNIQUE,
    Email VARCHAR(20) NOT NULL,
    Register_Date DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Internet_Packages(
	Package_ID	VARCHAR(10) PRIMARY KEY,
    Package_Name VARCHAR(20) NOT NULL,
	Max_Speed INT CHECK (Max_Speed > 0) ,
    Monthly_Fee INT NOT NULL
);

CREATE TABLE Subscriptions(
	Subscription_ID VARCHAR(25) PRIMARY KEY,
	Customer_ID VARCHAR(5) NOT NULL,
	Package_ID VARCHAR(10) NOT NULL,
    Start_Date DATE ,
	End_Date DATE ,
    Status VARCHAR(10),
    FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID) ,
    FOREIGN KEY (Package_ID) REFERENCES Internet_Packages(Package_ID)
);

CREATE TABLE Support_Tickets(
	Ticket_ID VARCHAR(25) PRIMARY KEY,	
    Subscription_ID	VARCHAR(25) NOT NULL,
    Created_Date DATE ,
    Issue_Content VARCHAR(30) NOT NULL,
    Status VARCHAR(15),
    FOREIGN KEY (Subscription_ID) REFERENCES Subscriptions(Subscription_ID)
);

CREATE TABLE Ticket_Processing_Log(
	Log_ID VARCHAR(10) PRIMARY KEY,	
    Ticket_ID VARCHAR(25) NOT NULL,
	Action_Detail VARCHAR(35) NOT NULL,
	Recorded_At DATETIME NOT NULL,
	Processor VARCHAR(20) NOT NULL,
    FOREIGN KEY (Ticket_ID) REFERENCES Support_Tickets(Ticket_ID)
);

-- CHÈN DỮ LIỆU 
INSERT INTO Customers
VALUES ('C001',	'Nguyen Minh Quan',	'0901112233', 'quan.nm@gmail.com', '2024-01-10'),
	   ('C002',	'Tran Bao Chau', '0988777666',	'chau.tb@yahoo.com', '2024-04-15'),
	   ('C003',	'Le Hoang Kiet',	'0903334455',	'kiet.lh@gmail.com',	'2025-03-20'),
	   ('C004',	'Pham Gia Bao',	'0355556677',	'bao.pg@outlook.com',	'2025-09-01'),
	   ('C005',	'Hoang Minh Thu',	'0779998811',	'thu.hm@gmail.com',	'2026-02-01');
       
INSERT INTO Internet_Packages
VALUES ('PKG01',	'Fiber Basic',	100,	250000),
	   ('PKG02',	'Fiber Premium',	300,	500000),
	   ('PKG03',	'Fiber Business',	500,	1200000),
	   ('PKG04',	'Gaming Ultra',	1000,	2000000),
	   ('PKG05',	'Home Economy',	50,	180000);

INSERT INTO  Subscriptions
VALUES 
('SUB101',	'C001',	'PKG01',	'2024-01-10',	'2025-01-10',	'Expired'),
('SUB102',	'C002',	'PKG02',	'2024-04-15',	'2026-04-15',	'Active'),
('SUB103',	'C003',	'PKG03',	'2025-03-20',	'2027-03-20',	'Active'),
('SUB104',	'C004',	'PKG05',	'2025-09-01',	'2026-09-01',	'Active'),
('SUB105',	'C005',	'PKG04',	'2026-02-01',	'2027-02-01',	'Active');
       
INSERT INTO Support_Tickets
VALUES 
('TIC901',	'SUB102',   '2024-06-01',	'Mat ket noi internet',	   'Resolved'),
('TIC902',	'SUB103',	'2025-05-10',	'Mang cham vao buoi toi',	'Pending'),
('TIC903',	'SUB101',	'2024-11-15',	'Loi modem wifi',	'Resolved'),
('TIC904',	'SUB104',	'2025-12-20',	'Khong vao duoc mang',	'Rejected'),
('TIC905',	'SUB105',	'2026-03-05',	'Yeu cau nang cap modem',	'Pending');

INSERT INTO Ticket_Processing_Log
VALUES 
('L001',	'TIC901',	'Da kiem tra duong truyen',	'2024-06-01 09:00',	'Staff_01'),
('L002',	'TIC901',	'Hoan tat sua loi internet',	'2024-06-01 14:00',	'Staff_01'),
('L003',	'TIC902',	'Dang xu ly toc do mang',	'2025-05-11 10:30',	'Staff_02'),
('L004',	'TIC904',	'Tu choi ho tro do loi khach hang',	'2025-12-21 15:00',	'Staff_03'),
('L005',	'TIC905',	'Da tiep nhan yeu cau nang cap',	'2026-03-05 16:30',	'Staff_04');

-- VIẾT CÂU LỆNH TĂNG GIÁ CƯỚC HÀNG THÁNG THÊM 10% CHO CÁC GÓI CÓ TỐC ĐỘ MẠNG TRÊN 300 MBPS.
UPDATE internet_packages
SET Monthly_Fee = Monthly_Fee*1.1
WHERE Max_Speed > 300 ;

-- VIẾT CÂU LỆNH XÓA CÁC NHẬT KÝ XỬ LÝ ĐƯỢC GHI NHẬN TRƯỚC NGÀY '2025-01-01'.
DELETE FROM ticket_processing_log
WHERE Recorded_At < '2025-01-01';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- CÂU 1
SELECT * FROM subscriptions
WHERE Status = 'Active' 
AND YEAR(End_Date) = 2027 ;

-- CÂU 2
SELECT Full_Name, Email 
FROM Customers 
WHERE Full_Name LIKE'%Hoang%' 
AND YEAR(Register_Date) >= 2025 ; 

-- CÂU 3
SELECT * FROM internet_packages
ORDER BY Monthly_Fee DESC
LIMIT 3 OFFSET 1 ;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- CÂU 1
SELECT Full_Name, Package_Name, s.Start_Date, ST.Issue_Content
FROM support_tickets st
LEFT JOIN subscriptions s ON s.Subscription_ID = st.Subscription_ID
JOIN Customers c ON c.Customer_ID = s.Customer_ID
JOIN internet_packages i ON i.Package_ID = s.Package_ID ;

-- CÂU 2
SELECT Full_Name, COUNT(Ticket_ID) quantity_resolved 
FROM support_tickets st
JOIN subscriptions s ON s.Subscription_ID = st.Subscription_ID
JOIN Customers c  ON c.Customer_ID = s.Customer_ID
WHERE st.Status = 'Resolved'
GROUP BY c.Customer_id ;

-- CÂU 3
SELECT ip.Package_Name, COUNT(s.Subscription_ID)
FROM internet_packages ip
JOIN subscriptions s ON s.Package_ID = ip.Package_ID
GROUP BY s.Customer_ID , ip.Package_Name
ORDER BY COUNT(s.Subscription_ID) DESC 
LIMIT 1;

-- PHẦN 4: INDEX VÀ VIEW
-- CÂU 1
CREATE INDEX idx_subscription_status_date ON Subscriptions(Start_Date, Status) ;

-- CÂU 2 
CREATE VIEW  vw_customer_package_summary AS
SELECT Full_Name, COUNT(ip.Package_ID) Quantity, SUM(Monthly_Fee) Total
FROM internet_packages ip
JOIN subscriptions s ON s.Package_ID = ip.Package_ID
JOIN Customers c  ON c.Customer_ID = s.Customer_ID 
WHERE s.Status = 'Active'
GROUP BY c.Customer_ID, c.Full_Name ;

-- PHẦN 5: TRIGGER 
-- CÂU 1
DELIMITER //
CREATE TRIGGER trg_after_ticket_resolved
AFTER UPDATE ON support_tickets
FOR EACH ROW 
BEGIN 
	IF NEW.Status = 'Resolved' THEN
    INSERT INTO Ticket_Processing_Log(Ticket_ID, Action_Detail)
    VALUES (NEW.Ticket_ID, 'Issue resolved successfully') ;
    END IF ;
END // 
DELIMITER ;

-- CÂU 2
DELIMITER //
CREATE TRIGGER block_delete_service 
AFTER DELETE ON subscriptions 
FOR EACH ROW
BEGIN 
	IF OLD.Status = 'Active' THEN
    SIGNAL SQLSTATE '45000' ;
    END IF ;
END //
DELIMITER ;


-- PHẦN 6: STORED PROCEDURE & TRANSACTION 
-- CÂU 1
DELIMITER //
CREATE PROCEDURE sp_check_package_speed( IN p_package_id varchar(10), OUT p_message varchar(50))
BEGIN 
	DECLARE v_max_speed int ;
    SELECT Max_Speed INTO v_max_speed
    FROM internet_packages ;
    IF v_max_speed >= 500 THEN
    SET p_message = 'High Speed' ;
    ELSE 
    SET p_message = 'Nomal Speed' ;
    END IF ;
END //
DELIMITER ; 

-- CÂU 2
DELIMITER //
CREATE PROCEDURE sp_cancel_subscription(IN p_Subscription_ID varchar(25), IN p_ticket_ID varchar(25)  , OUT p_message varchar(30) )
BEGIN    
	START TRANSACTION ;
    UPDATE subscriptions
    SET status ='Cancelled';
    
END //
DELIMITER ;
