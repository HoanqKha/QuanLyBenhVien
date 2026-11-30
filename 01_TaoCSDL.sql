IF DB_ID(N'QLBenhVien') IS NULL CREATE DATABASE QLBenhVien;
GO
USE QLBenhVien;
GO
IF OBJECT_ID('dbo.Khoa','U') IS NOT NULL THROW 50001, N'Cơ sở dữ liệu đã có bảng. Hãy dùng database mới để chạy lại.', 1;
SET XACT_ABORT ON;
BEGIN TRAN;
CREATE TABLE Khoa (
    MaKhoa INT PRIMARY KEY,
    TenKhoa NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE BacSi (
    MaBS INT PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    MaKhoa INT NOT NULL REFERENCES Khoa(MaKhoa)
);

CREATE TABLE BenhNhan (
    MaBN INT PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE NOT NULL,
    GioiTinh NVARCHAR(10) NOT NULL CHECK (GioiTinh IN (N'Nam',N'Nữ',N'Khác')),
    SDT VARCHAR(15) NOT NULL
);

CREATE TABLE PhongBenh (
    MaPhong INT PRIMARY KEY,
    MaKhoa INT NOT NULL REFERENCES Khoa(MaKhoa),
    TenPhong NVARCHAR(50) NOT NULL,
    SoGiuong INT NOT NULL CHECK (SoGiuong > 0),
    UNIQUE (MaKhoa, TenPhong)
);

CREATE TABLE LichHen (
    MaHen INT PRIMARY KEY,
    MaBN INT NOT NULL REFERENCES BenhNhan(MaBN),
    MaBS INT NOT NULL REFERENCES BacSi(MaBS),
    GioHen DATETIME2(0) NOT NULL,
    TrangThai NVARCHAR(20) NOT NULL CHECK (TrangThai IN (N'Đã khám',N'Chờ khám',N'Đã hủy')),
    UNIQUE (MaBS, GioHen)
);

CREATE TABLE HoSoBenhAn (
    MaHS INT PRIMARY KEY,
    MaHen INT NOT NULL UNIQUE REFERENCES LichHen(MaHen),
    NgayKham DATE NOT NULL,
    ChanDoan NVARCHAR(200) NOT NULL
);

CREATE TABLE NhapVien (
    MaNV INT PRIMARY KEY,
    MaHS INT NOT NULL UNIQUE REFERENCES HoSoBenhAn(MaHS),
    MaPhong INT NOT NULL REFERENCES PhongBenh(MaPhong),
    NgayNhap DATE NOT NULL,
    NgayRa DATE NULL,
    CONSTRAINT CK_NhapVien_NgayRa
        CHECK (NgayRa >= NgayNhap)
);

CREATE TABLE Thuoc (
    MaThuoc INT PRIMARY KEY,
    TenThuoc NVARCHAR(100) NOT NULL,
    DonVi NVARCHAR(30) NOT NULL,
    DonGia DECIMAL(12,2) NOT NULL CHECK (DonGia >= 0)
);

CREATE TABLE DonThuoc (
    MaDon INT PRIMARY KEY,
    MaHS INT NOT NULL UNIQUE REFERENCES HoSoBenhAn(MaHS),
    LoiDan NVARCHAR(200) NOT NULL
);

CREATE TABLE ChiTietDonThuoc (
    MaDon INT NOT NULL REFERENCES DonThuoc(MaDon),
    MaThuoc INT NOT NULL REFERENCES Thuoc(MaThuoc),
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    LieuDung NVARCHAR(100) NOT NULL,
    PRIMARY KEY (MaDon, MaThuoc)
);

CREATE TABLE HoaDon (
    MaHD INT PRIMARY KEY,
    MaHS INT NOT NULL UNIQUE REFERENCES HoSoBenhAn(MaHS),
    NgayLap DATE NOT NULL,
    TrangThai NVARCHAR(20) NOT NULL CHECK (TrangThai IN (N'Đã thanh toán',N'Chưa thanh toán'))
);

CREATE TABLE ChiTietHoaDon (
    MaHD INT NOT NULL REFERENCES HoaDon(MaHD),
    STT INT NOT NULL CHECK (STT > 0),
    NoiDung NVARCHAR(100) NOT NULL,
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGia DECIMAL(12,2) NOT NULL CHECK (DonGia >= 0),
    PRIMARY KEY (MaHD, STT)
);

INSERT INTO Khoa VALUES
(1,N'Nội tổng quát'),(2,N'Ngoại'),(3,N'Nhi');
INSERT INTO BacSi VALUES
(1,N'Nguyễn Văn An',1),(2,N'Trần Thị Mai',2),(3,N'Lê Minh Đức',3),(4,N'Phạm Thu Hà',1);
INSERT INTO BenhNhan VALUES
(1,N'Hoàng Minh Anh','20000112',N'Nam','0900000001'),(2,N'Võ Thị Lan','19980520',N'Nữ','0900000002'),(3,N'Nguyễn Gia Bảo','20160410',N'Nam','0900000003'),(4,N'Trần Minh Tú','19930718',N'Nam','0900000004'),(5,N'Lê Thị Hoa','20021122',N'Nữ','0900000005');
INSERT INTO PhongBenh VALUES
(1,1,N'N101',4),(2,2,N'N201',2),(3,3,N'N301',4);
INSERT INTO LichHen VALUES
(1,1,1,'2026-11-20T08:00:00',N'Đã khám'),(2,2,2,'2026-11-20T09:00:00',N'Đã khám'),(3,3,3,'2026-11-21T08:00:00',N'Đã khám'),(4,1,4,'2026-11-22T09:00:00',N'Đã khám'),(5,4,1,'2026-11-30T14:00:00',N'Chờ khám'),(6,2,2,'2026-11-30T15:00:00',N'Đã hủy');
INSERT INTO HoSoBenhAn VALUES
(1,1,'20261120',N'Viêm họng'),(2,2,'20261120',N'Đau bụng cần theo dõi'),(3,3,'20261121',N'Viêm đường hô hấp'),(4,4,'20261122',N'Tái khám');
INSERT INTO NhapVien VALUES
(1,2,2,'20261120','20261123'),(2,3,3,'20261121',NULL);
INSERT INTO Thuoc VALUES
(1,N'Thuốc A',N'Viên',2000),(2,N'Thuốc B',N'Gói',5000),(3,N'Thuốc C',N'Chai',30000),(4,N'Thuốc D',N'Viên',4000);
INSERT INTO DonThuoc VALUES
(1,1,N'Theo hướng dẫn bác sĩ'),(2,3,N'Theo hướng dẫn bác sĩ'),(3,4,N'Theo hướng dẫn bác sĩ');
INSERT INTO ChiTietDonThuoc VALUES
(1,1,10,N'Theo chỉ định'),(1,2,5,N'Theo chỉ định'),(2,3,1,N'Theo chỉ định'),(3,1,6,N'Theo chỉ định');
INSERT INTO HoaDon VALUES
(1,1,'20261120',N'Đã thanh toán'),(2,2,'20261123',N'Đã thanh toán'),(3,3,'20261121',N'Chưa thanh toán'),(4,4,'20261122',N'Đã thanh toán');
INSERT INTO ChiTietHoaDon VALUES
(1,1,N'Khám bệnh',1,150000),(1,2,N'Thuốc A',10,2000),(1,3,N'Thuốc B',5,5000),(2,1,N'Khám bệnh',1,200000),(2,2,N'Phòng bệnh',3,300000),(3,1,N'Khám bệnh',1,150000),(3,2,N'Thuốc C',1,30000),(4,1,N'Tái khám',1,100000),(4,2,N'Thuốc A',6,2000);
COMMIT;
GO
