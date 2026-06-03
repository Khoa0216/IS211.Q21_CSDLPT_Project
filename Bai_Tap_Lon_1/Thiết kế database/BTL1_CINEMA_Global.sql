--------------------------------------------------------
-- ĐỒ ÁN: CƠ SỞ DỮ LIỆU PHÂN TÁN (IS211)
-- CHỦ ĐỀ: HỆ THỐNG RẠP CHIẾU PHIM (MASTER-DETAIL)
-- RDBMS : ORACLE DATABASE
-- VERSION: LƯỢC ĐỒ TOÀN CỤC (GLOBAL SCHEMA)
--------------------------------------------------------

-- =====================================================
-- BƯỚC 1: XÓA BẢNG CŨ (NẾU CÓ) ĐỂ CHẠY LẠI KHÔNG BỊ LỖI
-- =====================================================
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE CHI_TIET_VE CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE HOA_DON_GLOBAL CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE KHACH_HANG_GLOBAL CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE LICH_CHIEU CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE GHE CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE LOAI_GHE CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE PHONG_CHIEU CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE CUM_RAP CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE PHIM_GLOBAL CASCADE CONSTRAINTS';
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE != -942 THEN
         RAISE;
      END IF;
END;
/

-- =====================================================
-- BƯỚC 2: TẠO CÁC BẢNG NHÂN BẢN TOÀN PHẦN (REPLICATED)
-- =====================================================

-- 1. Bảng PHIM (Đã đổi thành GLOBAL)
CREATE TABLE PHIM_GLOBAL (
    MaPhim      VARCHAR2(20) PRIMARY KEY,
    TenPhim     NVARCHAR2(150) NOT NULL,
    TheLoai     NVARCHAR2(100),
    ThoiLuong   NUMBER(4),           -- Tính bằng phút
    -- Nhóm dữ liệu LOBs (Nặng)
    TomTat      CLOB,                -- Nội dung tóm tắt dài
    DaoDien     NVARCHAR2(100),
    URL_Trailer VARCHAR2(255)        -- Link video
);

-- 2. Bảng CỤM RẠP
CREATE TABLE CUM_RAP (
    MaRap       VARCHAR2(20) PRIMARY KEY,
    TenRap      NVARCHAR2(100) NOT NULL,
    DiaChi      NVARCHAR2(255),
    KhuVuc      VARCHAR2(10) CHECK (KhuVuc IN ('MB', 'MT', 'MN'))
);

-- 3. Bảng PHÒNG CHIẾU
CREATE TABLE PHONG_CHIEU (
    MaPhong     VARCHAR2(20) PRIMARY KEY,
    MaRap       VARCHAR2(20) NOT NULL,
    TenPhong    NVARCHAR2(50) NOT NULL,
    CONSTRAINT fk_Phong_Rap FOREIGN KEY (MaRap) REFERENCES CUM_RAP(MaRap)
);

-- 4. Bảng LOẠI GHẾ (Chuẩn hóa 3NF)
CREATE TABLE LOAI_GHE (
    MaLoai      VARCHAR2(10) PRIMARY KEY, -- VD: 'STD', 'VIP', 'CPL'
    TenLoai     NVARCHAR2(50) NOT NULL,
    PhuThu      NUMBER(12, 2) DEFAULT 0
);

-- 5. Bảng GHẾ
CREATE TABLE GHE (
    MaGhe       VARCHAR2(30) PRIMARY KEY, -- Format: MaPhong_TenGhe (VD: P01_A01)
    MaPhong     VARCHAR2(20) NOT NULL,
    MaLoai      VARCHAR2(10) NOT NULL,
    TenGhe      VARCHAR2(10) NOT NULL,
    CONSTRAINT fk_Ghe_Phong FOREIGN KEY (MaPhong) REFERENCES PHONG_CHIEU(MaPhong),
    CONSTRAINT fk_Ghe_Loai FOREIGN KEY (MaLoai) REFERENCES LOAI_GHE(MaLoai)
);

-- =====================================================
-- BƯỚC 3: TẠO BẢNG PHÂN MẢNH HỖN HỢP (HYBRID)
-- =====================================================

-- 6. Bảng KHÁCH HÀNG (Đã đổi thành GLOBAL)
CREATE TABLE KHACH_HANG_GLOBAL (
    MaKH            VARCHAR2(20) PRIMARY KEY,
    HoTen           NVARCHAR2(100) NOT NULL,
    KhuVucSinhSong  VARCHAR2(10) CHECK (KhuVucSinhSong IN ('MB', 'MT', 'MN')),
    Email           VARCHAR2(100),
    DiemTichLuy     NUMBER DEFAULT 0,
    -- Nhóm dữ liệu Bảo mật
    MatKhau         VARCHAR2(255) NOT NULL 
);

-- =====================================================
-- BƯỚC 4: TẠO CÁC BẢNG PHÂN MẢNH NGANG (HORIZONTAL)
-- =====================================================

-- 7. Bảng LỊCH CHIẾU
CREATE TABLE LICH_CHIEU (
    MaLich      VARCHAR2(20) PRIMARY KEY,
    MaPhim      VARCHAR2(20) NOT NULL,
    MaPhong     VARCHAR2(20) NOT NULL,
    NgayChieu   DATE NOT NULL,
    GioChieu    TIMESTAMP NOT NULL,
    GiaVe       NUMBER(12, 2) NOT NULL, -- Giá vé cơ bản của suất chiếu
    -- ĐÃ FIX: Trỏ về PHIM_GLOBAL
    CONSTRAINT fk_Lich_Phim FOREIGN KEY (MaPhim) REFERENCES PHIM_GLOBAL(MaPhim),
    CONSTRAINT fk_Lich_Phong FOREIGN KEY (MaPhong) REFERENCES PHONG_CHIEU(MaPhong)
);

-- 8. Bảng HÓA ĐƠN (Đã đổi thành GLOBAL)
CREATE TABLE HOA_DON_GLOBAL (
    MaHD            VARCHAR2(30) PRIMARY KEY,
    MaKH            VARCHAR2(20) NOT NULL,
    NgayMua         TIMESTAMP DEFAULT SYSTIMESTAMP,
    TongTienHD      NUMBER(12, 2) DEFAULT 0,
    PhuongThuc      VARCHAR2(20),    -- VD: Tiền mặt, VNPay
    NodeTao         VARCHAR2(20) CHECK (NodeTao IN ('NODE_MB', 'NODE_MT', 'NODE_MN')),
    -- Nhóm dữ liệu Tài chính/Kế toán nhạy cảm
    PhiGiaoDich     NUMBER(12, 2),   -- Phí trả cho ngân hàng
    MaGiaoDichNganHang VARCHAR2(100),-- Mã đối soát
    MaSoThue        VARCHAR2(20),    -- Mã số thuế công ty xuất VAT
    TenCongTyVAT    NVARCHAR2(255),
    
    -- ĐÃ FIX: Trỏ về KHACH_HANG_GLOBAL
    CONSTRAINT fk_HD_KH_G FOREIGN KEY (MaKH) REFERENCES KHACH_HANG_GLOBAL(MaKH)
);

-- 9. Bảng CHI TIẾT VÉ (Detail - Lưu 1,000,000 dòng)
CREATE TABLE CHI_TIET_VE (
    MaChiTiet   VARCHAR2(40) PRIMARY KEY,
    MaHD        VARCHAR2(30) NOT NULL,
    MaLich      VARCHAR2(20) NOT NULL,
    MaGhe       VARCHAR2(30) NOT NULL,
    GiaTien     NUMBER(12, 2) NOT NULL, -- Bằng GiaVe(Lich) + PhuThu(LoaiGhe)
    
    -- ĐÃ FIX: Trỏ về HOA_DON_GLOBAL
    CONSTRAINT fk_CT_HD FOREIGN KEY (MaHD) REFERENCES HOA_DON_GLOBAL(MaHD),
    CONSTRAINT fk_CT_Lich FOREIGN KEY (MaLich) REFERENCES LICH_CHIEU(MaLich),
    CONSTRAINT fk_CT_Ghe FOREIGN KEY (MaGhe) REFERENCES GHE(MaGhe),
    
    CONSTRAINT UNQ_GHE_LICH UNIQUE (MaLich, MaGhe)
);

-- =====================================================
-- BƯỚC 5: TẠO INDEX ĐỂ TỐI ƯU HÓA (YÊU CẦU 4 - BONUS)
-- =====================================================

-- Tối ưu tốc độ tìm kiếm vé theo Hóa đơn
CREATE INDEX idx_CT_MaHD ON CHI_TIET_VE(MaHD);

-- Tối ưu tốc độ kiểm tra ghế trống của Lịch chiếu
CREATE INDEX idx_CT_Lich_Ghe ON CHI_TIET_VE(MaLich, MaGhe);

-- Tối ưu thống kê doanh thu theo khách hàng (ĐÃ FIX TÊN BẢNG)
CREATE INDEX idx_HD_MaKH ON HOA_DON_GLOBAL(MaKH);

PROMPT ===> KHOI TAO CSDL TOAN CUC HOAN TAT. <===