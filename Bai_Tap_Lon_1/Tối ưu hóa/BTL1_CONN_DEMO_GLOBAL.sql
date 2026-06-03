-- =======================================================
-- DỌN DẸP VIEW TRƯỚC KHI QUAY DEMO
-- Chạy bằng tài khoản: DEMO_GLOBAL
-- =======================================================
DROP VIEW KH_INFO;
DROP VIEW HOA_DON_CO_BAN;
DROP VIEW CHI_TIET_VE;
DROP VIEW LICH_CHIEU;
DROP VIEW PHIM_CO_BAN;


-- View gom Khách hàng toàn quốc
CREATE OR REPLACE VIEW KH_INFO AS
    SELECT * FROM SITE_MN.KH_INFO
    UNION ALL
    SELECT * FROM SITE_MB.KH_INFO@LINK_MB_OPS
    UNION ALL
    SELECT * FROM SITE_MT.KH_INFO@LINK_MT_OPS;

-- View gom Hóa đơn toàn quốc
CREATE OR REPLACE VIEW HOA_DON_CO_BAN AS
    SELECT * FROM SITE_MN.HOA_DON_CO_BAN
    UNION ALL
    SELECT * FROM SITE_MB.HOA_DON_CO_BAN@LINK_MB_OPS
    UNION ALL
    SELECT * FROM SITE_MT.HOA_DON_CO_BAN@LINK_MT_OPS;

-- View gom Chi tiết vé toàn quốc
CREATE OR REPLACE VIEW CHI_TIET_VE AS
    SELECT * FROM SITE_MN.CHI_TIET_VE
    UNION ALL
    SELECT * FROM SITE_MB.CHI_TIET_VE@LINK_MB_OPS
    UNION ALL
    SELECT * FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS;

-- View gom Lịch chiếu toàn quốc
CREATE OR REPLACE VIEW LICH_CHIEU AS
    SELECT * FROM SITE_MN.LICH_CHIEU
    UNION ALL
    SELECT * FROM SITE_MB.LICH_CHIEU@LINK_MB_OPS
    UNION ALL
    SELECT * FROM SITE_MT.LICH_CHIEU@LINK_MT_OPS;

-- View cho bảng nhân bản Phim (Lấy tại Local cho nhanh)
CREATE OR REPLACE VIEW PHIM_CO_BAN AS
    SELECT * FROM SITE_MN.PHIM_CO_BAN;
    
    

-- --------------------------------------------------------------------
-- Tối ưu hóa truy vấn Requirement 4
-- NGỮ CẢNH: Tìm thông tin Khách hàng Miền Nam đã thanh toán
-- bằng ví 'MOMO' để mua vé xem phim thể loại 'Hành Động'
-- tại rạp Miền Trung trong ngày 01/05/2026.
-- --------------------------------------------------------------------

-- --------------------------------------------------------------------
-- CÂU TRUY VẤN MỨC 1 (TRONG SUỐT PHÂN ĐOẠN)
-- Đầy đủ điều kiện phân mảnh để Optimizer dễ dàng cắt tỉa cây đại số
-- --------------------------------------------------------------------
SELECT K.MaKH, K.HoTen, P.TenPhim, LC.GioChieu, HD.TongTienHD
FROM KH_INFO K
JOIN HOA_DON_CO_BAN HD ON K.MaKH = HD.MaKH
JOIN CHI_TIET_VE CT ON HD.MaHD = CT.MaHD
JOIN LICH_CHIEU LC ON CT.MaLich = LC.MaLich
JOIN PHIM_CO_BAN P ON LC.MaPhim = P.MaPhim
WHERE K.KhuVucSinhSong = 'MN' 
  AND HD.PhuongThuc = 'MoMo' 
  AND P.TheLoai LIKE N'%Phim Hành Động%' 
  AND LC.NgayChieu = TO_DATE('01/05/2026', 'DD/MM/YYYY')
  AND HD.NodeTao = 'NODE_MT'
  AND LC.Malich LIKE 'LCMT%';
  
  
  
-- --------------------------------------------------------------------
-- CÂU TRUY VẤN MỨC 3 (TRONG SUỐT ÁNH XẠ ĐỊA PHƯƠNG)
-- --------------------------------------------------------------------
SELECT /*+ DRIVING_SITE(HD) */ 
    K.MaKH, K.HoTen, P.TenPhim, LC.GioChieu, HD.TongTienHD
FROM 
    -- Nhánh K_MN: Chỉ chiếu 2 cột và lọc khách Miền Nam
    (SELECT MaKH, HoTen 
     FROM SITE_MN.KH_INFO 
     WHERE KhuVucSinhSong = 'MN') K
JOIN 
    -- Nhánh HD_MT: Chỉ chiếu 3 cột và lọc MoMo tại Miền Trung
    (SELECT MaHD, MaKH, TongTienHD 
     FROM SITE_MT.HOA_DON_CO_BAN@LINK_MT_OPS 
     WHERE PhuongThuc = 'MoMo') HD 
    ON K.MaKH = HD.MaKH
JOIN 
    -- Nhánh CT_MT: Chỉ chiếu 2 cột mã để Join
    (SELECT MaHD, MaLich 
     FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS) CT 
    ON HD.MaHD = CT.MaHD
JOIN 
    -- Nhánh LC_MT: Chiếu 3 cột và lọc ngày chiếu tại Miền Trung
    (SELECT MaLich, MaPhim, GioChieu 
     FROM SITE_MT.LICH_CHIEU@LINK_MT_OPS 
     WHERE NgayChieu = TO_DATE('01/05/2026', 'DD/MM/YYYY')) LC 
    ON CT.MaLich = LC.MaLich
JOIN 
    -- Nhánh P_MN: Chiếu 2 cột và lọc phim Hành Động tại Local
    (SELECT MaPhim, TenPhim 
     FROM SITE_MN.PHIM_CO_BAN 
     WHERE TheLoai LIKE N'%Phim Hành Động%') P 
    ON LC.MaPhim = P.MaPhim;
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
-- --------------------------------------------------------------------
-- CÂU TRUY VẤN MỨC 3 (TRONG SUỐT ÁNH XẠ ĐỊA PHƯƠNG)
-- --------------------------------------------------------------------
SELECT /*+ DRIVING_SITE(HD) */ 
    K.MaKH, K.HoTen, P.TenPhim, LC.GioChieu, HD.TongTienHD
FROM SITE_MN.KH_INFO K
JOIN SITE_MT.HOA_DON_CO_BAN@LINK_MT_OPS HD ON K.MaKH = HD.MaKH
JOIN SITE_MT.CHI_TIET_VE@LINK_MT_OPS CT ON HD.MaHD = CT.MaHD
JOIN SITE_MT.LICH_CHIEU@LINK_MT_OPS LC ON CT.MaLich = LC.MaLich
JOIN SITE_MN.PHIM_CO_BAN P ON LC.MaPhim = P.MaPhim
WHERE K.KhuVucSinhSong = 'MN'
  AND HD.PhuongThuc = 'MoMo'
  AND P.TheLoai LIKE N'%Phim Hành Động%'
  AND LC.NgayChieu = TO_DATE('01/05/2026', 'DD/MM/YYYY');
  
  
  
  
  
  
  
  
  
  
    
    
    
    

-- ====================================================================
-- Demo Index
-- ====================================================================
DELETE FROM PLAN_TABLE;
COMMIT;

-- Dọn Cache tại máy cục bộ trước khi test (Chạy bằng quyền SYS nếu cần)
ALTER SYSTEM FLUSH BUFFER_CACHE;
ALTER SYSTEM FLUSH SHARED_POOL;


-- 1. Tạo Function-Based Index cho các bảng tại Miền Nam
CREATE INDEX IDX_MN_FUNC_PT
ON SITE_MN.HOA_DON_CO_BAN(UPPER(PhuongThuc));

-- 2. Tạo Foreign Key Index cho bảng Chi tiết vé tại Miền Nam
CREATE INDEX IDX_FK_CT_MAHD 
ON SITE_MN.CHI_TIET_VE(MaHD);

commit;

DROP INDEX IDX_MN_FUNC_PT;
DROP INDEX IDX_FK_CT_MAHD;


-- Function-Based Index
EXPLAIN PLAN SET STATEMENT_ID = 'FUNC_INDEX_DEMO' FOR
SELECT MaHD, TongTienHD FROM SITE_MN.HOA_DON_CO_BAN 
WHERE UPPER(PhuongThuc) = 'MOMO'
UNION ALL
SELECT MaHD, TongTienHD FROM SITE_MT.HOA_DON_CO_BAN@LINK_MT_OPS 
WHERE UPPER(PhuongThuc) = 'MOMO';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'FUNC_INDEX_DEMO'));


-- FOREIGN KEY INDEX
EXPLAIN PLAN SET STATEMENT_ID = 'JOIN_INDEX' FOR
SELECT /*+ DRIVING_SITE(CT) */ 
    K.HoTen, HD.MaHD, CT.MaGhe, CT.GiaTien
FROM SITE_MN.KH_INFO K
JOIN SITE_MT.HOA_DON_CO_BAN@LINK_MT_OPS HD ON K.MaKH = HD.MaKH
JOIN SITE_MT.CHI_TIET_VE@LINK_MT_OPS CT ON HD.MaHD = CT.MaHD
WHERE K.MaKH = 'KHMN00000001';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'JOIN_INDEX'));