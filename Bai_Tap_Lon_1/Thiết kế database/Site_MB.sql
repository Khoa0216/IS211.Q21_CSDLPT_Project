--------------------------------------------------------
-- ĐỒ ÁN: CƠ SỞ DỮ LIỆU PHÂN TÁN (IS211)
-- LƯỢC ĐỒ PHÂN MẢNH THỰC TẾ (CHẠY TRÊN CÁC NODE VẬT LÝ)
--------------------------------------------------------
-- ====================================================================
-- CHẠY TẠI NODE 1 (CHI NHÁNH MIỀN BẮC)
-- ====================================================================

BEGIN
   -- Xóa từ Bảng Con (Detail) ngược lên Bảng Cha (Master)
   EXECUTE IMMEDIATE 'DROP TABLE CHI_TIET_VE CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE HOA_DON_CO_BAN CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE HOA_DON_QUAN_TRI CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE LICH_CHIEU CASCADE CONSTRAINTS';
   
   EXECUTE IMMEDIATE 'DROP TABLE KH_INFO CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE KH_AUTH CASCADE CONSTRAINTS';
   
   EXECUTE IMMEDIATE 'DROP TABLE PHIM_CO_BAN CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE PHIM_CHI_TIET CASCADE CONSTRAINTS';
   
   EXECUTE IMMEDIATE 'DROP TABLE GHE CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE LOAI_GHE CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE PHONG_CHIEU CASCADE CONSTRAINTS';
   EXECUTE IMMEDIATE 'DROP TABLE CUM_RAP CASCADE CONSTRAINTS';
EXCEPTION
   WHEN OTHERS THEN
      -- Bỏ qua lỗi ORA-00942 (Bảng không tồn tại)
      IF SQLCODE != -942 THEN
         RAISE;
      END IF;
END;
/

--------------------------------------------------------
-- 1. CÁC BẢNG NHÂN BẢN TOÀN PHẦN
--------------------------------------------------------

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

--------------------------------------------------------
-- 2. BẢNG PHIM - PHÂN MẢNH DỌC
--------------------------------------------------------

CREATE TABLE PHIM_CO_BAN (
    MaPhim      VARCHAR2(20) PRIMARY KEY,
    TenPhim     NVARCHAR2(150) NOT NULL,
    TheLoai     NVARCHAR2(100),
    ThoiLuong   NUMBER(4)
);

CREATE TABLE PHIM_CHI_TIET (
    MaPhim      VARCHAR2(20) PRIMARY KEY,
    TomTat      CLOB,
    DaoDien     NVARCHAR2(100),
    URL_Trailer VARCHAR2(255),
    CONSTRAINT fk_PhimCT_CB_N1 FOREIGN KEY (MaPhim) REFERENCES PHIM_CO_BAN(MaPhim)
);

--------------------------------------------------------
-- 3. BẢNG KHÁCH HÀNG - PHÂN MẢNH HỖN HỢP
--------------------------------------------------------

CREATE TABLE KH_AUTH (
    MaKH        VARCHAR2(20) PRIMARY KEY,
    MatKhau     VARCHAR2(255) NOT NULL
);

CREATE TABLE KH_INFO (
    MaKH            VARCHAR2(20) PRIMARY KEY,
    HoTen           NVARCHAR2(100) NOT NULL,
    KhuVucSinhSong  VARCHAR2(10) CHECK (KhuVucSinhSong = 'MB'),
    Email           VARCHAR2(100),
    DiemTichLuy     NUMBER DEFAULT 0,
    CONSTRAINT fk_KHInfo_Auth_N1 FOREIGN KEY (MaKH) REFERENCES KH_AUTH(MaKH)
);

--------------------------------------------------------
-- 4. BẢNG LỊCH CHIẾU - PHÂN MẢNH NGANG
--------------------------------------------------------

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

--------------------------------------------------------
-- 5. BẢNG HÓA ĐƠN - PHÂN MẢNH HỖN HỢP
--------------------------------------------------------

CREATE TABLE HOA_DON_CO_BAN (
    MaHD        VARCHAR2(30) PRIMARY KEY,
    MaKH        VARCHAR2(20) NOT NULL,
    NgayMua     TIMESTAMP DEFAULT SYSTIMESTAMP,
    TongTienHD  NUMBER(12, 2) DEFAULT 0,
    PhuongThuc  VARCHAR2(20),
    NodeTao     VARCHAR2(20) CHECK (NodeTao = 'NODE_MB')
);

CREATE TABLE HOA_DON_QUAN_TRI (
    MaHD                VARCHAR2(30) PRIMARY KEY,
    PhiGiaoDich         NUMBER(12, 2),
    MaGiaoDichNganHang  VARCHAR2(100),
    MaSoThue            VARCHAR2(20),
    TenCongTyVAT        NVARCHAR2(255)
);

--------------------------------------------------------
-- 6. BẢNG CHI TIẾT VÉ - PHÂN MẢNH NGANG DẪN XUẤT
--------------------------------------------------------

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

--------------------------------------------------------
-- GHI CHÚ PHÂN MẢNH NODE_MB
--------------------------------------------------------
-- NODE_MB chứa:
-- 1. CUM_RAP, PHONG_CHIEU, LOAI_GHE, GHE: bảng nhân bản toàn phần.
-- 2. PHIM_CO_BAN: mảnh cơ bản, có ở mọi node.
-- 3. PHIM_CHI_TIET: mảnh chi tiết, chỉ có tại NODE_MB.
-- 4. KH_AUTH: mảnh bảo mật, chỉ có tại NODE_MB.
-- 5. KH_INFO: chỉ chứa khách hàng miền Bắc, KhuVucSinhSong = 'MB'.
-- 6. LICH_CHIEU: chỉ chứa lịch chiếu miền Bắc.
-- 7. HOA_DON_CO_BAN: chỉ chứa hóa đơn miền Bắc, NodeTao = 'NODE_MB'.
-- 8. HOA_DON_QUAN_TRI: mảnh kế toán tập trung, chỉ có tại NODE_MB.
-- 9. CHI_TIET_VE: chỉ chứa chi tiết vé phát sinh từ hóa đơn miền Bắc.
--------------------------------------------------------





--------------------------------------------------------
-- CÀI ĐẶT PROCEDURE TẠI NODE 1 (MIỀN BẮC)
-- Chạy bằng tài khoản: SITE_MB
--------------------------------------------------------

-- Xóa và tạo lại Sequence để đếm lại từ số 1
DROP SEQUENCE SITE_MB.SEQ_HOA_DON;
DROP SEQUENCE SITE_MB.SEQ_CHI_TIET;

CREATE SEQUENCE SITE_MB.SEQ_HOA_DON START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SITE_MB.SEQ_CHI_TIET START WITH 1 INCREMENT BY 1 NOCACHE;


CREATE OR REPLACE PROCEDURE SP_DAT_VE_XEM_PHIM (
    p_MaKH             IN VARCHAR2, p_MaLich           IN VARCHAR2, p_DanhSachGhe      IN VARCHAR2, 
    p_PhuongThuc       IN VARCHAR2, p_MaSoThue         IN VARCHAR2 DEFAULT NULL, p_TenCongTyVAT     IN NVARCHAR2 DEFAULT NULL
)
IS
    v_KH_Exist NUMBER := 0; v_TargetNode VARCHAR2(20) := NULL; v_PhiGiaoDich NUMBER(12,2) := 0;
    v_MaGD VARCHAR2(100) := NULL; v_MaHD VARCHAR2(30); v_MaChiTiet VARCHAR2(40);
    v_SoLuongGhe NUMBER; v_GheHienTai VARCHAR2(50); v_GiaTienGhe NUMBER(12,2); v_TongTienHD NUMBER(12,2) := 0;
BEGIN
    -- 1. TÌM KHÁCH HÀNG
    SELECT COUNT(*) INTO v_KH_Exist FROM KH_INFO WHERE MaKH = p_MaKH;
    IF v_KH_Exist = 0 THEN EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM SITE_MT.KH_INFO@LINK_MT_OPS WHERE MaKH = :1' INTO v_KH_Exist USING p_MaKH; END IF;
    IF v_KH_Exist = 0 THEN EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM SITE_MN.KH_INFO@LINK_MN_OPS WHERE MaKH = :1' INTO v_KH_Exist USING p_MaKH; END IF;
    IF v_KH_Exist = 0 THEN RAISE_APPLICATION_ERROR(-20002, 'TỪ CHỐI: Khách không tồn tại!'); END IF;

    -- 2. TÌM SUẤT CHIẾU
    BEGIN SELECT 'NODE_MB' INTO v_TargetNode FROM LICH_CHIEU WHERE MaLich = p_MaLich; EXCEPTION WHEN NO_DATA_FOUND THEN NULL; END;
    IF v_TargetNode IS NULL THEN BEGIN EXECUTE IMMEDIATE 'SELECT ''NODE_MT'' FROM SITE_MT.LICH_CHIEU@LINK_MT_OPS WHERE MaLich = :1' INTO v_TargetNode USING p_MaLich; EXCEPTION WHEN NO_DATA_FOUND THEN NULL; END; END IF;
    IF v_TargetNode IS NULL THEN BEGIN EXECUTE IMMEDIATE 'SELECT ''NODE_MN'' FROM SITE_MN.LICH_CHIEU@LINK_MN_OPS WHERE MaLich = :1' INTO v_TargetNode USING p_MaLich; EXCEPTION WHEN NO_DATA_FOUND THEN NULL; END; END IF;
    IF v_TargetNode IS NULL THEN RAISE_APPLICATION_ERROR(-20003, 'TỪ CHỐI: Lịch chiếu không tồn tại!'); END IF;

    -- 3. KHỞI TẠO HÓA ĐƠN
    v_MaHD := 'HDMB' || TO_CHAR(SITE_MB.SEQ_HOA_DON.NEXTVAL, 'FM00000000');
    IF UPPER(p_PhuongThuc) = 'MOMO' THEN v_PhiGiaoDich := 2000; ELSIF UPPER(p_PhuongThuc) = 'VNPAY' THEN v_PhiGiaoDich := 3000; ELSIF UPPER(p_PhuongThuc) = 'BANKING' THEN v_PhiGiaoDich := 5000; ELSE v_PhiGiaoDich := 0; END IF;
    IF v_PhiGiaoDich > 0 THEN v_MaGD := 'TXN_' || TO_CHAR(SYSDATE, 'YYMMDDHH24MISS') || TRUNC(DBMS_RANDOM.VALUE(100,999)); END IF;

    SAVEPOINT sp_truoc_khi_dat;

    -- =======================================================================
    -- 4. TÍNH TIỀN (FIX LỖI PUSHDOWN MẠNG TẠI ĐÂY)
    -- =======================================================================
    v_SoLuongGhe := REGEXP_COUNT(p_DanhSachGhe, ',') + 1;
    FOR i IN 1..v_SoLuongGhe LOOP
        v_GheHienTai := TRIM(REGEXP_SUBSTR(p_DanhSachGhe, '[^,]+', 1, i));
        
        IF v_TargetNode = 'NODE_MB' THEN 
            SELECT (LC.GiaVe + NVL(LG.PhuThu, 0)) INTO v_GiaTienGhe FROM LICH_CHIEU LC JOIN GHE G ON LC.MaPhong = G.MaPhong JOIN LOAI_GHE LG ON G.MaLoai = LG.MaLoai WHERE LC.MaLich = p_MaLich AND G.MaGhe = v_GheHienTai;
        ELSIF v_TargetNode = 'NODE_MT' THEN 
            EXECUTE IMMEDIATE 'SELECT /*+ DRIVING_SITE(G) */ (LC.GiaVe + NVL(LG.PhuThu, 0)) FROM SITE_MT.LICH_CHIEU@LINK_MT_OPS LC JOIN SITE_MB.GHE G ON LC.MaPhong = G.MaPhong JOIN SITE_MB.LOAI_GHE LG ON G.MaLoai = LG.MaLoai WHERE LC.MaLich = :1 AND G.MaGhe = :2' INTO v_GiaTienGhe USING p_MaLich, v_GheHienTai;
        ELSIF v_TargetNode = 'NODE_MN' THEN 
            EXECUTE IMMEDIATE 'SELECT /*+ DRIVING_SITE(G) */ (LC.GiaVe + NVL(LG.PhuThu, 0)) FROM SITE_MN.LICH_CHIEU@LINK_MN_OPS LC JOIN SITE_MB.GHE G ON LC.MaPhong = G.MaPhong JOIN SITE_MB.LOAI_GHE LG ON G.MaLoai = LG.MaLoai WHERE LC.MaLich = :1 AND G.MaGhe = :2' INTO v_GiaTienGhe USING p_MaLich, v_GheHienTai; 
        END IF;
        
        v_TongTienHD := v_TongTienHD + v_GiaTienGhe;
    END LOOP;

    -- =======================================================================
    -- 5. INSERT GIAO DỊCH
    -- =======================================================================
    IF v_TargetNode = 'NODE_MB' THEN 
        INSERT INTO HOA_DON_CO_BAN (MaHD, MaKH, TongTienHD, PhuongThuc, NodeTao) VALUES (v_MaHD, p_MaKH, v_TongTienHD, p_PhuongThuc, 'NODE_MB');
    ELSIF v_TargetNode = 'NODE_MT' THEN 
        EXECUTE IMMEDIATE 'INSERT INTO SITE_MT.HOA_DON_CO_BAN@LINK_MT_OPS (MaHD, MaKH, TongTienHD, PhuongThuc, NodeTao) VALUES (:1, :2, :3, :4, ''NODE_MT'')' USING v_MaHD, p_MaKH, v_TongTienHD, p_PhuongThuc;
    ELSIF v_TargetNode = 'NODE_MN' THEN 
        EXECUTE IMMEDIATE 'INSERT INTO SITE_MN.HOA_DON_CO_BAN@LINK_MN_OPS (MaHD, MaKH, TongTienHD, PhuongThuc, NodeTao) VALUES (:1, :2, :3, :4, ''NODE_MN'')' USING v_MaHD, p_MaKH, v_TongTienHD, p_PhuongThuc; 
    END IF;
    
    INSERT INTO HOA_DON_QUAN_TRI (MaHD, PhiGiaoDich, MaGiaoDichNganHang, MaSoThue, TenCongTyVAT) VALUES (v_MaHD, v_PhiGiaoDich, v_MaGD, p_MaSoThue, p_TenCongTyVAT);

    FOR i IN 1..v_SoLuongGhe LOOP
        v_GheHienTai := TRIM(REGEXP_SUBSTR(p_DanhSachGhe, '[^,]+', 1, i));
        v_MaChiTiet := 'CTMB' || TO_CHAR(SITE_MB.SEQ_CHI_TIET.NEXTVAL, 'FM000000000');
        
        IF v_TargetNode = 'NODE_MB' THEN 
            SELECT (LC.GiaVe + NVL(LG.PhuThu, 0)) INTO v_GiaTienGhe FROM LICH_CHIEU LC JOIN GHE G ON LC.MaPhong = G.MaPhong JOIN LOAI_GHE LG ON G.MaLoai = LG.MaLoai WHERE LC.MaLich = p_MaLich AND G.MaGhe = v_GheHienTai;
            INSERT INTO CHI_TIET_VE (MaChiTiet, MaHD, MaLich, MaGhe, GiaTien) VALUES (v_MaChiTiet, v_MaHD, p_MaLich, v_GheHienTai, v_GiaTienGhe);
        ELSIF v_TargetNode = 'NODE_MT' THEN 
            EXECUTE IMMEDIATE 'SELECT /*+ DRIVING_SITE(G) */ (LC.GiaVe + NVL(LG.PhuThu, 0)) FROM SITE_MT.LICH_CHIEU@LINK_MT_OPS LC JOIN SITE_MB.GHE G ON LC.MaPhong = G.MaPhong JOIN SITE_MB.LOAI_GHE LG ON G.MaLoai = LG.MaLoai WHERE LC.MaLich = :1 AND G.MaGhe = :2' INTO v_GiaTienGhe USING p_MaLich, v_GheHienTai;
            EXECUTE IMMEDIATE 'INSERT INTO SITE_MT.CHI_TIET_VE@LINK_MT_OPS (MaChiTiet, MaHD, MaLich, MaGhe, GiaTien) VALUES (:1, :2, :3, :4, :5)' USING v_MaChiTiet, v_MaHD, p_MaLich, v_GheHienTai, v_GiaTienGhe;
        ELSIF v_TargetNode = 'NODE_MN' THEN 
            EXECUTE IMMEDIATE 'SELECT /*+ DRIVING_SITE(G) */ (LC.GiaVe + NVL(LG.PhuThu, 0)) FROM SITE_MN.LICH_CHIEU@LINK_MN_OPS LC JOIN SITE_MB.GHE G ON LC.MaPhong = G.MaPhong JOIN SITE_MB.LOAI_GHE LG ON G.MaLoai = LG.MaLoai WHERE LC.MaLich = :1 AND G.MaGhe = :2' INTO v_GiaTienGhe USING p_MaLich, v_GheHienTai;
            EXECUTE IMMEDIATE 'INSERT INTO SITE_MN.CHI_TIET_VE@LINK_MN_OPS (MaChiTiet, MaHD, MaLich, MaGhe, GiaTien) VALUES (:1, :2, :3, :4, :5)' USING v_MaChiTiet, v_MaHD, p_MaLich, v_GheHienTai, v_GiaTienGhe;
        END IF;
    END LOOP;

    COMMIT; DBMS_OUTPUT.PUT_LINE('✅ Đã tạo Hóa Đơn ['|| v_MaHD ||'] với ' || v_SoLuongGhe || ' vé (NODE MB).');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN ROLLBACK TO sp_truoc_khi_dat; DBMS_OUTPUT.PUT_LINE('❌ LỖI: Ghế đã bị mua!');
    WHEN OTHERS THEN ROLLBACK; DBMS_OUTPUT.PUT_LINE('⚠️ LỖI: ' || SQLERRM);
END;
/

-- 3. HÀM TÍNH DOANH THU LOCAL
CREATE OR REPLACE FUNCTION F_DOANH_THU_CHI_NHANH (p_MaPhim IN VARCHAR2) 
RETURN NUMBER 
IS
    v_doanh_thu NUMBER := 0;
BEGIN
    SELECT NVL(SUM(HD.TongTienHD), 0) INTO v_doanh_thu FROM HOA_DON_CO_BAN HD JOIN CHI_TIET_VE CT ON HD.MaHD = CT.MaHD JOIN LICH_CHIEU LC ON CT.MaLich = LC.MaLich WHERE LC.MaPhim = p_MaPhim;
    RETURN v_doanh_thu;
EXCEPTION WHEN OTHERS THEN RETURN 0; END;
/

-- 4. HÀM TÍNH DOANH THU CEO TOÀN QUỐC
CREATE OR REPLACE FUNCTION F_DOANH_THU_CEO (
    p_MaPhim IN VARCHAR2,
    p_KhuVuc IN VARCHAR2 DEFAULT 'ALL' 
) 
RETURN NUMBER 
IS
    v_doanh_thu_mb NUMBER := 0; v_doanh_thu_mt NUMBER := 0; v_doanh_thu_mn NUMBER := 0;
BEGIN
    IF p_KhuVuc = 'MB' OR p_KhuVuc = 'ALL' THEN
        BEGIN
            SELECT NVL(SUM(HD.TongTienHD), 0) INTO v_doanh_thu_mb FROM HOA_DON_CO_BAN HD JOIN CHI_TIET_VE CT ON HD.MaHD = CT.MaHD JOIN LICH_CHIEU LC ON CT.MaLich = LC.MaLich WHERE LC.MaPhim = p_MaPhim;
        EXCEPTION WHEN OTHERS THEN v_doanh_thu_mb := 0; END;
    END IF;

    IF p_KhuVuc = 'MT' OR p_KhuVuc = 'ALL' THEN
        BEGIN
            SELECT NVL(SUM(HD.TongTienHD), 0) INTO v_doanh_thu_mt FROM SITE_MT.HOA_DON_CO_BAN@LINK_MT_EXEC HD JOIN SITE_MT.CHI_TIET_VE@LINK_MT_EXEC CT ON HD.MaHD = CT.MaHD JOIN SITE_MT.LICH_CHIEU@LINK_MT_EXEC LC ON CT.MaLich = LC.MaLich WHERE LC.MaPhim = p_MaPhim;
        EXCEPTION WHEN OTHERS THEN v_doanh_thu_mt := 0; END;
    END IF;

    IF p_KhuVuc = 'MN' OR p_KhuVuc = 'ALL' THEN
        BEGIN
            SELECT NVL(SUM(HD.TongTienHD), 0) INTO v_doanh_thu_mn FROM SITE_MN.HOA_DON_CO_BAN@LINK_MN_EXEC HD JOIN SITE_MN.CHI_TIET_VE@LINK_MN_EXEC CT ON HD.MaHD = CT.MaHD JOIN SITE_MN.LICH_CHIEU@LINK_MN_EXEC LC ON CT.MaLich = LC.MaLich WHERE LC.MaPhim = p_MaPhim;
        EXCEPTION WHEN OTHERS THEN v_doanh_thu_mn := 0; END;
    END IF;

    RETURN (v_doanh_thu_mb + v_doanh_thu_mt + v_doanh_thu_mn);
END;
/



--------------------------------------------------------
-- PROCEDURE TẠO LỊCH CHIẾU TEST TẠI NODE MIỀN BẮC (SITE_MB)
-- Mục đích: Tạo dữ liệu sạch để test Transaction Isolation Levels
--------------------------------------------------------
CREATE OR REPLACE PROCEDURE SP_GENERATE_LICH_TEST_MB (
    p_MaPhim_In IN VARCHAR2 DEFAULT NULL,
    p_MaPhong_In IN VARCHAR2 DEFAULT NULL
) IS
    v_MaPhim      VARCHAR2(20);
    v_MaPhong     VARCHAR2(20);
    v_ThoiLuong   NUMBER;
    v_MaxID       NUMBER;
    v_NewMaLich   VARCHAR2(20);
    v_NgayChieu   DATE;
    v_GioChieu    TIMESTAMP;
    v_Conflict    NUMBER := 1;
BEGIN
    -- 1. Lấy thông tin Phim (MaPhim và ThoiLuong) từ schema SITE_MB
    IF p_MaPhim_In IS NULL THEN
        SELECT MaPhim, ThoiLuong INTO v_MaPhim, v_ThoiLuong 
        FROM (SELECT MaPhim, ThoiLuong FROM SITE_MB.PHIM_CO_BAN ORDER BY DBMS_RANDOM.VALUE) 
        WHERE ROWNUM = 1;
    ELSE
        v_MaPhim := p_MaPhim_In;
        SELECT ThoiLuong INTO v_ThoiLuong FROM SITE_MB.PHIM_CO_BAN WHERE MaPhim = v_MaPhim;
    END IF;

    -- 2. Lấy thông tin Phòng chiếu tại rạp Miền Bắc
    -- Lưu ý: Lọc thêm điều kiện phòng phải thuộc rạp MB để logic chuẩn xác
    IF p_MaPhong_In IS NULL THEN
        SELECT MaPhong INTO v_MaPhong 
        FROM (
            SELECT P.MaPhong 
            FROM SITE_MB.PHONG_CHIEU P
            JOIN SITE_MB.CUM_RAP R ON P.MaRap = R.MaRap
            WHERE R.KhuVuc = 'MB'
            ORDER BY DBMS_RANDOM.VALUE
        ) 
        WHERE ROWNUM = 1;
    ELSE
        v_MaPhong := p_MaPhong_In;
    END IF;

    -- 3. Tạo ID mới (Lấy Max ID + 1 từ bảng LICH_CHIEU của MB)
    SELECT MAX(TO_NUMBER(REGEXP_REPLACE(MaLich, '[^0-9]', ''))) INTO v_MaxID FROM SITE_MB.LICH_CHIEU;
    v_NewMaLich := 'LCMB' || TO_CHAR(NVL(v_MaxID, 0) + 1);

    -- 4. Thiết lập thời gian bắt đầu (Ngày hiện tại, Giờ hiện tại:00:00)
    v_NgayChieu := TRUNC(SYSDATE);
    v_GioChieu  := TRUNC(SYSTIMESTAMP, 'HH');

    -- 5. Vòng lặp kiểm tra xung đột thời gian tại SITE_MB
    WHILE v_Conflict > 0 LOOP
        SELECT COUNT(*) INTO v_Conflict
        FROM SITE_MB.LICH_CHIEU LC
        JOIN SITE_MB.PHIM_CO_BAN P ON LC.MaPhim = P.MaPhim
        WHERE LC.MaPhong = v_MaPhong 
          AND LC.MaPhim  = v_MaPhim
          AND v_GioChieu >= LC.GioChieu 
          AND v_GioChieu <= (LC.GioChieu + NUMTODSINTERVAL(P.ThoiLuong, 'MINUTE'));

        IF v_Conflict > 0 THEN
            -- Nếu trùng thì tăng thêm 1 giờ và kiểm tra lại
            v_GioChieu := v_GioChieu + INTERVAL '1' HOUR;
        END IF;
    END LOOP;

    -- 6. Thực hiện Insert lịch chiếu mới đích danh vào SITE_MB
    INSERT INTO SITE_MB.LICH_CHIEU (MaLich, MaPhim, MaPhong, NgayChieu, GioChieu, GiaVe)
    VALUES (v_NewMaLich, v_MaPhim, v_MaPhong, v_NgayChieu, v_GioChieu, 85000);

    COMMIT;

    -- 7. In kết quả ra màn hình
    DBMS_OUTPUT.PUT_LINE('--- KẾT QUẢ TẠO LỊCH CHIẾU TEST TẠI MIỀN BẮC ---');
    DBMS_OUTPUT.PUT_LINE('Mã lịch mới: ' || v_NewMaLich);
    DBMS_OUTPUT.PUT_LINE('Phim       : ' || v_MaPhim);
    DBMS_OUTPUT.PUT_LINE('Phòng      : ' || v_MaPhong);
    DBMS_OUTPUT.PUT_LINE('Bắt đầu lúc: ' || TO_CHAR(v_GioChieu, 'DD/MM/YYYY HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('-----------------------------------------------');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Lỗi: ' || SQLERRM);
END;
/