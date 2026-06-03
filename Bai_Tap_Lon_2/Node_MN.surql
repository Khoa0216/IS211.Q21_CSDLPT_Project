-- =========================================================
-- FILE: Node_MN.surql
-- MỤC ĐÍCH: KHỞI TẠO CSDL VÀ DỮ LIỆU CHO CHI NHÁNH MIỀN NAM
-- =========================================================

-- BƯỚC 1: KHỞI TẠO VÀ XÓA DỮ LIỆU CŨ
REMOVE DATABASE node_mn;
DEFINE NAMESPACE cinema_db;
USE NAMESPACE cinema_db DATABASE node_mn;

-- BƯỚC 2: TẠO TÀI KHOẢN PHÂN QUYỀN CHO MIỀN BẮC TRUY CẬP
DEFINE USER mb_reader ON DATABASE PASSWORD 'mb_reader_123' ROLES VIEWER;
DEFINE USER mb_editor ON DATABASE PASSWORD 'mb_editor_123' ROLES EDITOR;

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
-- BƯỚC 5: DỮ LIỆU PHÂN MẢNH NGANG - KHÁCH HÀNG MIỀN NAM
-- =====================================================================
CREATE customer:kh_mn_01 CONTENT { ho_ten: "Trần Thị Nam", khu_vuc: "MN", email: "nam.tran@gmail.com", diem_tich_luy: 250 };
CREATE customer:kh_mn_02 CONTENT { ho_ten: "Lê Văn Phương Nam", khu_vuc: "MN", email: "phuongnam@gmail.com", diem_tich_luy: 50 };

-- =====================================================================
-- BƯỚC 6: DỮ LIỆU PHÂN MẢNH NGANG - LỊCH CHIẾU MIỀN NAM
-- =====================================================================
-- Miền Nam chiếu phim p01, p02 và phim p03
CREATE showtime:lc_mn_01 CONTENT { movie_id: movie:p01, cinema_id: cinema:cgv_mn_01, ma_phong: "P_MN_01", ngay_gio_chieu: "2026-06-01T20:30:00Z", gia_ve: 100000 };
CREATE showtime:lc_mn_02 CONTENT { movie_id: movie:p02, cinema_id: cinema:cgv_mn_01, ma_phong: "P_MN_02", ngay_gio_chieu: "2026-06-02T18:00:00Z", gia_ve: 100000 };
CREATE showtime:lc_mn_03 CONTENT { movie_id: movie:p03, cinema_id: cinema:cgv_mn_01, ma_phong: "P_MN_01", ngay_gio_chieu: "2026-06-03T19:30:00Z", gia_ve: 120000 };
CREATE showtime:lc_mn_04 CONTENT { movie_id: movie:p01, cinema_id: cinema:cgv_mn_02, ma_phong: "P_MN_03", ngay_gio_chieu: "2026-06-04T19:00:00Z", gia_ve: 110000 };

-- =====================================================================
-- BƯỚC 7: GRAPH EDGE - HÓA ĐƠN & CHI TIẾT VÉ MIỀN NAM
-- =====================================================================
-- HD1: Vé lc_mn_01 (100k) + Ghế Sweetbox (150k) = 250k
RELATE customer:kh_mn_01 -> booked -> showtime:lc_mn_01 CONTENT {
    ma_hoa_don: "HDMN_001",
    thoi_gian_mua: time::now(),
    phuong_thuc: "MoMo",
    node_tao: "NODE_MN",
    danh_sach_ve: [ 
        { ma_ghe: "G10", loai_ghe: "Sweetbox", gia_tien: 150000 } 
    ], 
    tong_tien: 250000 
};

-- HD2: Vé lc_mn_04 (110k) + Ghế Standard (20k) = 130k
RELATE customer:kh_mn_02 -> booked -> showtime:lc_mn_04 CONTENT {
    ma_hoa_don: "HDMN_002",
    thoi_gian_mua: time::now(),
    phuong_thuc: "ZaloPay",
    node_tao: "NODE_MN",
    danh_sach_ve: [
        { ma_ghe: "A12", loai_ghe: "Standard", gia_tien: 20000 }
    ],
    tong_tien: 130000
};