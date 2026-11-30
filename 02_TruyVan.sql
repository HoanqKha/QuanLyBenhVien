USE QLBenhVien;
GO

-- 1. Danh sách bệnh nhân
SELECT *
FROM BenhNhan;
GO

-- 2. Bác sĩ khoa Nội tổng quát
SELECT b.MaBS, b.HoTen
FROM BacSi b
JOIN Khoa k ON b.MaKhoa = k.MaKhoa
WHERE k.TenKhoa = N'Nội tổng quát';
GO

-- 3. Lịch hẹn chờ khám
SELECT MaHen, GioHen
FROM LichHen
WHERE TrangThai = N'Chờ khám'
ORDER BY GioHen;
GO

-- 4. Tìm bệnh nhân theo tên
SELECT *
FROM BenhNhan
WHERE HoTen LIKE N'%Minh%';
GO

-- 5. Lịch hẹn kèm tên bệnh nhân và bác sĩ
SELECT l.MaHen,
       n.HoTen AS BenhNhan,
       b.HoTen AS BacSi,
       l.GioHen
FROM LichHen l
JOIN BenhNhan n ON l.MaBN = n.MaBN
JOIN BacSi b ON l.MaBS = b.MaBS;
GO

-- 6. Số bác sĩ mỗi khoa
SELECT k.TenKhoa,
       COUNT(b.MaBS) AS SoBS
FROM Khoa k
LEFT JOIN BacSi b ON k.MaKhoa = b.MaKhoa
GROUP BY k.MaKhoa, k.TenKhoa;
GO

-- 7. Bệnh nhân chưa có lịch hẹn
SELECT n.*
FROM BenhNhan n
WHERE NOT EXISTS (
    SELECT 1
    FROM LichHen l
    WHERE l.MaBN = n.MaBN
);
GO

-- 8. Bệnh nhân đang nội trú
SELECT n.HoTen,
       p.TenPhong,
       v.NgayNhap
FROM NhapVien v
JOIN HoSoBenhAn h ON v.MaHS = h.MaHS
JOIN LichHen l ON h.MaHen = l.MaHen
JOIN BenhNhan n ON l.MaBN = n.MaBN
JOIN PhongBenh p ON v.MaPhong = p.MaPhong
WHERE v.NgayRa IS NULL;
GO

-- 9. Số giường đang sử dụng theo phòng
SELECT p.MaPhong,
       p.TenPhong,
       p.SoGiuong,
       COUNT(v.MaNV) AS DangDung
FROM PhongBenh p
LEFT JOIN NhapVien v 
    ON p.MaPhong = v.MaPhong
    AND v.NgayRa IS NULL
GROUP BY p.MaPhong, p.TenPhong, p.SoGiuong;
GO

-- 10. Chi tiết đơn thuốc
SELECT c.MaDon,
       t.TenThuoc,
       c.SoLuong,
       c.LieuDung
FROM ChiTietDonThuoc c
JOIN Thuoc t ON c.MaThuoc = t.MaThuoc;
GO

-- 11. Thuốc chưa được kê
SELECT t.*
FROM Thuoc t
WHERE NOT EXISTS (
    SELECT 1
    FROM ChiTietDonThuoc c
    WHERE c.MaThuoc = t.MaThuoc
);
GO

-- 12. Tổng tiền mỗi hóa đơn
SELECT h.MaHD,
       COALESCE(SUM(c.SoLuong * c.DonGia), 0) AS TongTien
FROM HoaDon h
LEFT JOIN ChiTietHoaDon c ON h.MaHD = c.MaHD
GROUP BY h.MaHD;
GO

-- 13. Doanh thu đã thanh toán
SELECT SUM(c.SoLuong * c.DonGia) AS DoanhThu
FROM HoaDon h
JOIN ChiTietHoaDon c ON h.MaHD = c.MaHD
WHERE h.TrangThai = N'Đã thanh toán';
GO

-- 14. Hóa đơn chưa thanh toán
SELECT *
FROM HoaDon
WHERE TrangThai = N'Chưa thanh toán';
GO

-- 15. Bệnh nhân khám từ hai lần trở lên
SELECT n.MaBN,
       n.HoTen,
       COUNT(h.MaHS) AS SoLan
FROM BenhNhan n
JOIN LichHen l ON n.MaBN = l.MaBN
JOIN HoSoBenhAn h ON l.MaHen = h.MaHen
GROUP BY n.MaBN, n.HoTen
HAVING COUNT(h.MaHS) >= 2;
GO

-- 16. Lượt khám theo ngày
SELECT NgayKham,
       COUNT(*) AS SoLuot
FROM HoSoBenhAn
GROUP BY NgayKham
ORDER BY NgayKham;
GO

-- 17. Thuốc có giá cao nhất
SELECT *
FROM Thuoc
WHERE DonGia = (
    SELECT MAX(DonGia)
    FROM Thuoc
);
GO

-- 18. Số ngày nằm viện của ca đã ra viện
SELECT MaNV,
       DATEDIFF(DAY, NgayNhap, NgayRa) AS SoNgay
FROM NhapVien
WHERE NgayRa IS NOT NULL;
GO

-- 19. Bác sĩ chưa có hồ sơ khám
SELECT b.*
FROM BacSi b
WHERE NOT EXISTS (
    SELECT 1
    FROM LichHen l
    JOIN HoSoBenhAn h ON l.MaHen = h.MaHen
    WHERE l.MaBS = b.MaBS
);
GO

-- 20. Tổng số lượng từng thuốc đã kê
SELECT t.MaThuoc,
       t.TenThuoc,
       COALESCE(SUM(c.SoLuong), 0) AS TongSL
FROM Thuoc t
LEFT JOIN ChiTietDonThuoc c ON t.MaThuoc = c.MaThuoc
GROUP BY t.MaThuoc, t.TenThuoc;
GO

-- 21. Cập nhật số điện thoại (minh họa, hoàn tác)
BEGIN TRAN;

UPDATE BenhNhan
SET SDT = '0900000099'
WHERE MaBN = 1;

SELECT *
FROM BenhNhan
WHERE MaBN = 1;

ROLLBACK;
GO

-- 22. Xóa lịch đã hủy không có hồ sơ (minh họa, hoàn tác)
BEGIN TRAN;

DELETE FROM LichHen
WHERE TrangThai = N'Đã hủy'
    AND NOT EXISTS (
        SELECT 1
        FROM HoSoBenhAn h
        WHERE h.MaHen = LichHen.MaHen
    );

SELECT *
FROM LichHen;

ROLLBACK;
GO
