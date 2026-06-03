-- =====================================================================
-- KỊCH BẢN KIỂM THỬ COMPOUND TRIGGER (CHẠY TỪNG BƯỚC TẠI SITE_MT)
-- Áp dụng dữ liệu CÓ SẴN (Không tạo thêm Rạp, Phòng, Phim, Loại Ghế, Ghế):
--   - MaPhim: P0010, P0012
--   - MaPhong: PMT0102, PMT0103
--   - MaGhe: PMT0102_A04, PMT0102_A05, PMT0103_B01, PMT0103_B02
-- =====================================================================

-- ---------------------------------------------------------------------
-- A. ĐỊNH NGHĨA TRIGGER (Chạy bằng tài khoản Quản trị - SITE_MT)
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER SITE_MT.TRG_CAP_NHAT_TONG_TIEN_COMPOUND
FOR INSERT OR UPDATE OR DELETE ON SITE_MT.CHI_TIET_VE
COMPOUND TRIGGER

    -- 1. DECLARATION
    TYPE t_MaHD_List IS TABLE OF SITE_MT.HOA_DON_CO_BAN.MaHD%TYPE;
    v_MaHD_Changed t_MaHD_List := t_MaHD_List();

    -- 2. AFTER EACH ROW
    AFTER EACH ROW IS
    BEGIN
        IF INSERTING OR UPDATING THEN
            v_MaHD_Changed.EXTEND;
            v_MaHD_Changed(v_MaHD_Changed.LAST) := :NEW.MaHD;
        END IF;
        
        IF DELETING OR UPDATING THEN
            v_MaHD_Changed.EXTEND;
            v_MaHD_Changed(v_MaHD_Changed.LAST) := :OLD.MaHD;
        END IF;
    END AFTER EACH ROW;

    -- 3. AFTER STATEMENT
    AFTER STATEMENT IS
        v_TongTienThucTe NUMBER(12, 2);
    BEGIN
        IF v_MaHD_Changed.COUNT > 0 THEN
            FOR i IN 1 .. v_MaHD_Changed.COUNT LOOP
                SELECT NVL(SUM(GiaTien), 0) INTO v_TongTienThucTe
                FROM SITE_MT.CHI_TIET_VE
                WHERE MaHD = v_MaHD_Changed(i);

                UPDATE SITE_MT.HOA_DON_CO_BAN
                SET TongTienHD = v_TongTienThucTe
                WHERE MaHD = v_MaHD_Changed(i);
            END LOOP;
        END IF;
    END AFTER STATEMENT;

END TRG_CAP_NHAT_TONG_TIEN_COMPOUND;
/

-- =====================================================================
-- COMPOUND TRIGGER CẬP NHẬT TỔNG TIỀN HÓA ĐƠN TẠI SITE_MB (MIỀN BẮC)
-- Chạy bằng tài khoản Quản trị của Node Miền Bắc (SITE_MB)
-- =====================================================================
CREATE OR REPLACE TRIGGER SITE_MB.TRG_CAP_NHAT_TONG_TIEN_COMPOUND
FOR INSERT OR UPDATE OR DELETE ON SITE_MB.CHI_TIET_VE
COMPOUND TRIGGER

    -- 1. DECLARATION: Khai báo mảng lưu trữ các MaHD bị thay đổi tại SITE_MB
    TYPE t_MaHD_List IS TABLE OF SITE_MB.HOA_DON_CO_BAN.MaHD%TYPE;
    v_MaHD_Changed t_MaHD_List := t_MaHD_List();

    -- 2. AFTER EACH ROW: Thu thập MaHD sau mỗi dòng bị tác động (Insert/Update/Delete)
    AFTER EACH ROW IS
    BEGIN
        IF INSERTING OR UPDATING THEN
            v_MaHD_Changed.EXTEND;
            v_MaHD_Changed(v_MaHD_Changed.LAST) := :NEW.MaHD;
        END IF;
        
        IF DELETING OR UPDATING THEN
            v_MaHD_Changed.EXTEND;
            v_MaHD_Changed(v_MaHD_Changed.LAST) := :OLD.MaHD;
        END IF;
    END AFTER EACH ROW;

    -- 3. AFTER STATEMENT: Tính toán tập trung và cập nhật vào bảng Master cục bộ
    AFTER STATEMENT IS
        v_TongTienThucTe NUMBER(12, 2);
    BEGIN
        IF v_MaHD_Changed.COUNT > 0 THEN
            FOR i IN 1 .. v_MaHD_Changed.COUNT LOOP
                -- Tính tổng tiền thực tế từ bảng Detail của SITE_MB
                SELECT NVL(SUM(GiaTien), 0) INTO v_TongTienThucTe
                FROM SITE_MB.CHI_TIET_VE
                WHERE MaHD = v_MaHD_Changed(i);

                -- Cập nhật tổng tiền vào bảng Master của SITE_MB
                UPDATE SITE_MB.HOA_DON_CO_BAN
                SET TongTienHD = v_TongTienThucTe
                WHERE MaHD = v_MaHD_Changed(i);
            END LOOP;
        END IF;
    END AFTER STATEMENT;

END TRG_CAP_NHAT_TONG_TIEN_COMPOUND;
/

-- =====================================================================
-- COMPOUND TRIGGER CẬP NHẬT TỔNG TIỀN HÓA ĐƠN TẠI SITE_MN (MIỀN NAM)
-- Chạy bằng tài khoản Quản trị của Node Miền Nam (SITE_MN)
-- =====================================================================
CREATE OR REPLACE TRIGGER SITE_MN.TRG_CAP_NHAT_TONG_TIEN_COMPOUND
FOR INSERT OR UPDATE OR DELETE ON SITE_MN.CHI_TIET_VE
COMPOUND TRIGGER

    -- 1. DECLARATION: Khai báo mảng lưu trữ các MaHD bị thay đổi tại SITE_MN
    TYPE t_MaHD_List IS TABLE OF SITE_MN.HOA_DON_CO_BAN.MaHD%TYPE;
    v_MaHD_Changed t_MaHD_List := t_MaHD_List();

    -- 2. AFTER EACH ROW: Thu thập MaHD sau mỗi dòng bị tác động (Insert/Update/Delete)
    AFTER EACH ROW IS
    BEGIN
        IF INSERTING OR UPDATING THEN
            v_MaHD_Changed.EXTEND;
            v_MaHD_Changed(v_MaHD_Changed.LAST) := :NEW.MaHD;
        END IF;
        
        IF DELETING OR UPDATING THEN
            v_MaHD_Changed.EXTEND;
            v_MaHD_Changed(v_MaHD_Changed.LAST) := :OLD.MaHD;
        END IF;
    END AFTER EACH ROW;

    -- 3. AFTER STATEMENT: Tính toán tập trung và cập nhật vào bảng Master cục bộ
    AFTER STATEMENT IS
        v_TongTienThucTe NUMBER(12, 2);
    BEGIN
        IF v_MaHD_Changed.COUNT > 0 THEN
            FOR i IN 1 .. v_MaHD_Changed.COUNT LOOP
                -- Tính tổng tiền thực tế từ bảng Detail của SITE_MN
                SELECT NVL(SUM(GiaTien), 0) INTO v_TongTienThucTe
                FROM SITE_MN.CHI_TIET_VE
                WHERE MaHD = v_MaHD_Changed(i);

                -- Cập nhật tổng tiền vào bảng Master của SITE_MN
                UPDATE SITE_MN.HOA_DON_CO_BAN
                SET TongTienHD = v_TongTienThucTe
                WHERE MaHD = v_MaHD_Changed(i);
            END LOOP;
        END IF;
    END AFTER STATEMENT;

END TRG_CAP_NHAT_TONG_TIEN_COMPOUND;
/


-- ---------------------------------------------------------------------
-- 0. KHỞI TẠO DỮ LIỆU ĐỂ TEST
-- Yêu cầu: Chạy bằng tài khoản Quản trị (SITE_MT)
-- ---------------------------------------------------------------------

-- [0.1] DỌN DẸP DỮ LIỆU KIỂM THỬ CŨ NẾU CÓ BỊ KẸT LẠI
DELETE FROM SITE_MT.CHI_TIET_VE WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02');
DELETE FROM SITE_MT.HOA_DON_CO_BAN WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02');
DELETE FROM SITE_MT.LICH_CHIEU WHERE MaLich IN ('LICH_TEST_01', 'LICH_TEST_02');
DELETE FROM SITE_MT.KH_INFO WHERE MaKH = 'KH_TEST_01';
COMMIT;

-- [0.2] KHỞI TẠO DỮ LIỆU KIỂM THỬ PHỤ THUỘC (Khách hàng & Lịch chiếu mới)
INSERT INTO SITE_MT.KH_INFO (MaKH, HoTen, KhuVucSinhSong) 
VALUES ('KH_TEST_01', 'Khach Hang Test', 'MT');

-- Lịch 1: Phim P0010, Phòng PMT0102
INSERT INTO SITE_MT.LICH_CHIEU (MaLich, MaPhim, MaPhong, NgayChieu, GioChieu, GiaVe) 
VALUES ('LICH_TEST_01', 'P0010', 'PMT0102', TRUNC(SYSDATE), TRUNC(SYSTIMESTAMP, 'HH'), 85000);

-- Lịch 2: Phim P0012, Phòng PMT0103
INSERT INTO SITE_MT.LICH_CHIEU (MaLich, MaPhim, MaPhong, NgayChieu, GioChieu, GiaVe) 
VALUES ('LICH_TEST_02', 'P0012', 'PMT0103', TRUNC(SYSDATE), TRUNC(SYSTIMESTAMP, 'HH'), 95000);
COMMIT;

-- [0.3] KHỞI TẠO 2 HÓA ĐƠN TRỐNG ĐỂ CHUẨN BỊ MUA VÉ
INSERT INTO SITE_MT.HOA_DON_CO_BAN (MaHD, MaKH, NgayMua, TongTienHD, PhuongThuc, NodeTao) 
VALUES ('HD_TEST_01', 'KH_TEST_01', CURRENT_TIMESTAMP, 0, 'MOMO', 'NODE_MT');

INSERT INTO SITE_MT.HOA_DON_CO_BAN (MaHD, MaKH, NgayMua, TongTienHD, PhuongThuc, NodeTao) 
VALUES ('HD_TEST_02', 'KH_TEST_01', CURRENT_TIMESTAMP, 0, 'MOMO', 'NODE_MT');
COMMIT;

SELECT MaHD, TongTienHD FROM SITE_MT.HOA_DON_CO_BAN WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02') ORDER BY MaHD;

SELECT * FROM SITE_MT.CHI_TIET_VE WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02') ORDER BY MaHD;
-- =====================================================================
-- BẮT ĐẦU CHẠY KỊCH BẢN KIỂM THỬ (MÔ PHỎNG ROLE NHÂN VIÊN)
-- =====================================================================

-- ---------------------------------------------------------------------
-- TC1. THÊM VÉ (INSERT DETAIL)
-- Kịch bản: Thêm 2 vé vào Hóa đơn 1 (Xem phim P0010 tại phòng PMT0102)
-- Sử dụng ghế thực tế: PMT0102_A04, PMT0102_A05
-- Kỳ vọng: TongTienHD của HD_TEST_01 tự động cập nhật thành 170,000
-- ---------------------------------------------------------------------
INSERT INTO SITE_MT.CHI_TIET_VE (MaChiTiet, MaHD, MaLich, MaGhe, GiaTien) 
VALUES ('CT_TEST_01', 'HD_TEST_01', 'LICH_TEST_01', 'PMT0102_A04', 85000);

INSERT INTO SITE_MT.CHI_TIET_VE (MaChiTiet, MaHD, MaLich, MaGhe, GiaTien) 
VALUES ('CT_TEST_02', 'HD_TEST_01', 'LICH_TEST_01', 'PMT0102_A05', 85000);
COMMIT;

-- >> KIỂM TRA KẾT QUẢ TC1:
SELECT MaHD, TongTienHD FROM SITE_MT.HOA_DON_CO_BAN WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02') ORDER BY MaHD;


-- ---------------------------------------------------------------------
-- TC2. CẬP NHẬT GIÁ VÉ (UPDATE PRICE)
-- Kịch bản: Giảm giá vé số 2 xuống còn 65,000
-- Kỳ vọng: TongTienHD của HD_TEST_01 giảm xuống còn 150,000
-- ---------------------------------------------------------------------
UPDATE SITE_MT.CHI_TIET_VE SET GiaTien = 65000 WHERE MaChiTiet = 'CT_TEST_02';
COMMIT;

-- >> KIỂM TRA KẾT QUẢ TC2:
SELECT MaHD, TongTienHD FROM SITE_MT.HOA_DON_CO_BAN WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02') ORDER BY MaHD;


-- ---------------------------------------------------------------------
-- TC3. CẬP NHẬT CHUYỂN HÓA ĐƠN (UPDATE FOREIGN KEY)
-- Kịch bản: Chuyển vé số 2 (đang giá 65,000) sang Hóa đơn 2
-- Kỳ vọng: HD_TEST_01 giảm còn 85,000 | HD_TEST_02 tăng lên 65,000
-- ---------------------------------------------------------------------
UPDATE SITE_MT.CHI_TIET_VE SET MaHD = 'HD_TEST_02' WHERE MaChiTiet = 'CT_TEST_02';
COMMIT;

-- >> KIỂM TRA KẾT QUẢ TC3:
SELECT MaHD, TongTienHD FROM SITE_MT.HOA_DON_CO_BAN WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02') ORDER BY MaHD;


-- ---------------------------------------------------------------------
-- TC4. CẬP NHẬT HÀNG LOẠT (BATCH UPDATE) - KIỂM TRA LỖI MUTATING TABLE
-- Kịch bản: Thêm 2 vé mới vào HD2 (Phòng PMT0103, Ghế B01, B02). 
--           Sau đó cập nhật đồng giá 50,000 cho tất cả vé của HD2.
-- Kỳ vọng: Trigger chạy mượt mà, không lỗi ORA-04091. Tổng HD2 = 150,000 (3 vé x 50k)
-- ---------------------------------------------------------------------
INSERT INTO SITE_MT.CHI_TIET_VE (MaChiTiet, MaHD, MaLich, MaGhe, GiaTien) 
VALUES ('CT_TEST_03', 'HD_TEST_02', 'LICH_TEST_02', 'PMT0103_B01', 95000);

INSERT INTO SITE_MT.CHI_TIET_VE (MaChiTiet, MaHD, MaLich, MaGhe, GiaTien) 
VALUES ('CT_TEST_04', 'HD_TEST_02', 'LICH_TEST_02', 'PMT0103_B02', 95000);
COMMIT;

-- Thực hiện cập nhật hàng loạt trên HD_TEST_02
UPDATE SITE_MT.CHI_TIET_VE SET GiaTien = 50000 WHERE MaHD = 'HD_TEST_02';
COMMIT;

-- >> KIỂM TRA KẾT QUẢ TC4:
SELECT MaHD, TongTienHD FROM SITE_MT.HOA_DON_CO_BAN WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02') ORDER BY MaHD;


-- ---------------------------------------------------------------------
-- TC5. KIỂM TRA BẢO MẬT (TỪ CHỐI LỆNH DELETE)
-- Kỳ vọng: Hệ thống chặn bằng quyền (Nếu tài khoản nhân viên không có quyền DELETE)
-- ---------------------------------------------------------------------
-- Lệnh dưới đây sẽ lỗi "ORA-01031: insufficient privileges" khi chạy ở acc nhân viên:
-- DELETE FROM SITE_MT.CHI_TIET_VE WHERE MaChiTiet = 'CT_TEST_01';


-- =====================================================================
-- 6. DỌN DẸP DỮ LIỆU RÁC (CLEANUP)
-- Yêu cầu: Quay lại tài khoản Quản trị (SITE_MT) để dọn dẹp sạch sẽ
-- Chỉ xóa những dữ liệu rác vừa tạo (Hóa đơn, Chi tiết vé, Lịch test, KH test)
-- =====================================================================
DELETE FROM SITE_MT.CHI_TIET_VE WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02');
DELETE FROM SITE_MT.HOA_DON_CO_BAN WHERE MaHD IN ('HD_TEST_01', 'HD_TEST_02');
DELETE FROM SITE_MT.LICH_CHIEU WHERE MaLich IN ('LICH_TEST_01', 'LICH_TEST_02');
DELETE FROM SITE_MT.KH_INFO WHERE MaKH = 'KH_TEST_01';
COMMIT;