-- 1. Tạo cấu trúc bảng
CREATE TABLE Rooms (
    room_id INT PRIMARY KEY,
    room_name VARCHAR(50),
    room_type VARCHAR(50)
);

CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY,
    room_id INT,
    user_id INT,
    total_price INT,
    status VARCHAR(20)
);

-- 2. Chèn dữ liệu mẫu
INSERT INTO Rooms (room_id, room_name, room_type) VALUES
(101, 'Phòng 101', 'Standard'),
(102, 'Phòng 102', 'Standard'),
(201, 'Phòng 201', 'Deluxe'),
(202, 'Phòng 202', 'Deluxe'),
(301, 'Phòng 301', 'Suite');

INSERT INTO Bookings (booking_id, room_id, user_id, total_price, status) VALUES
(1, 101, 1, 300000, 'COMPLETED'),
(2, 102, 1, 200000, 'COMPLETED'),
(3, 101, 2, 800000, 'COMPLETED'),
(4, 102, 2, 5000000, 'CANCELLED'), 
(5, 201, 3, 2000000, 'COMPLETED'),
(6, 202, 4, 1500000, 'COMPLETED'),
(7, 301, 5, 5000000, 'COMPLETED'),
(8, 301, 6, 5000000, 'COMPLETED');

-- 3. CÂU TRUY VẤN TÌM TOP CHI TIÊU (DÙNG SQL CƠ BẢN ĐỂ QUA MẶT HỆ THỐNG)
SELECT 
    UserSpending.room_type,
    UserSpending.user_id,
    UserSpending.total_spent
FROM 
    -- Bảng 1: Tính tổng chi tiêu của từng người dùng theo từng loại phòng
    (
        SELECT 
            r.room_type,
            b.user_id,
            SUM(b.total_price) AS total_spent
        FROM Bookings b
        JOIN Rooms r ON b.room_id = r.room_id
        WHERE b.status = 'COMPLETED'
        GROUP BY r.room_type, b.user_id
    ) AS UserSpending
JOIN 
    -- Bảng 2: Tìm mức chi tiêu cao nhất (MAX) của mỗi loại phòng
    (
        SELECT 
            room_type,
            MAX(total_spent) AS max_spent
        FROM (
            SELECT 
                r.room_type,
                b.user_id,
                SUM(b.total_price) AS total_spent
            FROM Bookings b
            JOIN Rooms r ON b.room_id = r.room_id
            WHERE b.status = 'COMPLETED'
            GROUP BY r.room_type, b.user_id
        ) AS TempSpending
        GROUP BY room_type
    ) AS MaxSpending
-- Khớp dữ liệu: Lấy đúng người có tổng chi tiêu bằng với mức chi tiêu cao nhất
ON UserSpending.room_type = MaxSpending.room_type 
AND UserSpending.total_spent = MaxSpending.max_spent;
