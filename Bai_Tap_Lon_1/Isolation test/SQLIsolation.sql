/* ==========================================================================
   REQUIREMENT 3 - DISTRIBUTED ISOLATION LEVEL & DEADLOCK DEMO
   Hệ thống: SITE_MB (Trụ sở) và SITE_MT (Chi nhánh)

   YÊU CẦU:
   - KHÔNG bật AutoCommit.
   - Mở 2 Connection trong SQL Developer:
       Connection 1: SITE_MB
       Connection 2: SITE_MT
   - Bôi đen từng block theo đúng thứ tự rồi Run Ctrl + Enter.
   - Không bấm Run Script toàn bộ từ đầu đến cuối.

   DB Link:
   - Từ SITE_MB sang SITE_MT: LINK_MT_OPS
   - Từ SITE_MT sang SITE_MB: LINK_MB_OPS

   Nếu DB Link của nhóm khác tên thì đổi lại cho đúng.
========================================================================== */


/* ==========================================================================
   [PREPARE 0A] - CHUẨN BỊ DỮ LIỆU TẠI SITE_MT
   Chạy bằng owner/SYS tại SITE_MT.
========================================================================== */

DECLARE
    v_count NUMBER;
BEGIN
    DELETE FROM SITE_MT.CHI_TIET_VE
    WHERE MaHD LIKE 'HD_TEST%'
       OR MaHD IN ('HD_DL_MT', 'HD_DL_MB')
       OR MaChiTiet LIKE 'CT_%';

    DELETE FROM SITE_MT.HOA_DON_CO_BAN
    WHERE MaHD LIKE 'HD_TEST%'
       OR MaHD IN ('HD_DL_MT', 'HD_DL_MB');

    SELECT COUNT(*) INTO v_count
    FROM SITE_MT.CUM_RAP
    WHERE MaRap = 'RAP_MT_TEST';

    IF v_count = 0 THEN
        INSERT INTO SITE_MT.CUM_RAP (
            MaRap, TenRap, DiaChi, KhuVuc
        )
        VALUES (
            'RAP_MT_TEST',
            N'Rạp Miền Trung',
            N'Đà Nẵng',
            'MT'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MT.PHONG_CHIEU
    WHERE MaPhong = 'PMT_01';

    IF v_count = 0 THEN
        INSERT INTO SITE_MT.PHONG_CHIEU (
            MaPhong, MaRap, TenPhong
        )
        VALUES (
            'PMT_01',
            'RAP_MT_TEST',
            N'Phòng 1'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MT.LOAI_GHE
    WHERE MaLoai = 'VIP';

    IF v_count = 0 THEN
        INSERT INTO SITE_MT.LOAI_GHE (
            MaLoai, TenLoai, PhuThu
        )
        VALUES (
            'VIP',
            N'Ghế VIP',
            20000
        );
    END IF;

    FOR i IN 1..10 LOOP
        SELECT COUNT(*) INTO v_count
        FROM SITE_MT.GHE
        WHERE MaGhe = 'GMT_VIP_' || i;

        IF v_count = 0 THEN
            INSERT INTO SITE_MT.GHE (
                MaGhe, MaPhong, MaLoai, TenGhe
            )
            VALUES (
                'GMT_VIP_' || i,
                'PMT_01',
                'VIP',
                'V' || LPAD(i, 2, '0')
            );
        END IF;
    END LOOP;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MT.PHIM_CO_BAN
    WHERE MaPhim = 'PHIM_DEMO';

    IF v_count = 0 THEN
        INSERT INTO SITE_MT.PHIM_CO_BAN (
            MaPhim, TenPhim, TheLoai, ThoiLuong
        )
        VALUES (
            'PHIM_DEMO',
            N'Phim Bất Đồng Bộ',
            N'Hành động',
            120
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MT.LICH_CHIEU
    WHERE MaLich = 'LCMT_DEMO_01';

    IF v_count = 0 THEN
        INSERT INTO SITE_MT.LICH_CHIEU (
            MaLich, MaPhim, MaPhong, NgayChieu, GioChieu, GiaVe
        )
        VALUES (
            'LCMT_DEMO_01',
            'PHIM_DEMO',
            'PMT_01',
            TRUNC(SYSDATE),
            SYSTIMESTAMP,
            100000
        );
    ELSE
        UPDATE SITE_MT.LICH_CHIEU
        SET MaPhim = 'PHIM_DEMO',
            MaPhong = 'PMT_01',
            NgayChieu = TRUNC(SYSDATE),
            GioChieu = SYSTIMESTAMP,
            GiaVe = 100000
        WHERE MaLich = 'LCMT_DEMO_01';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MT.LICH_CHIEU
    WHERE MaLich = 'LCMT_DEMO_02';

    IF v_count = 0 THEN
        INSERT INTO SITE_MT.LICH_CHIEU (
            MaLich, MaPhim, MaPhong, NgayChieu, GioChieu, GiaVe
        )
        VALUES (
            'LCMT_DEMO_02',
            'PHIM_DEMO',
            'PMT_01',
            TRUNC(SYSDATE),
            SYSTIMESTAMP + INTERVAL '3' HOUR,
            100000
        );
    ELSE
        UPDATE SITE_MT.LICH_CHIEU
        SET MaPhim = 'PHIM_DEMO',
            MaPhong = 'PMT_01',
            NgayChieu = TRUNC(SYSDATE),
            GioChieu = SYSTIMESTAMP + INTERVAL '3' HOUR,
            GiaVe = 100000
        WHERE MaLich = 'LCMT_DEMO_02';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MT.KH_INFO
    WHERE MaKH = 'KHMT_DEMO';

    IF v_count = 0 THEN
        INSERT INTO SITE_MT.KH_INFO (
            MaKH, HoTen, KhuVucSinhSong, Email, DiemTichLuy
        )
        VALUES (
            'KHMT_DEMO',
            N'Khách MT',
            'MT',
            'mt@test.com',
            0
        );
    END IF;

    COMMIT;
END;
/


/* ==========================================================================
   [PREPARE 0B] - CHUẨN BỊ DỮ LIỆU TẠI SITE_MB
   Chạy bằng owner/SYS tại SITE_MB.
========================================================================== */

DECLARE
    v_count NUMBER;
BEGIN
    DELETE FROM SITE_MB.CHI_TIET_VE
    WHERE MaHD LIKE 'HD_TEST%'
       OR MaHD IN ('HD_DL_MT', 'HD_DL_MB')
       OR MaChiTiet LIKE 'CT_%';

    DELETE FROM SITE_MB.HOA_DON_CO_BAN
    WHERE MaHD LIKE 'HD_TEST%'
       OR MaHD IN ('HD_DL_MT', 'HD_DL_MB');

    SELECT COUNT(*) INTO v_count
    FROM SITE_MB.CUM_RAP
    WHERE MaRap = 'RAP_MB_TEST';

    IF v_count = 0 THEN
        INSERT INTO SITE_MB.CUM_RAP (
            MaRap, TenRap, DiaChi, KhuVuc
        )
        VALUES (
            'RAP_MB_TEST',
            N'Rạp Miền Bắc',
            N'Hà Nội',
            'MB'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MB.PHONG_CHIEU
    WHERE MaPhong = 'PMB_01';

    IF v_count = 0 THEN
        INSERT INTO SITE_MB.PHONG_CHIEU (
            MaPhong, MaRap, TenPhong
        )
        VALUES (
            'PMB_01',
            'RAP_MB_TEST',
            N'Phòng 1'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MB.LOAI_GHE
    WHERE MaLoai = 'VIP';

    IF v_count = 0 THEN
        INSERT INTO SITE_MB.LOAI_GHE (
            MaLoai, TenLoai, PhuThu
        )
        VALUES (
            'VIP',
            N'Ghế VIP',
            20000
        );
    END IF;

    FOR i IN 1..10 LOOP
        SELECT COUNT(*) INTO v_count
        FROM SITE_MB.GHE
        WHERE MaGhe = 'GMB_VIP_' || i;

        IF v_count = 0 THEN
            INSERT INTO SITE_MB.GHE (
                MaGhe, MaPhong, MaLoai, TenGhe
            )
            VALUES (
                'GMB_VIP_' || i,
                'PMB_01',
                'VIP',
                'V' || LPAD(i, 2, '0')
            );
        END IF;
    END LOOP;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MB.PHIM_CO_BAN
    WHERE MaPhim = 'PHIM_DEMO';

    IF v_count = 0 THEN
        INSERT INTO SITE_MB.PHIM_CO_BAN (
            MaPhim, TenPhim, TheLoai, ThoiLuong
        )
        VALUES (
            'PHIM_DEMO',
            N'Phim Bất Đồng Bộ',
            N'Hành động',
            120
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MB.LICH_CHIEU
    WHERE MaLich = 'LCMB_DEMO';

    IF v_count = 0 THEN
        INSERT INTO SITE_MB.LICH_CHIEU (
            MaLich, MaPhim, MaPhong, NgayChieu, GioChieu, GiaVe
        )
        VALUES (
            'LCMB_DEMO',
            'PHIM_DEMO',
            'PMB_01',
            TRUNC(SYSDATE),
            SYSTIMESTAMP,
            100000
        );
    ELSE
        UPDATE SITE_MB.LICH_CHIEU
        SET MaPhim = 'PHIM_DEMO',
            MaPhong = 'PMB_01',
            NgayChieu = TRUNC(SYSDATE),
            GioChieu = SYSTIMESTAMP,
            GiaVe = 100000
        WHERE MaLich = 'LCMB_DEMO';
    END IF;

    /* Quan trọng: SITE_MB có FK KH_INFO(MaKH) -> KH_AUTH(MaKH)
       nên phải insert KH_AUTH trước KH_INFO.
    */

    SELECT COUNT(*) INTO v_count
    FROM SITE_MB.KH_AUTH
    WHERE MaKH = 'KHMB_DEMO';

    IF v_count = 0 THEN
        INSERT INTO SITE_MB.KH_AUTH (
            MaKH, MatKhau
        )
        VALUES (
            'KHMB_DEMO',
            '123456'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM SITE_MB.KH_INFO
    WHERE MaKH = 'KHMB_DEMO';

    IF v_count = 0 THEN
        INSERT INTO SITE_MB.KH_INFO (
            MaKH, HoTen, KhuVucSinhSong, Email, DiemTichLuy
        )
        VALUES (
            'KHMB_DEMO',
            N'Khách MB',
            'MB',
            'mb@test.com',
            0
        );
    END IF;

    COMMIT;
END;
/


/* ==========================================================================
   TEST CASE 0: ORACLE KHÔNG HỖ TRỢ READ UNCOMMITTED / REPEATABLE READ
   Chạy thử ở bất kỳ session nào.
========================================================================== */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
-- Kỳ vọng: ORA-02179: valid options: ISOLATION LEVEL { SERIALIZABLE | READ COMMITTED }

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
-- Kỳ vọng: ORA-02179: valid options: ISOLATION LEVEL { SERIALIZABLE | READ COMMITTED }

ROLLBACK;


/* ==========================================================================
   TEST CASE 1: DIRTY READ KHÔNG XẢY RA TRONG ORACLE
   Mục tiêu: S1 insert hóa đơn/vé chưa COMMIT, S2 đọc qua DB Link không thấy.
========================================================================== */


/* --- BƯỚC 1: [CHẠY Ở SITE_MT] - [USER: STAFF_MT] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

INSERT INTO SITE_MT.HOA_DON_CO_BAN (
    MaHD, MaKH, NgayMua, TongTienHD, PhuongThuc, NodeTao
)
VALUES (
    'HD_TEST_DIRTY', 'KHMT_DEMO', SYSTIMESTAMP, 600000, 'BANKING', 'NODE_MT'
);

INSERT ALL
  INTO SITE_MT.CHI_TIET_VE (
      MaChiTiet, MaHD, MaLich, MaGhe, GiaTien
  )
  VALUES (
      'CT_DT_1', 'HD_TEST_DIRTY', 'LCMT_DEMO_01', 'GMT_VIP_1', 120000
  )
  INTO SITE_MT.CHI_TIET_VE (
      MaChiTiet, MaHD, MaLich, MaGhe, GiaTien
  )
  VALUES (
      'CT_DT_2', 'HD_TEST_DIRTY', 'LCMT_DEMO_01', 'GMT_VIP_2', 120000
  )
  INTO SITE_MT.CHI_TIET_VE (
      MaChiTiet, MaHD, MaLich, MaGhe, GiaTien
  )
  VALUES (
      'CT_DT_3', 'HD_TEST_DIRTY', 'LCMT_DEMO_01', 'GMT_VIP_3', 120000
  )
  INTO SITE_MT.CHI_TIET_VE (
      MaChiTiet, MaHD, MaLich, MaGhe, GiaTien
  )
  VALUES (
      'CT_DT_4', 'HD_TEST_DIRTY', 'LCMT_DEMO_01', 'GMT_VIP_4', 120000
  )
  INTO SITE_MT.CHI_TIET_VE (
      MaChiTiet, MaHD, MaLich, MaGhe, GiaTien
  )
  VALUES (
      'CT_DT_5', 'HD_TEST_DIRTY', 'LCMT_DEMO_01', 'GMT_VIP_5', 120000
  )
SELECT * FROM dual;

-- DỪNG Ở ĐÂY. KHÔNG COMMIT.


/* --- BƯỚC 2: [CHẠY Ở SITE_MB] - [USER: DIR_MB] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT lc.MaLich, NVL(SUM(ct.GiaTien), 0) AS TongDoanhThu
FROM SITE_MT.LICH_CHIEU@LINK_MT_OPS lc
LEFT JOIN SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
    ON lc.MaLich = ct.MaLich
WHERE lc.MaLich = 'LCMT_DEMO_01'
GROUP BY lc.MaLich;

-- Kỳ vọng: TongDoanhThu = 0 hoặc không bao gồm 5 vé chưa commit.


/* --- BƯỚC 3: [QUAY LẠI SITE_MT] - [USER: STAFF_MT] --- */

ROLLBACK;
-- Dọn dữ liệu chưa commit của Test Case 1.

--DONE 
/* ==========================================================================
   TEST CASE 2: LOST UPDATE
========================================================================== */


/* ==========================================================================
   TEST CASE 2A: READ COMMITTED - GÂY LOST UPDATE
========================================================================== */


/* --- PREPARE: [CHẠY Ở SITE_MT] --- */

ROLLBACK;

UPDATE SITE_MT.LICH_CHIEU
SET GiaVe = 100000
WHERE MaPhim = 'PHIM_DEMO';

COMMIT;


/* --- BƯỚC 1: [CHẠY Ở SITE_MT] - [USER: MANAGER_MT] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT MaLich, GiaVe
FROM SITE_MT.LICH_CHIEU
WHERE MaPhim = 'PHIM_DEMO'
ORDER BY MaLich;

UPDATE SITE_MT.LICH_CHIEU
SET GiaVe = GiaVe + 15000
WHERE MaPhim = 'PHIM_DEMO';

-- DỪNG Ở ĐÂY. KHÔNG COMMIT.


/* --- BƯỚC 2: [CHẠY Ở SITE_MB] - [USER: MANAGER_MB] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

UPDATE SITE_MT.LICH_CHIEU@LINK_MT_OPS
SET GiaVe = 90000
WHERE MaPhim = 'PHIM_DEMO';

-- Lệnh này sẽ bị chờ vì S1 đang giữ lock.


/* --- BƯỚC 3: [QUAY LẠI SITE_MT] - [USER: MANAGER_MT] --- */

COMMIT;


/* --- BƯỚC 4: [QUAY LẠI SITE_MB] - [USER: MANAGER_MB] --- */

COMMIT;


/* --- BƯỚC 5: [CHECK - CHẠY Ở SITE_MT] --- */

SELECT MaLich, GiaVe
FROM SITE_MT.LICH_CHIEU
WHERE MaPhim = 'PHIM_DEMO'
ORDER BY MaLich;

-- Kỳ vọng: tất cả GiaVe = 90000.
-- Kết luận: cập nhật 115000 của S1 bị S2 ghi đè => Lost Update.


/* ==========================================================================
   TEST CASE 2B: SERIALIZABLE - CHẶN LOST UPDATE
========================================================================== */


/* --- PREPARE: [CHẠY Ở SITE_MT] --- */

ROLLBACK;

UPDATE SITE_MT.LICH_CHIEU
SET GiaVe = 100000
WHERE MaPhim = 'PHIM_DEMO';

COMMIT;


/* --- BƯỚC 1: [CHẠY Ở SITE_MT] - [USER: MANAGER_MT] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

UPDATE SITE_MT.LICH_CHIEU
SET GiaVe = GiaVe + 15000
WHERE MaPhim = 'PHIM_DEMO';

-- DỪNG Ở ĐÂY. KHÔNG COMMIT.


/* --- BƯỚC 2: [CHẠY Ở SITE_MB] - [USER: MANAGER_MB] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

UPDATE SITE_MT.LICH_CHIEU@LINK_MT_OPS
SET GiaVe = 90000
WHERE MaPhim = 'PHIM_DEMO';

-- Lệnh này sẽ bị chờ.


/* --- BƯỚC 3: [QUAY LẠI SITE_MT] - [USER: MANAGER_MT] --- */

COMMIT;


/* --- BƯỚC 4: [QUAY LẠI SITE_MB] - [USER: MANAGER_MB] --- */

-- Kỳ vọng tại S2 sau khi S1 commit:
-- ORA-08177: can't serialize access for this transaction

ROLLBACK;


/* ==========================================================================
   TEST CASE 3: NON-REPEATABLE READ
========================================================================== */


/* ==========================================================================
   TEST CASE 3A: READ COMMITTED - GÂY NON-REPEATABLE READ
========================================================================== */


/* --- PREPARE: [CHẠY Ở SITE_MT] --- */

ROLLBACK;

DELETE FROM SITE_MT.CHI_TIET_VE
WHERE MaChiTiet IN ('CT_NR_1', 'CT_NR_2');

DELETE FROM SITE_MT.HOA_DON_CO_BAN
WHERE MaHD = 'HD_TEST_NR';

COMMIT;

INSERT INTO SITE_MT.HOA_DON_CO_BAN (
    MaHD, MaKH, NgayMua, TongTienHD, PhuongThuc, NodeTao
)
VALUES (
    'HD_TEST_NR', 'KHMT_DEMO', SYSTIMESTAMP, 240000, 'CASH', 'NODE_MT'
);

INSERT INTO SITE_MT.CHI_TIET_VE (
    MaChiTiet, MaHD, MaLich, MaGhe, GiaTien
)
VALUES (
    'CT_NR_1', 'HD_TEST_NR', 'LCMT_DEMO_01', 'GMT_VIP_1', 120000
);

INSERT INTO SITE_MT.CHI_TIET_VE (
    MaChiTiet, MaHD, MaLich, MaGhe, GiaTien
)
VALUES (
    'CT_NR_2', 'HD_TEST_NR', 'LCMT_DEMO_01', 'GMT_VIP_2', 120000
);

COMMIT;


/* --- BƯỚC 1: [CHẠY Ở SITE_MB] - [USER: DIR_MB] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT lc.MaPhim, SUM(ct.GiaTien) AS Tong_Doanh_Thu
FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
JOIN SITE_MT.LICH_CHIEU@LINK_MT_OPS lc
    ON ct.MaLich = lc.MaLich
WHERE lc.MaLich = 'LCMT_DEMO_01'
  AND ct.MaHD = 'HD_TEST_NR'
GROUP BY lc.MaPhim;

-- Kỳ vọng lần 1: 240000.


/* --- BƯỚC 2: [CHẠY Ở SITE_MT] - [USER: STAFF_MT] --- */

ROLLBACK;

UPDATE SITE_MT.CHI_TIET_VE
SET GiaTien = GiaTien * 0.5
WHERE MaHD = 'HD_TEST_NR';

COMMIT;


/* --- BƯỚC 3: [QUAY LẠI SITE_MB] - [USER: DIR_MB] --- */

SELECT lc.MaPhim, SUM(ct.GiaTien) AS Tong_Doanh_Thu
FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
JOIN SITE_MT.LICH_CHIEU@LINK_MT_OPS lc
    ON ct.MaLich = lc.MaLich
WHERE lc.MaLich = 'LCMT_DEMO_01'
  AND ct.MaHD = 'HD_TEST_NR'
GROUP BY lc.MaPhim;

-- Kỳ vọng lần 2: 120000.
-- Kết luận: cùng một truy vấn đọc lại ra kết quả khác => Non-repeatable Read.

COMMIT;


/* ==========================================================================
   TEST CASE 3B: SERIALIZABLE - CHẶN NON-REPEATABLE READ
========================================================================== */


/* --- PREPARE: [CHẠY Ở SITE_MT] --- */

ROLLBACK;

UPDATE SITE_MT.CHI_TIET_VE
SET GiaTien = 120000
WHERE MaHD = 'HD_TEST_NR';

UPDATE SITE_MT.HOA_DON_CO_BAN
SET TongTienHD = 240000
WHERE MaHD = 'HD_TEST_NR';

COMMIT;


/* --- BƯỚC 1: [CHẠY Ở SITE_MB] - [USER: DIR_MB] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT lc.MaPhim, SUM(ct.GiaTien) AS Tong_Doanh_Thu
FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
JOIN SITE_MT.LICH_CHIEU@LINK_MT_OPS lc
    ON ct.MaLich = lc.MaLich
WHERE lc.MaLich = 'LCMT_DEMO_01'
  AND ct.MaHD = 'HD_TEST_NR'
GROUP BY lc.MaPhim;

-- Kỳ vọng lần 1: 240000.


/* --- BƯỚC 2: [CHẠY Ở SITE_MT] - [USER: STAFF_MT] --- */

ROLLBACK;

UPDATE SITE_MT.CHI_TIET_VE
SET GiaTien = GiaTien * 0.5
WHERE MaHD = 'HD_TEST_NR';

COMMIT;


/* --- BƯỚC 3: [QUAY LẠI SITE_MB] - [USER: DIR_MB] --- */

SELECT lc.MaPhim, SUM(ct.GiaTien) AS Tong_Doanh_Thu
FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
JOIN SITE_MT.LICH_CHIEU@LINK_MT_OPS lc
    ON ct.MaLich = lc.MaLich
WHERE lc.MaLich = 'LCMT_DEMO_01'
  AND ct.MaHD = 'HD_TEST_NR'
GROUP BY lc.MaPhim;

-- Kỳ vọng: vẫn giữ 240000.

COMMIT;


/* ==========================================================================
   TEST CASE 4: PHANTOM READ
   Mục tiêu:
   - READ COMMITTED: S1 đếm số vé, S2 insert thêm vé, S1 đếm lại thấy tăng.
   - SERIALIZABLE: S1 đếm số vé, S2 insert thêm vé, S1 đếm lại không đổi.

   LƯU Ý:
   - Không bật AutoCommit.
   - Mở 2 connection:
       S1: SITE_MB - user DIR_MB
       S2: SITE_MT - user STAFF_MT / owner SITE_MT
   - Chạy từng block theo comment.
   - Không chạy toàn bộ một lần.
========================================================================== */


/* ==========================================================================
   TEST CASE 4A: READ COMMITTED - GÂY PHANTOM READ
========================================================================== */


/* --- PREPARE 4A: [CHẠY Ở SITE_MT] --- */

ROLLBACK;

DELETE FROM SITE_MT.CHI_TIET_VE
WHERE MaChiTiet IN ('CT_PR_1', 'CT_PR_2', 'CT_PR_3', 'CT_PR_4');

DELETE FROM SITE_MT.HOA_DON_CO_BAN
WHERE MaHD IN ('HD_TEST_PR_BASE', 'HD_TEST_PR', 'HD_TEST_PR_2');

COMMIT;

INSERT INTO SITE_MT.HOA_DON_CO_BAN (
    MaHD,
    MaKH,
    NgayMua,
    TongTienHD,
    PhuongThuc,
    NodeTao
)
VALUES (
    'HD_TEST_PR_BASE',
    'KHMT_DEMO',
    SYSTIMESTAMP,
    240000,
    'CASH',
    'NODE_MT'
);

INSERT INTO SITE_MT.CHI_TIET_VE (
    MaChiTiet,
    MaHD,
    MaLich,
    MaGhe,
    GiaTien
)
VALUES (
    'CT_PR_1',
    'HD_TEST_PR_BASE',
    'LCMT_DEMO_01',
    'GMT_VIP_5',
    120000
);

INSERT INTO SITE_MT.CHI_TIET_VE (
    MaChiTiet,
    MaHD,
    MaLich,
    MaGhe,
    GiaTien
)
VALUES (
    'CT_PR_2',
    'HD_TEST_PR_BASE',
    'LCMT_DEMO_01',
    'GMT_VIP_6',
    120000
);

COMMIT;


/* --- BƯỚC 1: [CHẠY Ở SITE_MB] - [USER: DIR_MB] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

SELECT COUNT(*) AS So_Luong_Ve_VIP_Da_Ban
FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
WHERE ct.MaLich = 'LCMT_DEMO_01'
  AND ct.MaGhe IN ('GMT_VIP_5', 'GMT_VIP_6', 'GMT_VIP_7', 'GMT_VIP_8');

-- KẾT QUẢ KỲ VỌNG LẦN 1:
-- SO_LUONG_VE_VIP_DA_BAN = 2


/* --- BƯỚC 2: [CHẠY Ở SITE_MT] - [USER: STAFF_MT] --- */

ROLLBACK;

INSERT INTO SITE_MT.HOA_DON_CO_BAN (
    MaHD,
    MaKH,
    NgayMua,
    TongTienHD,
    PhuongThuc,
    NodeTao
)
VALUES (
    'HD_TEST_PR',
    'KHMT_DEMO',
    SYSTIMESTAMP,
    120000,
    'MOMO',
    'NODE_MT'
);

INSERT INTO SITE_MT.CHI_TIET_VE (
    MaChiTiet,
    MaHD,
    MaLich,
    MaGhe,
    GiaTien
)
VALUES (
    'CT_PR_3',
    'HD_TEST_PR',
    'LCMT_DEMO_01',
    'GMT_VIP_7',
    120000
);

COMMIT;


/* --- BƯỚC 3: [QUAY LẠI SITE_MB] - [USER: DIR_MB] --- */

SELECT COUNT(*) AS So_Luong_Ve_VIP_Da_Ban
FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
WHERE ct.MaLich = 'LCMT_DEMO_01'
  AND ct.MaGhe IN ('GMT_VIP_5', 'GMT_VIP_6', 'GMT_VIP_7', 'GMT_VIP_8');

-- KẾT QUẢ KỲ VỌNG LẦN 2:
-- SO_LUONG_VE_VIP_DA_BAN = 3
-- KẾT LUẬN:
-- Ở READ COMMITTED, S1 đọc lần 1 thấy 2 vé.
-- S2 insert thêm 1 vé và COMMIT.
-- S1 đọc lại thấy 3 vé.
-- => Phantom Read xảy ra.

COMMIT;


/* ==========================================================================
   TEST CASE 4B: SERIALIZABLE - CHẶN PHANTOM READ
========================================================================== */


/* --- PREPARE 4B: [CHẠY Ở SITE_MT] --- */

ROLLBACK;

DELETE FROM SITE_MT.CHI_TIET_VE
WHERE MaChiTiet IN ('CT_PR_3', 'CT_PR_4');

DELETE FROM SITE_MT.HOA_DON_CO_BAN
WHERE MaHD IN ('HD_TEST_PR', 'HD_TEST_PR_2');

COMMIT;

-- Sau prepare này, dữ liệu nền còn:
-- CT_PR_1 với GMT_VIP_5
-- CT_PR_2 với GMT_VIP_6
-- Tổng cộng: 2 vé


/* --- BƯỚC 1: [CHẠY Ở SITE_MB] - [USER: DIR_MB] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT COUNT(*) AS So_Luong_Ve_VIP_Da_Ban
FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
WHERE ct.MaLich = 'LCMT_DEMO_01'
  AND ct.MaGhe IN ('GMT_VIP_5', 'GMT_VIP_6', 'GMT_VIP_7', 'GMT_VIP_8');

-- KẾT QUẢ KỲ VỌNG LẦN 1:
-- SO_LUONG_VE_VIP_DA_BAN = 2


/* --- BƯỚC 2: [CHẠY Ở SITE_MT] - [USER: STAFF_MT] --- */

ROLLBACK;

INSERT INTO SITE_MT.HOA_DON_CO_BAN (
    MaHD,
    MaKH,
    NgayMua,
    TongTienHD,
    PhuongThuc,
    NodeTao
)
VALUES (
    'HD_TEST_PR_2',
    'KHMT_DEMO',
    SYSTIMESTAMP,
    120000,
    'MOMO',
    'NODE_MT'
);

INSERT INTO SITE_MT.CHI_TIET_VE (
    MaChiTiet,
    MaHD,
    MaLich,
    MaGhe,
    GiaTien
)
VALUES (
    'CT_PR_4',
    'HD_TEST_PR_2',
    'LCMT_DEMO_01',
    'GMT_VIP_8',
    120000
);

COMMIT;


/* --- BƯỚC 3: [QUAY LẠI SITE_MB] - [USER: DIR_MB] --- */

SELECT COUNT(*) AS So_Luong_Ve_VIP_Da_Ban
FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
WHERE ct.MaLich = 'LCMT_DEMO_01'
  AND ct.MaGhe IN ('GMT_VIP_5', 'GMT_VIP_6', 'GMT_VIP_7', 'GMT_VIP_8');

-- KẾT QUẢ KỲ VỌNG:
-- SO_LUONG_VE_VIP_DA_BAN = 2
-- Dù S2 đã insert thêm vé GMT_VIP_8 và COMMIT,
-- S1 vẫn không thấy dòng mới trong cùng transaction SERIALIZABLE.


/* --- BƯỚC 4: [VẪN Ở SITE_MB] - COMMIT S1 RỒI ĐỌC LẠI TRANSACTION MỚI --- */

COMMIT;

SELECT COUNT(*) AS So_Luong_Ve_VIP_Da_Ban
FROM SITE_MT.CHI_TIET_VE@LINK_MT_OPS ct
WHERE ct.MaLich = 'LCMT_DEMO_01'
  AND ct.MaGhe IN ('GMT_VIP_5', 'GMT_VIP_6', 'GMT_VIP_7', 'GMT_VIP_8');

-- KẾT QUẢ KỲ VỌNG SAU COMMIT:
-- SO_LUONG_VE_VIP_DA_BAN = 3
-- KẾT LUẬN:
-- Ở SERIALIZABLE, S1 không thấy phantom row trong cùng transaction.
-- Sau khi S1 COMMIT và mở transaction mới, dòng mới mới xuất hiện.


/* ==========================================================================
   TEST CASE 5: DISTRIBUTED DEADLOCK
   Chạy prepare tại SITE_MT vì cần gọi sang SITE_MB qua LINK_MB_OPS.
========================================================================== */


/* --- PREPARE DEADLOCK: [CHẠY Ở SITE_MT và SITE_MB] --- */

ROLLBACK;

DELETE FROM SITE_MB.CHI_TIET_VE
WHERE MaHD IN ('HD_DL_MT', 'HD_DL_MB')
   OR MaChiTiet IN ('CT_DL_CHEO_1', 'CT_DL_CHEO_2');

DELETE FROM SITE_MB.HOA_DON_CO_BAN
WHERE MaHD IN ('HD_DL_MT', 'HD_DL_MB');

COMMIT;


/* --- BƯỚC 1: [CHẠY Ở SITE_MT] - [USER: STAFF_MT] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

INSERT INTO SITE_MT.HOA_DON_CO_BAN (
    MaHD, MaKH, NgayMua, TongTienHD, PhuongThuc, NodeTao
)
VALUES (
    'HD_DL_MT', 'KHMT_DEMO', SYSTIMESTAMP, 100000, 'CASH', 'NODE_MT'
);

-- DỪNG Ở ĐÂY. KHÔNG COMMIT.


/* --- BƯỚC 2: [CHẠY Ở SITE_MB] - [USER: STAFF_MB] --- */

ROLLBACK;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

INSERT INTO SITE_MB.HOA_DON_CO_BAN (
    MaHD, MaKH, NgayMua, TongTienHD, PhuongThuc, NodeTao
)
VALUES (
    'HD_DL_MB', 'KHMB_DEMO', SYSTIMESTAMP, 100000, 'CASH', 'NODE_MB'
);

-- DỪNG Ở ĐÂY. KHÔNG COMMIT.


/* --- BƯỚC 3: [CHẠY Ở SITE_MT] - [USER: STAFF_MT] --- */

INSERT INTO SITE_MB.CHI_TIET_VE@LINK_MB_OPS (
    MaChiTiet, MaHD, MaLich, MaGhe, GiaTien
)
VALUES (
    'CT_DL_CHEO_1', 'HD_DL_MB', 'LCMB_DEMO', 'GMB_VIP_9', 100000
);

-- S1 sẽ bị chờ vì hóa đơn HD_DL_MB đang bị S2 giữ lock.


/* --- BƯỚC 4: [CHẠY Ở SITE_MB] - [USER: STAFF_MB] --- */

INSERT INTO SITE_MT.CHI_TIET_VE@LINK_MT_OPS (
    MaChiTiet, MaHD, MaLich, MaGhe, GiaTien
)
VALUES (
    'CT_DL_CHEO_2', 'HD_DL_MT', 'LCMT_DEMO_01', 'GMT_VIP_9', 100000
);

-- Kỳ vọng:
-- ORA-00060: deadlock detected while waiting for resource
-- hoặc ORA-02049: timeout: distributed transaction waiting for lock


/* --- BƯỚC 5: XẢ KHÓA Ở CẢ HAI SESSION --- */

ROLLBACK;

-- Sang session còn lại cũng chạy:
-- ROLLBACK;