--------------------------------------------------------
-- ĐỒ ÁN: CƠ SỞ DỮ LIỆU PHÂN TÁN (IS211)
-- LƯỢC ĐỒ PHÂN MẢNH THỰC TẾ (CHẠY TRÊN CÁC NODE VẬT LÝ)
--------------------------------------------------------

-- ====================================================================
-- ====================================================================
-- PHẦN A: CHẠY TẠI NODE 1 (MÁY CHỦ TRỤ SỞ - MIỀN BẮC)
-- Chứa: Dữ liệu MB + Toàn bộ Mảnh Dọc Tập Trung (Bảo mật, Kế toán)
-- ====================================================================
-- ====================================================================

-- 1. CÁC BẢNG NHÂN BẢN TOÀN PHẦN (REPLICATED)
CREATE TABLE CUM_RAP (
    MaRap       VARCHAR2(20) PRIMARY KEY,
    TenRap      NVARCHAR2(100) NOT NULL,
    DiaChi      NVARCHAR2(255),
    KhuVuc      VARCHAR2(10) CHECK (KhuVuc IN ('MB', 'MT', 'MN'))
);

CREATE TABLE PHONG_CHIEU (
    MaPhong     VARCHAR2(20) PRIMARY KEY,
    MaRap       VARCHAR2(20) NOT NULL,
    TenPhong    NVARCHAR2(50) NOT NULL,
    CONSTRAINT fk_P_R_N1 FOREIGN KEY (MaRap) REFERENCES CUM_RAP(MaRap)
);

CREATE TABLE LOAI_GHE (
    MaLoai      VARCHAR2(10) PRIMARY KEY,
    TenLoai     NVARCHAR2(50) NOT NULL,
    PhuThu      NUMBER(12, 2) DEFAULT 0
);

CREATE TABLE GHE (
    MaGhe       VARCHAR2(30) PRIMARY KEY,
    MaPhong     VARCHAR2(20) NOT NULL,
    MaLoai      VARCHAR2(10) NOT NULL,
    TenGhe      VARCHAR2(10) NOT NULL,
    CONSTRAINT fk_G_P_N1 FOREIGN KEY (MaPhong) REFERENCES PHONG_CHIEU(MaPhong),
    CONSTRAINT fk_G_L_N1 FOREIGN KEY (MaLoai) REFERENCES LOAI_GHE(MaLoai)
);

-- 2. BẢNG PHIM (PHÂN MẢNH DỌC)
-- Mảnh 1: Cơ bản (Có ở mọi máy)
CREATE TABLE PHIM_CO_BAN (
    MaPhim      VARCHAR2(20) PRIMARY KEY,
    TenPhim     NVARCHAR2(150) NOT NULL,
    TheLoai     NVARCHAR2(100),
    ThoiLuong   NUMBER(4)
);

-- Mảnh 2: Chi tiết (CHỈ CÓ TẠI TRỤ SỞ)
CREATE TABLE PHIM_CHI_TIET (
    MaPhim      VARCHAR2(20) PRIMARY KEY,
    TomTat      CLOB,
    DaoDien     NVARCHAR2(100),
    URL_Trailer VARCHAR2(255),
    CONSTRAINT fk_PhimCT_CB_N1 FOREIGN KEY (MaPhim) REFERENCES PHIM_CO_BAN(MaPhim)
);

-- 3. BẢNG KHÁCH HÀNG (PHÂN MẢNH HỖN HỢP)
-- Mảnh dọc 1: Bảo mật (CHỈ CÓ TẠI TRỤ SỞ)
CREATE TABLE KH_AUTH (
    MaKH        VARCHAR2(20) PRIMARY KEY,
    MatKhau     VARCHAR2(255) NOT NULL
);

-- Mảnh dọc 2 + Cắt ngang: Thông tin khách Miền Bắc
CREATE TABLE KH_INFO (
    MaKH            VARCHAR2(20) PRIMARY KEY,
    HoTen           NVARCHAR2(100) NOT NULL,
    KhuVucSinhSong  VARCHAR2(10) CHECK (KhuVucSinhSong = 'MB'), -- ÉP BUỘC CHỈ NHẬN KHÁCH MB
    Email           VARCHAR2(100),
    DiemTichLuy     NUMBER DEFAULT 0,
    CONSTRAINT fk_KHInfo_Auth_N1 FOREIGN KEY (MaKH) REFERENCES KH_AUTH(MaKH)
);

-- 4. BẢNG LỊCH CHIẾU (PHÂN MẢNH NGANG)
CREATE TABLE LICH_CHIEU (
    MaLich      VARCHAR2(20) PRIMARY KEY,
    MaPhim      VARCHAR2(20) NOT NULL,
    MaPhong     VARCHAR2(20) NOT NULL,
    NgayChieu   DATE NOT NULL,
    GioChieu    TIMESTAMP NOT NULL,
    GiaVe       NUMBER(12, 2) NOT NULL,
    CONSTRAINT fk_Lich_Phim_N1 FOREIGN KEY (MaPhim) REFERENCES PHIM_CO_BAN(MaPhim),
    CONSTRAINT fk_Lich_Phong_N1 FOREIGN KEY (MaPhong) REFERENCES PHONG_CHIEU(MaPhong)
);

-- 5. BẢNG HÓA ĐƠN (PHÂN MẢNH HỖN HỢP)
-- Mảnh dọc 1 + Cắt ngang: Hóa đơn cơ bản Miền Bắc
CREATE TABLE HOA_DON_CO_BAN (
    MaHD        VARCHAR2(30) PRIMARY KEY,
    MaKH        VARCHAR2(20) NOT NULL,
    NgayMua     TIMESTAMP DEFAULT SYSTIMESTAMP,
    TongTienHD  NUMBER(12, 2) DEFAULT 0,
    PhuongThuc  VARCHAR2(20),
    NodeTao     VARCHAR2(20) CHECK (NodeTao = 'NODE_MB'), -- ÉP BUỘC CHỈ NHẬN HĐ MB
    CONSTRAINT fk_HD_KH_N1 FOREIGN KEY (MaKH) REFERENCES KH_INFO(MaKH)
);

-- Mảnh dọc 2: Thông tin Quản trị Kế toán (CHỈ CÓ TẠI TRỤ SỞ)
CREATE TABLE HOA_DON_QUAN_TRI (
    MaHD                VARCHAR2(30) PRIMARY KEY,
    PhiGiaoDich         NUMBER(12, 2),
    MaGiaoDichNganHang  VARCHAR2(100),
    MaSoThue            VARCHAR2(20),
    TenCongTyVAT        NVARCHAR2(255),
    CONSTRAINT fk_HDQT_CB_N1 FOREIGN KEY (MaHD) REFERENCES HOA_DON_CO_BAN(MaHD)
);

-- 6. BẢNG CHI TIẾT VÉ (PHÂN MẢNH NGANG DẪN XUẤT)
CREATE TABLE CHI_TIET_VE (
    MaChiTiet   VARCHAR2(40) PRIMARY KEY,
    MaHD        VARCHAR2(30) NOT NULL,
    MaLich      VARCHAR2(20) NOT NULL,
    MaGhe       VARCHAR2(30) NOT NULL,
    GiaTien     NUMBER(12, 2) NOT NULL,
    
    CONSTRAINT fk_CT_HD_N1 FOREIGN KEY (MaHD) REFERENCES HOA_DON_CO_BAN(MaHD),
    CONSTRAINT fk_CT_Lich_N1 FOREIGN KEY (MaLich) REFERENCES LICH_CHIEU(MaLich),
    CONSTRAINT fk_CT_Ghe_N1 FOREIGN KEY (MaGhe) REFERENCES GHE(MaGhe),
    CONSTRAINT UNQ_GHE_LICH UNIQUE (MaLich, MaGhe)
);


-- ====================================================================
-- ====================================================================
-- PHẦN B: CHẠY TẠI NODE 2 (CHI NHÁNH MIỀN TRUNG)
-- Dữ liệu MT. Bị lược bỏ toàn bộ các bảng nhạy cảm (Kế toán, Mật khẩu)
-- ====================================================================
-- ====================================================================

-- 1. CÁC BẢNG NHÂN BẢN TOÀN PHẦN (Giống y chang Node 1)
CREATE TABLE CUM_RAP ( MaRap VARCHAR2(20) PRIMARY KEY, TenRap NVARCHAR2(100) NOT NULL, DiaChi NVARCHAR2(255), KhuVuc VARCHAR2(10) CHECK (KhuVuc IN ('MB', 'MT', 'MN')) );
CREATE TABLE PHONG_CHIEU ( MaPhong VARCHAR2(20) PRIMARY KEY, MaRap VARCHAR2(20) NOT NULL, TenPhong NVARCHAR2(50) NOT NULL, CONSTRAINT fk_P_R_N2 FOREIGN KEY (MaRap) REFERENCES CUM_RAP(MaRap) );
CREATE TABLE LOAI_GHE ( MaLoai VARCHAR2(10) PRIMARY KEY, TenLoai NVARCHAR2(50) NOT NULL, PhuThu NUMBER(12, 2) DEFAULT 0 );
CREATE TABLE GHE ( MaGhe VARCHAR2(30) PRIMARY KEY, MaPhong VARCHAR2(20) NOT NULL, MaLoai VARCHAR2(10) NOT NULL, TenGhe VARCHAR2(10) NOT NULL, CONSTRAINT fk_G_P_N2 FOREIGN KEY (MaPhong) REFERENCES PHONG_CHIEU(MaPhong), CONSTRAINT fk_G_L_N2 FOREIGN KEY (MaLoai) REFERENCES LOAI_GHE(MaLoai) );

-- 2. BẢNG PHIM (Chỉ có Mảnh Cơ Bản)
CREATE TABLE PHIM_CO_BAN (
    MaPhim      VARCHAR2(20) PRIMARY KEY,
    TenPhim     NVARCHAR2(150) NOT NULL,
    TheLoai     NVARCHAR2(50),
    ThoiLuong   NUMBER(4)
);
-- KHÔNG CÓ BẢNG PHIM_CHI_TIET Ở ĐÂY

-- 3. BẢNG KHÁCH HÀNG (Chỉ có Mảnh Info MT)
CREATE TABLE KH_INFO (
    MaKH            VARCHAR2(20) PRIMARY KEY,
    HoTen           NVARCHAR2(100) NOT NULL,
    KhuVucSinhSong  VARCHAR2(10) CHECK (KhuVucSinhSong = 'MT'), -- CHỈ NHẬN KHÁCH MT
    Email           VARCHAR2(100),
    DiemTichLuy     NUMBER DEFAULT 0
    -- KHÔNG CÓ KHÓA NGOẠI TRỎ VỀ KH_AUTH VÌ BẢNG AUTH KHÔNG TỒN TẠI Ở NODE NÀY
);
-- KHÔNG CÓ BẢNG KH_AUTH Ở ĐÂY

-- 4. BẢNG LỊCH CHIẾU
CREATE TABLE LICH_CHIEU (
    MaLich      VARCHAR2(20) PRIMARY KEY,
    MaPhim      VARCHAR2(20) NOT NULL,
    MaPhong     VARCHAR2(20) NOT NULL,
    NgayChieu   DATE NOT NULL,
    GioChieu    TIMESTAMP NOT NULL,
    GiaVe       NUMBER(12, 2) NOT NULL,
    CONSTRAINT fk_Lich_Phim_N2 FOREIGN KEY (MaPhim) REFERENCES PHIM_CO_BAN(MaPhim),
    CONSTRAINT fk_Lich_Phong_N2 FOREIGN KEY (MaPhong) REFERENCES PHONG_CHIEU(MaPhong)
);

-- 5. BẢNG HÓA ĐƠN (Chỉ có Mảnh Cơ bản MT)
CREATE TABLE HOA_DON_CO_BAN (
    MaHD        VARCHAR2(30) PRIMARY KEY,
    MaKH        VARCHAR2(20) NOT NULL,
    NgayMua     TIMESTAMP DEFAULT SYSTIMESTAMP,
    TongTienHD  NUMBER(12, 2) DEFAULT 0,
    PhuongThuc  VARCHAR2(20),
    NodeTao     VARCHAR2(20) CHECK (NodeTao = 'NODE_MT'), -- CHỈ NHẬN HĐ MT
    CONSTRAINT fk_HD_KH_N2 FOREIGN KEY (MaKH) REFERENCES KH_INFO(MaKH)
);
-- KHÔNG CÓ BẢNG HOA_DON_QUAN_TRI Ở ĐÂY

-- 6. BẢNG CHI TIẾT VÉ
CREATE TABLE CHI_TIET_VE (
    MaChiTiet   VARCHAR2(40) PRIMARY KEY,
    MaHD        VARCHAR2(30) NOT NULL,
    MaLich      VARCHAR2(20) NOT NULL,
    MaGhe       VARCHAR2(30) NOT NULL,
    GiaTien     NUMBER(12, 2) NOT NULL,
    
    CONSTRAINT fk_CT_HD_N2 FOREIGN KEY (MaHD) REFERENCES HOA_DON_CO_BAN(MaHD),
    CONSTRAINT fk_CT_Lich_N2 FOREIGN KEY (MaLich) REFERENCES LICH_CHIEU(MaLich),
    CONSTRAINT fk_CT_Ghe_N2 FOREIGN KEY (MaGhe) REFERENCES GHE(MaGhe),
    CONSTRAINT UNQ_GHE_LICH UNIQUE (MaLich, MaGhe)
);


-- ====================================================================
-- ====================================================================
-- PHẦN C: CHẠY TẠI NODE 3 (CHI NHÁNH MIỀN NAM)
-- (Hoàn toàn giống Node 2, chỉ thay chữ 'MT' thành 'MN')
-- ====================================================================
-- ====================================================================