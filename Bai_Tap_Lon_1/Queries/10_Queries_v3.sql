----------------------------------------------------------------------
-- ĐỒ ÁN CSDL PHÂN TÁN: KỊCH BẢN 10 CÂU TRUY VẤN TỐI ƯU TOÀN QUỐC
-- Phân bổ thực thi trên cả 3 Node (MB, MT, MN) với RBAC chuẩn
----------------------------------------------------------------------

-- ====================================================================
-- ====================================================================
-- PHẦN A: THỰC THI TẠI NODE 1 (MIỀN BẮC - TRỤ SỞ)
-- ====================================================================
-- ====================================================================

-- --------------------------------------------------------------------
-- CÂU 1: Thống kê Thể loại phim bán chạy nhất TOÀN QUỐC (CROSS APPLY)
-- THỰC THI TẠI SITE: MIỀN BẮC (NODE 1)
-- CHẠY BẰNG USER: CEO_MB (Giám đốc Tổng)
-- QUYỀN SỬ DỤNG: LINK_MT_EXEC, LINK_MN_EXEC
-- TỐI ƯU: Cắt chuỗi đa trị bằng CROSS APPLY, Push-down Aggregate xuống từng Node.
-- --------------------------------------------------------------------
WITH TOAN_QUOC_VE AS (
    SELECT MaLich, MaGhe FROM SITE_MB.CHI_TIET_VE
    UNION ALL
    SELECT MaLich, MaGhe FROM SITE_MT.CHI_TIET_VE@LINK_MT_EXEC
    UNION ALL
    SELECT MaLich, MaGhe FROM SITE_MN.CHI_TIET_VE@LINK_MN_EXEC
),
TOAN_QUOC_LICH AS (
    SELECT MaLich, MaPhim FROM SITE_MB.LICH_CHIEU
    UNION ALL
    SELECT MaLich, MaPhim FROM SITE_MT.LICH_CHIEU@LINK_MT_EXEC
    UNION ALL
    SELECT MaLich, MaPhim FROM SITE_MN.LICH_CHIEU@LINK_MN_EXEC
),
-- CTE MỚI: Tách chuỗi Thể loại phim thành các dòng riêng biệt
SPLIT_PHIM AS (
    SELECT 
        P.MaPhim,
        -- Lấy từng cụm từ được ngăn cách bởi dấu phẩy và xóa khoảng trắng 2 đầu
        TRIM(REGEXP_SUBSTR(P.TheLoai, '[^,]+', 1, n.Lvl)) AS TheLoai_Don
    FROM 
        SITE_MB.PHIM_CO_BAN P
    CROSS APPLY (
        -- Tạo ra số lượng dòng tương ứng với số lượng thể loại của bộ phim đó
        SELECT LEVEL AS Lvl 
        FROM DUAL 
        CONNECT BY LEVEL <= REGEXP_COUNT(P.TheLoai, ',') + 1
    ) n
)
SELECT 
    P_SPLIT.TheLoai_Don AS TheLoai, 
    COUNT(V.MaGhe) AS TongSoVeBanRa
FROM 
    SPLIT_PHIM P_SPLIT
JOIN 
    TOAN_QUOC_LICH L ON P_SPLIT.MaPhim = L.MaPhim
JOIN 
    TOAN_QUOC_VE V ON L.MaLich = V.MaLich
GROUP BY 
    P_SPLIT.TheLoai_Don
ORDER BY 
    TongSoVeBanRa DESC;


-- --------------------------------------------------------------------
-- CÂU 2: Đối soát Kế toán - Tính tổng phí giao dịch Ngân hàng theo khu vực
-- THỰC THI TẠI SITE: MIỀN BẮC (NODE 1)
-- CHẠY BẰNG USER: DIR_MB (Giám đốc Chi nhánh MB / Kế toán trưởng)
-- QUYỀN SỬ DỤNG: LINK_MT_EXEC, LINK_MN_EXEC
-- TỐI ƯU: Kéo mã Hóa đơn từ 2 miền về để khớp với bảng Quản trị (chỉ có ở MB).
-- --------------------------------------------------------------------
-- 1. DỮ LIỆU TẠI MIỀN BẮC (Truy vấn Local)
SELECT 
    'Miền Bắc' AS NguonPhatSinh, HD_MB.PhuongThuc, SUM(QT.PhiGiaoDich) AS TongPhi
FROM SITE_MB.HOA_DON_CO_BAN HD_MB
JOIN SITE_MB.HOA_DON_QUAN_TRI QT ON HD_MB.MaHD = QT.MaHD
WHERE HD_MB.PhuongThuc != 'Tiền mặt'
GROUP BY HD_MB.PhuongThuc

UNION ALL

-- 2. DỮ LIỆU TỪ MIỀN TRUNG (Truy vấn qua Link)
SELECT 
    'Miền Trung' AS NguonPhatSinh, HD_MT.PhuongThuc, SUM(QT.PhiGiaoDich) AS TongPhi
FROM SITE_MT.HOA_DON_CO_BAN@LINK_MT_EXEC HD_MT
JOIN SITE_MB.HOA_DON_QUAN_TRI QT ON HD_MT.MaHD = QT.MaHD
WHERE HD_MT.PhuongThuc != 'Tiền mặt'
GROUP BY HD_MT.PhuongThuc

UNION ALL

-- 3. DỮ LIỆU TỪ MIỀN NAM (Truy vấn qua Link)
SELECT 
    'Miền Nam' AS NguonPhatSinh, HD_MN.PhuongThuc, SUM(QT.PhiGiaoDich) AS TongPhi
FROM SITE_MN.HOA_DON_CO_BAN@LINK_MN_EXEC HD_MN
JOIN SITE_MB.HOA_DON_QUAN_TRI QT ON HD_MN.MaHD = QT.MaHD
WHERE HD_MN.PhuongThuc != 'Tiền mặt'
GROUP BY HD_MN.PhuongThuc;



-- --------------------------------------------------------------------
-- CÂU 3: Phép CHIA (Division) - Quản lý tìm khách Miền Bắc "Cuồng phim"
-- Tìm Khách Miền Bắc đã xem TẤT CẢ các phim chiếu ngày 01/05/2026 ở Miền Nam.
-- THỰC THI TẠI SITE: MIỀN BẮC (NODE 1)
-- CHẠY BẰNG USER: MANAGER_MB
-- QUYỀN SỬ DỤNG: LINK_MN_OPS
-- --------------------------------------------------------------------

-- [CÁCH 1]: CHƯA TỐI ƯU (BẢN GỐC) - Dùng NOT EXISTS lồng nhau (Gây nghẽn mạng)

SELECT K.MaKH, K.HoTen 
FROM SITE_MB.KH_INFO K
WHERE NOT EXISTS (
    SELECT P.MaPhim 
    FROM SITE_MN.LICH_CHIEU@LINK_MN_OPS LCMN
    JOIN SITE_MB.PHIM_CO_BAN P ON LCMN.MaPhim = P.MaPhim
    WHERE LCMN.NgayChieu = TO_DATE('01/05/2026', 'DD/MM/YYYY')
    AND NOT EXISTS (
        SELECT 1 
        FROM SITE_MB.HOA_DON_CO_BAN HD 
        JOIN SITE_MN.CHI_TIET_VE@LINK_MN_OPS CT ON HD.MaHD = CT.MaHD
        JOIN SITE_MN.LICH_CHIEU@LINK_MN_OPS LC ON CT.MaLich = LC.MaLich
        WHERE HD.MaKH = K.MaKH
          AND LC.MaPhim = P.MaPhim
    )
);
/

-- [CÁCH 2]: ĐÃ TỐI ƯU - Sử dụng Đếm tập hợp (Counting) thay cho Phép chia lồng
WITH PHIM_CHIEU_MN AS (
    -- Gói 1: Lấy danh sách các phim chiếu tại MN ngày 01/05 (Ép lưu vào Cache tạm tại MB)
    SELECT /*+ MATERIALIZE */ DISTINCT MaPhim 
    FROM SITE_MN.LICH_CHIEU@LINK_MN_OPS
    WHERE NgayChieu = TO_DATE('01/05/2026', 'DD/MM/YYYY')
),
LICH_SU_MUA_MN AS (
    -- Gói 2: Lấy lịch sử mua vé tại MN trong ngày đó của TẤT CẢ mọi người.
    -- Dùng DRIVING_SITE ép MN tự Join nội bộ cho xong, rồi mới gom về Cache tạm tại MB.
    SELECT /*+ DRIVING_SITE(LC) MATERIALIZE */ DISTINCT HD.MaKH, LC.MaPhim
    FROM SITE_MN.HOA_DON_CO_BAN@LINK_MN_OPS HD
    JOIN SITE_MN.CHI_TIET_VE@LINK_MN_OPS CT ON HD.MaHD = CT.MaHD
    JOIN SITE_MN.LICH_CHIEU@LINK_MN_OPS LC ON CT.MaLich = LC.MaLich
    WHERE LC.NgayChieu = TO_DATE('01/05/2026', 'DD/MM/YYYY')
)
-- BƯỚC CHÍNH: Chạy Double NOT EXISTS hoàn toàn trên RAM (Cache) của máy Miền Bắc
SELECT K.MaKH, K.HoTen 
FROM SITE_MB.KH_INFO K
WHERE NOT EXISTS (
    -- Không tồn tại một bộ phim nào (trong tập chiếu ngày 01/05 ở MN)
    SELECT P.MaPhim 
    FROM PHIM_CHIEU_MN P
    WHERE NOT EXISTS (
        -- Mà khách hàng K này (tại MB) CHƯA mua (trong tập lịch sử mua ở MN)
        SELECT 1 
        FROM LICH_SU_MUA_MN V
        WHERE V.MaKH = K.MaKH 
          AND V.MaPhim = P.MaPhim
    )
);




-- ====================================================================
-- ====================================================================
-- PHẦN B: THỰC THI TẠI NODE 2 (CHI NHÁNH MIỀN TRUNG)
-- ====================================================================
-- ====================================================================

-- --------------------------------------------------------------------
-- CÂU 4: Phép GIAO (INTERSECT) - Khách hàng MT "thích đi du lịch"
-- Tìm Khách MT đã từng mua vé ở CẢ Miền Bắc và Miền Nam.
-- THỰC THI TẠI SITE: MIỀN TRUNG (NODE 2)
-- CHẠY BẰNG USER: STAFF_MT (Nhân viên Quầy)
-- QUYỀN SỬ DỤNG: LINK_MB_OPS, LINK_MN_OPS
-- --------------------------------------------------------------------
SELECT MaKH FROM SITE_MB.HOA_DON_CO_BAN@LINK_MB_OPS WHERE NodeTao = 'NODE_MB'
INTERSECT
SELECT MaKH FROM SITE_MN.HOA_DON_CO_BAN@LINK_MN_OPS WHERE NodeTao = 'NODE_MN'
INTERSECT
SELECT MaKH FROM SITE_MT.KH_INFO; -- Chỉ lấy người gốc Miền Trung


-- --------------------------------------------------------------------
-- CÂU 5: Phân tích Insight - Vinh danh Khách MT chi tiêu NHIỀU NHẤT tại MB
-- THỰC THI TẠI SITE: MIỀN TRUNG (NODE 2)
-- CHẠY BẰNG USER: DIR_MT (Giám đốc MT)
-- QUYỀN SỬ DỤNG: LINK_MB_EXEC
-- TỐI ƯU: Push-down Aggregate, dùng FETCH FIRST 1 ROWS ONLY thay cho SubQuery
-- --------------------------------------------------------------------
SELECT /*+ DRIVING_SITE(HD_MB) */ K.HoTen, SUM(HD_MB.TongTienHD) AS TongChiTieuTaiMB
FROM SITE_MT.KH_INFO K
JOIN SITE_MB.HOA_DON_CO_BAN@LINK_MB_EXEC HD_MB ON K.MaKH = HD_MB.MaKH
GROUP BY K.HoTen
ORDER BY TongChiTieuTaiMB DESC
FETCH FIRST 1 ROWS ONLY;


-- --------------------------------------------------------------------
-- CÂU 6: Phân tán Khung giờ (ĐÃ FIX THÀNH DISTRIBUTED) 
-- Quản lý Miền Trung phân tích: "Khách hàng Miền Trung khi mua vé ở Miền Nam thường chọn khung giờ nào?"
-- THỰC THI TẠI SITE: MIỀN TRUNG (NODE 2)
-- CHẠY BẰNG USER: MANAGER_MT (Quản lý Rạp)
-- QUYỀN SỬ DỤNG: LINK_MN_OPS
-- TỐI ƯU: Dùng DRIVING_SITE ép xử lý tại MN, chỉ gửi bảng kết quả nhỏ về MT
-- --------------------------------------------------------------------
SELECT /*+ DRIVING_SITE(LC) */
    TO_CHAR(LC.GioChieu, 'HH24') || ':00 - ' || TO_CHAR(LC.GioChieu + INTERVAL '1' HOUR, 'HH24') || ':00' AS KhungGio,
    COUNT(CT.MaChiTiet) AS SoVeKhachMT_MuaTaiMN,
    SUM(CT.GiaTien) AS DoanhThuMangVe
FROM SITE_MT.KH_INFO K
JOIN SITE_MN.HOA_DON_CO_BAN@LINK_MN_OPS HD ON K.MaKH = HD.MaKH
JOIN SITE_MN.CHI_TIET_VE@LINK_MN_OPS CT ON HD.MaHD = CT.MaHD
JOIN SITE_MN.LICH_CHIEU@LINK_MN_OPS LC ON CT.MaLich = LC.MaLich
GROUP BY TO_CHAR(LC.GioChieu, 'HH24') || ':00 - ' || TO_CHAR(LC.GioChieu + INTERVAL '1' HOUR, 'HH24') || ':00'
ORDER BY SoVeKhachMT_MuaTaiMN DESC;

-- ====================================================================
-- ====================================================================
-- PHẦN C: THỰC THI TẠI NODE 3 (CHI NHÁNH MIỀN NAM)
-- ====================================================================
-- ====================================================================

-- --------------------------------------------------------------------
-- CÂU 7: Phép HỢP (UNION) - Lọc danh sách Khách hàng VIP Toàn quốc
-- THỰC THI TẠI SITE: MIỀN NAM (NODE 3)
-- CHẠY BẰNG USER: MANAGER_MN (Quản lý Rạp)
-- QUYỀN SỬ DỤNG: LINK_MB_OPS, LINK_MT_OPS
-- --------------------------------------------------------------------
SELECT MaKH, HoTen, KhuVucSinhSong, DiemTichLuy FROM SITE_MN.KH_INFO WHERE DiemTichLuy > 2000
UNION
SELECT MaKH, HoTen, KhuVucSinhSong, DiemTichLuy FROM SITE_MB.KH_INFO@LINK_MB_OPS WHERE DiemTichLuy > 2000
UNION
SELECT MaKH, HoTen, KhuVucSinhSong, DiemTichLuy FROM SITE_MT.KH_INFO@LINK_MT_OPS WHERE DiemTichLuy > 2000;


-- --------------------------------------------------------------------
-- CÂU 8: Phép TRỪ (MINUS) - Quản lý tìm khách Miền Nam CHƯA TỪNG mua vé ở Miền Bắc
-- THỰC THI TẠI SITE: MIỀN NAM (NODE 3)
-- CHẠY BẰNG USER: STAFF_MN (Nhân viên CSKH)
-- QUYỀN SỬ DỤNG: LINK_MB_OPS
-- --------------------------------------------------------------------
SELECT MaKH FROM SITE_MN.KH_INFO
MINUS
SELECT MaKH FROM SITE_MB.HOA_DON_CO_BAN@LINK_MB_OPS;

-- --------------------------------------------------------------------
-- CÂU 9: Doanh thu theo LOẠI GHẾ (VIP, STD, CPL) trên TOÀN QUỐC
-- THỰC THI TẠI SITE: MIỀN NAM (NODE 3)
-- CHẠY BẰNG USER: DIR_MN (Giám đốc MN)
-- QUYỀN SỬ DỤNG: LINK_MB_EXEC, LINK_MT_EXEC
-- --------------------------------------------------------------------
WITH VE_TOAN_QUOC AS (
    SELECT MaGhe, GiaTien FROM SITE_MN.CHI_TIET_VE
    UNION ALL
    SELECT MaGhe, GiaTien FROM SITE_MB.CHI_TIET_VE@LINK_MB_EXEC
    UNION ALL
    SELECT MaGhe, GiaTien FROM SITE_MT.CHI_TIET_VE@LINK_MT_EXEC
)
SELECT LG.TenLoai, COUNT(V.MaGhe) AS SoVeDaBan, SUM(V.GiaTien) AS DoanhThu
FROM SITE_MN.LOAI_GHE LG
JOIN SITE_MN.GHE G ON LG.MaLoai = G.MaLoai
JOIN VE_TOAN_QUOC V ON G.MaGhe = V.MaGhe
GROUP BY LG.TenLoai
ORDER BY DoanhThu DESC;

-- --------------------------------------------------------------------
-- CÂU 10: Distributed JOIN - Tra cứu Tóm tắt nội dung phim
-- THỰC THI TẠI SITE: MIỀN NAM (NODE 3)
-- CHẠY BẰNG USER: STAFF_MN (Nhân viên Quầy)
-- QUYỀN SỬ DỤNG: LINK_MB_OPS
-- LƯU Ý: Bảng PHIM_CHI_TIET (chứa Tóm Tắt) CHỈ CÓ ở Miền Bắc (Phân mảnh dọc).
-- Nhân viên MN phải Join qua DB Link để hiển thị cho khách xem nội dung phim.
-- --------------------------------------------------------------------
SELECT /*+ DRIVING_SITE(PCT) */ PCB.TenPhim, PCT.DaoDien, DBMS_LOB.SUBSTR(PCT.TomTat, 100, 1) AS NoiDungNgan
FROM SITE_MN.PHIM_CO_BAN PCB
JOIN SITE_MB.PHIM_CHI_TIET@LINK_MB_OPS PCT ON PCB.MaPhim = PCT.MaPhim
WHERE ROWNUM <= 10;
