-- =========================================================
-- FILE: Node_MB.surql
-- MỤC ĐÍCH: KHỞI TẠO CSDL VÀ DỮ LIỆU CHO CHI NHÁNH MIỀN BẮC
-- =========================================================

-- BƯỚC 1: KHỞI TẠO VÀ XÓA DỮ LIỆU CŨ
REMOVE DATABASE node_mb;
DEFINE NAMESPACE cinema_db;
USE NAMESPACE cinema_db DATABASE node_mb;

-- BƯỚC 2: TẠO TÀI KHOẢN PHÂN QUYỀN CHO MIỀN NAM TRUY CẬP
DEFINE USER mn_reader ON DATABASE PASSWORD 'mn_reader_123' ROLES VIEWER;
DEFINE USER mn_editor ON DATABASE PASSWORD 'mn_editor_123' ROLES EDITOR;

-- =====================================================================
-- BƯỚC 3: DỮ LIỆU GLOBAL - BẢNG PHIM (Giống hệt ở cả 2 máy)
-- =====================================================================
CREATE movie:p01 CONTENT {
    ten_phim: "Lật Mặt 7: Một Điều Ước",
    the_loai: "Gia đình, Tâm lý",
    thoi_luong: 138,
    dao_dien: "Lý Hải",
    tom_tat: "Câu chuyện cảm động về gia đình bà Hai..."
};

CREATE movie:p02 CONTENT {
    ten_phim: "Mai",
    the_loai: "Tâm lý, Tình cảm",
    thoi_luong: 131,
    dao_dien: "Trấn Thành",
    tom_tat: "Cuộc đời của một người phụ nữ tên Mai..."
};

CREATE movie:p03 CONTENT {
    ten_phim: "Đất Rừng Phương Nam",
    the_loai: "Lịch sử, Phiêu lưu",
    thoi_luong: 110,
    dao_dien: "Nguyễn Quang Dũng",
    tom_tat: "Hành trình tìm cha của bé An..."
};

CREATE movie:p04 CONTENT {
    ten_phim: "Đào, Phở và Piano",
    the_loai: "Lịch sử, Chiến tranh",
    thoi_luong: 100,
    dao_dien: "Phi Tiến Sơn",
    tom_tat: "Bối cảnh Hà Nội mùa đông 1946..."
};

-- =====================================================================
-- BƯỚC 4: DỮ LIỆU GLOBAL - BẢNG CỤM RẠP (Giống hệt ở cả 2 máy)
-- =====================================================================
CREATE cinema:cgv_mn_01 CONTENT {
    ten_rap: "CGV Landmark 81",
    khu_vuc: "MN",
    dia_chi: "Tầng B1, Vincom Landmark 81, Bình Thạnh, TP.HCM",
    phong_chieu: [
        { ma_phong: "P_MN_01", ten_phong: "Cinema 1 - Starium" },
        { ma_phong: "P_MN_02", ten_phong: "Cinema 2" }
    ]
};

CREATE cinema:cgv_mn_02 CONTENT {
    ten_rap: "CGV Hùng Vương Plaza",
    khu_vuc: "MN",
    dia_chi: "Tầng 5, Hùng Vương Plaza, Quận 5, TP.HCM",
    phong_chieu: [
        { ma_phong: "P_MN_03", ten_phong: "Cinema 3" },
        { ma_phong: "P_MN_04", ten_phong: "Cinema 4 - Gold Class" }
    ]
};

CREATE cinema:cgv_mb_01 CONTENT {
    ten_rap: "CGV Vincom Bà Triệu",
    khu_vuc: "MB",
    dia_chi: "191 Bà Triệu, Lê Đại Hành, Hai Bà Trưng, Hà Nội",
    phong_chieu: [
        { ma_phong: "P_MB_01", ten_phong: "Cinema 1" },
        { ma_phong: "P_MB_02", ten_phong: "Cinema 2 - IMAX" }
    ]
};

CREATE cinema:cgv_mb_02 CONTENT {
    ten_rap: "CGV Aeon Mall Long Biên",
    khu_vuc: "MB",
    dia_chi: "Tầng 3, TTTM Aeon Mall Long Biên, Quận Long Biên, Hà Nội",
    phong_chieu: [
        { ma_phong: "P_MB_03", ten_phong: "Cinema 3" },
        { ma_phong: "P_MB_04", ten_phong: "Cinema 4" }
    ]
};

-- =====================================================================
-- BƯỚC 5: DỮ LIỆU PHÂN MẢNH NGANG - KHÁCH HÀNG MIỀN BẮC
-- =====================================================================
CREATE customer:kh_mb_01 CONTENT { ho_ten: "Nguyễn Văn Bắc", khu_vuc: "MB", email: "bac.nguyen@gmail.com", diem_tich_luy: 100 };
CREATE customer:kh_mb_02 CONTENT { ho_ten: "Đinh Thị Bắc", khu_vuc: "MB", email: "dinh.bac@gmail.com", diem_tich_luy: 120 };

-- =====================================================================
-- BƯỚC 6: DỮ LIỆU PHÂN MẢNH NGANG - LỊCH CHIẾU MIỀN BẮC
-- =====================================================================
-- Miền Bắc chiếu phim p01, p02 và phim p04
CREATE showtime:lc_mb_01 CONTENT { movie_id: movie:p01, cinema_id: cinema:cgv_mb_01, ma_phong: "P_MB_01", ngay_gio_chieu: "2026-06-01T19:00:00Z", gia_ve: 90000 };
CREATE showtime:lc_mb_02 CONTENT { movie_id: movie:p02, cinema_id: cinema:cgv_mb_01, ma_phong: "P_MB_02", ngay_gio_chieu: "2026-06-02T20:00:00Z", gia_ve: 90000 };
CREATE showtime:lc_mb_03 CONTENT { movie_id: movie:p04, cinema_id: cinema:cgv_mb_01, ma_phong: "P_MB_01", ngay_gio_chieu: "2026-06-03T18:30:00Z", gia_ve: 85000 };
CREATE showtime:lc_mb_04 CONTENT { movie_id: movie:p02, cinema_id: cinema:cgv_mb_02, ma_phong: "P_MB_03", ngay_gio_chieu: "2026-06-04T20:00:00Z", gia_ve: 95000 };

-- =====================================================================
-- BƯỚC 7: GRAPH EDGE - HÓA ĐƠN & CHI TIẾT VÉ MIỀN BẮC
-- =====================================================================
-- HD1: Vé lc_mb_01 (90k) + 2 Ghế VIP (100k + 100k) = 290k
RELATE customer:kh_mb_01 -> booked -> showtime:lc_mb_01 CONTENT {
    ma_hoa_don: "HDMB_001",
    thoi_gian_mua: time::now(),
    phuong_thuc: "VNPay",
    node_tao: "NODE_MB",
    danh_sach_ve: [
        { ma_ghe: "F08", loai_ghe: "VIP", gia_tien: 100000 },
        { ma_ghe: "F09", loai_ghe: "VIP", gia_tien: 100000 }
    ],
    tong_tien: 290000
};

-- HD2: Vé lc_mb_04 (95k) + 1 Ghế VIP (30k) = 125k
RELATE customer:kh_mb_02 -> booked -> showtime:lc_mb_04 CONTENT {
    ma_hoa_don: "HDMB_002",
    thoi_gian_mua: time::now(),
    phuong_thuc: "ATM",
    node_tao: "NODE_MB",
    danh_sach_ve: [
        { ma_ghe: "E05", loai_ghe: "VIP", gia_tien: 30000 }
    ],
    tong_tien: 125000
};