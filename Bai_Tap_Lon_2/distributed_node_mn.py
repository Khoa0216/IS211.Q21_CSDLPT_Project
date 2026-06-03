from surrealdb import Surreal
import os
import json

# =====================================================================
# CẤU HÌNH THÔNG SỐ MẠNG & TÀI KHOẢN (NODE MIỀN NAM)
# =====================================================================
LOCAL_IP = "26.186.30.101"
LOCAL_NS = "cinema_db"
LOCAL_DB = "node_mn"
LOCAL_USER = "root"
LOCAL_PASS = "root"

REMOTE_IP = "26.55.32.236"  # IP Máy Luân
REMOTE_NS = "cinema_db"
REMOTE_DB = "node_mb"
REMOTE_USER = "mn_editor"   # Tài khoản được MB cấp cho MN
REMOTE_PASS = "mn_editor_123"

def execute_query(ip, user, password, ns, db, query_str):
    """Hàm Helper: Thực thi query tới bất kỳ node nào và bóc tách dữ liệu an toàn"""
    try:
        with Surreal(f"ws://{ip}:8000/rpc") as db_conn:
            # 1. Đăng nhập phân cấp (Root vs Database)
            if user == "root":
                db_conn.signin({"user": user, "pass": password})
            else:
                db_conn.signin({"user": user, "pass": password, "NS": ns, "DB": db})
            
            db_conn.use(ns, db)
            res = db_conn.query(query_str)
            
            # 2. Xử lý dữ liệu trả về
            if isinstance(res, list):
                # Nếu thư viện trả về kiểu bọc dict (VD: [{'status': 'OK', 'result': [...]}])
                if len(res) > 0 and isinstance(res[0], dict) and 'result' in res[0]:
                    if res[0].get('status') == 'ERR':
                        print(f"    -> [LỖI TỪ CSDL]: {res[0].get('detail')}")
                    return res[0].get('result', [])
                
                # Nếu thư viện trả về trực tiếp list data (Giống log của bạn)
                return res
            
            return []
    except Exception as e:
        print(f" [!] LỖI KẾT NỐI TỚI {ip}: {e}")
        return None

# =====================================================================
# YÊU CẦU 1: TÌNH TRONG SUỐT PHÂN TÁN (LOCATION TRANSPARENCY)
# =====================================================================
def tim_khach_hang_trong_suot(id_khach_hang):
    print(f"\n[*] Đang tìm kiếm khách hàng '{id_khach_hang}' trên toàn hệ thống...")
    
    # 1. Tìm ở Site Local trước (Miền Nam)
    local_data = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, f"SELECT * FROM {id_khach_hang};")
    if local_data:
        print("  -> [LOCAL] Tìm thấy dữ liệu NGAY TẠI Miền Nam!")
        return local_data[0]
        
    # 2. Nếu không có, tự động duyệt sang Site Remote (Miền Bắc)
    print("  -> [LOCAL] Không tìm thấy. Tự động định tuyến truy vấn sang Miền Bắc...")
    remote_data = execute_query(REMOTE_IP, REMOTE_USER, REMOTE_PASS, REMOTE_NS, REMOTE_DB, f"SELECT * FROM {id_khach_hang};")
    if remote_data:
        print("  -> [REMOTE] Tìm thấy dữ liệu TẠI Miền Bắc!")
        return remote_data[0]
        
    print("  -> [LỖI] Khách hàng không tồn tại trên toàn hệ thống.")
    return None

# =====================================================================
# YÊU CẦU 2: TRUY VẤN PHÂN TÁN (HỘI, GIAO, TRỪ)
# =====================================================================
def truy_van_phan_tan_tap_hop():
    print("\n[*] ĐANG THỰC HIỆN TRUY VẤN PHÂN TÁN (HỘI / GIAO / TRỪ)...")
    
    # Rút dữ liệu từ 2 mảnh
    mn_customers = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, "SELECT * FROM customer;") or []
    mb_customers = execute_query(REMOTE_IP, REMOTE_USER, REMOTE_PASS, REMOTE_NS, REMOTE_DB, "SELECT * FROM customer;") or []
    
    # =====================================================================
    # 1. Phép HỘI (UNION): In chi tiết danh sách khách hàng toàn quốc
    # =====================================================================
    tap_hop_toan_cuc = mn_customers + mb_customers
    print(f"\n  -> [PHÉP HỘI - UNION] Tổng số khách hàng toàn quốc ({len(tap_hop_toan_cuc)} người):")
    for kh in tap_hop_toan_cuc:
        kh_id = str(kh.get('id', 'N/A'))
        ho_ten = kh.get('ho_ten', 'N/A')
        khu_vuc = kh.get('khu_vuc', 'N/A')
        diem = kh.get('diem_tich_luy', 0)
        print(f"     - ID: {kh_id:<20} | Tên: {ho_ten:<20} | Khu vực: {khu_vuc} | Điểm: {diem}")
    
    # =====================================================================
    # 2. Xử lý dữ liệu Lịch chiếu & Phim (Cho phép Giao và Trừ)
    # =====================================================================
    phim_mn = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, "SELECT VALUE movie_id FROM showtime;") or []
    phim_mb = execute_query(REMOTE_IP, REMOTE_USER, REMOTE_PASS, REMOTE_NS, REMOTE_DB, "SELECT VALUE movie_id FROM showtime;") or []
    
    set_phim_mn = set(str(phim) for phim in phim_mn)
    set_phim_mb = set(str(phim) for phim in phim_mb)

    # Lấy thông tin chi tiết bảng Phim từ CSDL Local (Dữ liệu Global)
    danh_sach_phim = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, "SELECT * FROM movie;") or []
    tu_dien_phim = {str(phim.get('id')): phim for phim in danh_sach_phim}
    
    # =====================================================================
    # 3. Phép GIAO (INTERSECT)
    # =====================================================================
    phim_chung = set_phim_mn.intersection(set_phim_mb)
    print(f"\n  -> [PHÉP GIAO - INTERSECT] Các phim chiếu ở CẢ 2 MIỀN ({len(phim_chung)} phim):")
    for p_id in phim_chung:
        chi_tiet = tu_dien_phim.get(p_id, {})
        print(f"     - ID: {p_id:<12} | Tên phim: {chi_tiet.get('ten_phim', 'N/A'):<25} | Đạo diễn: {chi_tiet.get('dao_dien', 'N/A')}")
    
    # =====================================================================
    # 4. Phép TRỪ (EXCEPT)
    # Lưu ý: Cần chỉnh lại tên miền trong câu print tùy thuộc vào file đang chạy
    # Code mẫu dưới đây là cho máy MIỀN NAM (Trừ MN cho MB)
    # =====================================================================
    phim_chi_co_mn = set_phim_mn.difference(set_phim_mb)
    print(f"\n  -> [PHÉP TRỪ - EXCEPT] Các phim ĐỘC QUYỀN tại Node hiện tại ({len(phim_chi_co_mn)} phim):")
    for p_id in phim_chi_co_mn:
        chi_tiet = tu_dien_phim.get(p_id, {})
        print(f"     - ID: {p_id:<12} | Tên phim: {chi_tiet.get('ten_phim', 'N/A'):<25} | Đạo diễn: {chi_tiet.get('dao_dien', 'N/A')}")

# =====================================================================
# YÊU CẦU 3: ĐỒNG BỘ NHÂN BẢN (REPLICATION) CHO DỮ LIỆU GLOBAL
# =====================================================================
def cap_nhat_phim_dong_bo(movie_id, the_loai_moi):
    print(f"\n[*] Đang CẬP NHẬT (Replication) thể loại cho phim {movie_id}...")
    
    # [QUAN TRỌNG] BƯỚC 1: Lấy dữ liệu cũ để dự phòng Rollback
    old_data_res = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, f"SELECT the_loai FROM {movie_id};")
    if not old_data_res or len(old_data_res) == 0:
        print("  -> [LỖI] Không tìm thấy phim để cập nhật.")
        return
    the_loai_cu = old_data_res[0].get('the_loai')

    query = f"UPDATE {movie_id} SET the_loai = '{the_loai_moi}';"
    
    # BƯỚC 2: Cập nhật ở Local (Miền Nam)
    res_local = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query)
    if res_local:
        print("  -> [LOCAL] Cập nhật tạm thời thành công tại Miền Nam.")
        
        # BƯỚC 3: Cập nhật ở Remote (Miền Bắc)
        res_remote = execute_query(REMOTE_IP, REMOTE_USER, REMOTE_PASS, REMOTE_NS, REMOTE_DB, query)
        if res_remote:
            print("  -> [REMOTE] Đồng bộ thành công sang Miền Bắc.")
            print("  => GIAO DỊCH THÀNH CÔNG (COMMIT TOÀN CỤC)!")
        else:
            # BƯỚC 4: CƠ CHẾ TỰ ĐỘNG ROLLBACK
            print("  -> [LỖI] Không thể đồng bộ sang Miền Bắc.")
            print("  -> [HỆ THỐNG] Đang tiến hành TỰ ĐỘNG ROLLBACK...")
            
            # Trả lại giá trị cũ cho Local
            query_rollback = f"UPDATE {movie_id} SET the_loai = '{the_loai_cu}';"
            execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query_rollback)
            print(f"  => Đã hoàn tác cập nhật ở Local (trả về: '{the_loai_cu}'). ROLLBACK HOÀN TẤT!")
    else:
        print("  -> [LỖI] Cập nhật thất bại tại Local.")

def xoa_phim_dong_bo(movie_id):
    print(f"\n[*] Đang XÓA (Replication) phim {movie_id} trên toàn hệ thống...")
    
    # [QUAN TRỌNG] BƯỚC 1: Lấy TOÀN BỘ dữ liệu cũ để dự phòng Rollback
    old_data_res = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, f"SELECT * FROM {movie_id};")
    if not old_data_res or len(old_data_res) == 0:
        print("  -> [LỖI] Không tìm thấy phim để xóa.")
        return
    phim_cu = old_data_res[0]
    
    query = f"DELETE {movie_id};"
    
    # BƯỚC 2: Xóa ở Local (Miền Nam)
    res_local = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query)
    if res_local is not None:
        print("  -> [LOCAL] Xóa tạm thời thành công tại Miền Nam.")
        
        # BƯỚC 3: Xóa ở Remote (Miền Bắc)
        res_remote = execute_query(REMOTE_IP, REMOTE_USER, REMOTE_PASS, REMOTE_NS, REMOTE_DB, query)
        if res_remote is not None:
            print("  -> [REMOTE] Đồng bộ xóa thành công sang Miền Bắc.")
            print("  => GIAO DỊCH THÀNH CÔNG (COMMIT TOÀN CỤC)!")
        else:
            # BƯỚC 4: CƠ CHẾ TỰ ĐỘNG ROLLBACK
            print("  -> [LỖI] Không thể đồng bộ xóa sang Miền Bắc.")
            print("  -> [HỆ THỐNG] Đang tiến hành TỰ ĐỘNG ROLLBACK (Khôi phục dữ liệu)...")
            
            # Tái tạo lại bản ghi vừa xóa
            query_rollback = f"""
            CREATE {movie_id} CONTENT {{
                ten_phim: '{phim_cu.get('ten_phim')}',
                the_loai: '{phim_cu.get('the_loai')}',
                thoi_luong: {phim_cu.get('thoi_luong')},
                dao_dien: '{phim_cu.get('dao_dien')}'
            }};
            """
            execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query_rollback)
            print("  => Đã khôi phục lại bản ghi bị xóa ở Local. ROLLBACK HOÀN TẤT!")
    else:
        print("  -> [LỖI] Xóa thất bại tại Local.")

def them_phim_dong_bo(ma_phim, ten_phim, the_loai, thoi_luong, dao_dien):
    print(f"\n[*] Đang THÊM (Replication) phim {ma_phim} trên toàn hệ thống...")
    query_insert = f"""
    CREATE {ma_phim} CONTENT {{
        ten_phim: '{ten_phim}',
        the_loai: '{the_loai}',
        thoi_luong: {thoi_luong},
        dao_dien: '{dao_dien}'
    }};
    """
    
    # 1. Ghi ở Local (Miền Nam)
    res_local = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query_insert)
    
    if res_local is not None:
        print("  -> [LOCAL] Thêm tạm thời thành công tại Miền Nam.")
        
        # 2. Ghi ở Remote (Miền Bắc)
        res_remote = execute_query(REMOTE_IP, REMOTE_USER, REMOTE_PASS, REMOTE_NS, REMOTE_DB, query_insert)
        
        if res_remote is not None:
            print("  -> [REMOTE] Đồng bộ thêm thành công sang Miền Bắc.")
            print("  => GIAO DỊCH THÀNH CÔNG (COMMIT TOÀN CỤC)!")
        else:
            # === CƠ CHẾ TỰ ĐỘNG ROLLBACK (COMPENSATING TRANSACTION) ===
            print("  -> [LỖI] Không thể đồng bộ sang Miền Bắc.")
            print("  -> [HỆ THỐNG] Đang tiến hành TỰ ĐỘNG ROLLBACK...")
            
            # Gửi lệnh xóa bản ghi vừa tạo ở Local
            query_rollback = f"DELETE {ma_phim};"
            execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query_rollback)
            print("  => Đã xóa bản ghi tạm ở Local. ROLLBACK HOÀN TẤT, dữ liệu toàn vẹn!")
    else:
        print("  -> [LỖI] Thêm thất bại tại Local. Hủy giao dịch.")

# =====================================================================
# YÊU CẦU 4: PHÉP KẾT PHÂN TÁN KHÁCH HÀNG XEM PHIM P01 THEO ĐIỀU KIỆN
# =====================================================================
def truy_van_ket_phan_tan(min_diem, ma_phim):
    print(f"\n[*] ĐANG THỰC HIỆN PHÉP KẾT PHÂN TÁN (DISTRIBUTED GRAPH JOIN)...")
    print(f"    Điều kiện: diem_tich_luy >= {min_diem} VÀ đã xem phim '{ma_phim}'")
    
    # Sử dụng f-string để truyền linh hoạt cả min_diem và ma_phim vào truy vấn
    query_join = f"""
    SELECT id, ho_ten, khu_vuc, diem_tich_luy 
    FROM customer 
    WHERE diem_tich_luy >= {min_diem} 
      AND ->booked->showtime.movie_id CONTAINS {ma_phim};
    """
    
    # 1. Kết dữ liệu tại Node Local
    print("\n  [1] Kết quả truy vấn từ Node Local:")
    res_local = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query_join) or []
    if isinstance(res_local, list) and len(res_local) > 0:
        for kh in res_local:
            print(f"      - ID: {str(kh.get('id')):<20} | Tên: {kh.get('ho_ten'):<20} | Khu vực: {kh.get('khu_vuc')} | Điểm: {kh.get('diem_tich_luy')}")
    else:
        print("      -> Không có khách hàng nào thỏa mãn tại Node Local.")
        
    # 2. Kết dữ liệu tại Node Remote
    print("\n  [2] Kết quả truy vấn từ Node Remote:")
    res_remote = execute_query(REMOTE_IP, REMOTE_USER, REMOTE_PASS, REMOTE_NS, REMOTE_DB, query_join) or []
    if isinstance(res_remote, list) and len(res_remote) > 0:
        for kh in res_remote:
            print(f"      - ID: {str(kh.get('id')):<20} | Tên: {kh.get('ho_ten'):<20} | Khu vực: {kh.get('khu_vuc')} | Điểm: {kh.get('diem_tich_luy')}")
    else:
        print("      -> Không có khách hàng nào thỏa mãn tại Node Remote.")
        
    # 3. Hợp nhất
    tong_hop = res_local + res_remote
    print(f"\n  => TỔNG KẾT TOÀN CỤC: Tìm thấy {len(tong_hop)} khách hàng thỏa mãn điều kiện trên toàn hệ thống.")

# =====================================================================
# RESET DATABASE LOCAL TỪ FILE SURQL
# =====================================================================
def reset_database(file_path=r"C:\Users\LENOVO\Desktop\BTL2_IS211.Q21\Node_MN.surql"):
    print(f"\n[*] ĐANG RESET DATABASE LOCAL TỪ FILE: {file_path}...")
    try:
        if not os.path.exists(file_path):
            print(f"  => [LỖI] Không tìm thấy file {file_path} trong thư mục hiện tại.")
            return

        with open(file_path, 'r', encoding='utf-8') as file:
            query_script = file.read()
        
        res = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query_script)
        if res is not None:
            print("  => RESET THÀNH CÔNG! Dữ liệu Miền Nam đã trở về trạng thái gốc.")
        else:
            print("  => [LỖI] CSDL báo lỗi khi chạy script.")
    except Exception as e:
        print(f"  => [LỖI ĐỌC FILE]: {e}")

# =====================================================================
# CÁC HÀM THÊM DỮ LIỆU CỤC BỘ (LOCAL - MIỀN NAM)
# Ghi chú: Dữ liệu phân mảnh ngang, chỉ lưu tại site phát sinh giao dịch
# =====================================================================

def them_khach_hang_local(ma_kh, ho_ten, email, diem_tich_luy=0):
    print(f"\n[*] Đang THÊM KHÁCH HÀNG ({ma_kh}) cục bộ tại Miền Nam...")
    query = f"""
    CREATE {ma_kh} CONTENT {{
        ho_ten: '{ho_ten}',
        khu_vuc: 'MN',
        email: '{email}',
        diem_tich_luy: {diem_tich_luy}
    }};
    """
    res = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query)
    if res is not None:
        print(f"  -> [LOCAL] Đã tạo thành công khách hàng: {ho_ten}")
    else:
        print("  -> [LỖI] Thêm khách hàng thất bại.")

def them_lich_chieu_local(ma_lich, ma_phim, ma_rap, ma_phong, ngay_gio_chieu, gia_ve):
    print(f"\n[*] Đang THÊM LỊCH CHIẾU ({ma_lich}) cục bộ tại Miền Nam...")
    query = f"""
    CREATE {ma_lich} CONTENT {{
        movie_id: {ma_phim},
        cinema_id: {ma_rap},
        ma_phong: '{ma_phong}',
        ngay_gio_chieu: '{ngay_gio_chieu}',
        gia_ve: {gia_ve}
    }};
    """
    res = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query)
    if res is not None:
        print(f"  -> [LOCAL] Đã tạo thành công suất chiếu cho phim {ma_phim}")
    else:
        print("  -> [LỖI] Thêm lịch chiếu thất bại.")

def dat_ve_local(ma_kh, ma_lich, ma_hoa_don, phuong_thuc, danh_sach_ghe, tong_tien):
    print(f"\n[*] Đang TẠO HÓA ĐƠN ({ma_hoa_don}) cục bộ tại Miền Nam...")
    
    # Chuyển List Python sang chuỗi JSON để nạp vào biến danh_sach_ve
    ds_ghe_json = json.dumps(danh_sach_ghe)

    query = f"""
    RELATE {ma_kh} -> booked -> {ma_lich} CONTENT {{
        ma_hoa_don: '{ma_hoa_don}',
        thoi_gian_mua: time::now(),
        phuong_thuc: '{phuong_thuc}',
        node_tao: 'NODE_MN',
        danh_sach_ve: {ds_ghe_json},
        tong_tien: {tong_tien}
    }};
    """
    res = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query)
    if res is not None:
        print(f"  -> [LOCAL] Đặt vé thành công! Đã tạo Graph Edge từ {ma_kh} -> {ma_lich}.")
    else:
        print("  -> [LỖI] Đặt vé thất bại.")

# =====================================================================
# KIỂM TRA TÍNH SẴN SÀNG CỦA DỮ LIỆU LOCAL
# =====================================================================
def doc_du_lieu_local(ten_bang, id_ban_ghi=""):
    # Nếu có ID thì tìm đích danh, nếu không có ID thì lấy cả bảng
    target = f"{ten_bang}:{id_ban_ghi}" if id_ban_ghi else ten_bang
    
    if id_ban_ghi:
        print(f"\n[*] Đang TRUY VẤN LOCAL (Demo Slide 11): Tìm '{target}'...")
    else:
        print(f"\n[*] Đang TRUY VẤN LOCAL (Demo Slide 11): Lấy toàn bộ bảng '{target}'...")
    
    # Chỉ gọi thẳng vào CSDL Local (không qua mạng VPN)
    query = f"SELECT * FROM {target};"
    res = execute_query(LOCAL_IP, LOCAL_USER, LOCAL_PASS, LOCAL_NS, LOCAL_DB, query)
    
    if res and len(res) > 0:
        print(f"  -> [THÀNH CÔNG] Lấy được {len(res)} kết quả ngay cả khi mất kết nối mạng:")
        
        # In tối đa 5 bản ghi đầu tiên để tránh trôi màn hình Terminal khi báo cáo
        for i, record in enumerate(res[:5]):
            print(f"     --- Kết quả {i+1} ---")
            for key, value in record.items():
                print(f"     - {key}: {value}")
                
        if len(res) > 5:
            print(f"     ... (Đang ẩn bớt {len(res) - 5} kết quả nữa cho gọn màn hình)")
    else:
        print(f"  -> [TRỐNG] Không có dữ liệu tại {target}.")

if __name__ == "__main__":
    print("\n" + "="*60)
    print(" DEMO CSDL PHÂN TÁN - NODE MIỀN NAM (MÁY KHOA)")
    print("="*60)
    
    # 1. Demo Tìm kiếm trong suốt
    # kh = tim_khach_hang_trong_suot("customer:kh_mb_01")
    # if kh: print(f"    Chi tiết: {kh.get('ho_ten')} - Khu vực: {kh.get('khu_vuc')}")
    
    # 2. Demo Truy vấn phân tán
    # truy_van_phan_tan_tap_hop()
    
    # 3. Demo Phép Kết phân tán qua Đồ thị (Truyền động điểm và mã phim)
    # truy_van_ket_phan_tan(min_diem=100, ma_phim="movie:p01")
    
    # 4. Demo Đồng bộ Update
    # cap_nhat_phim_dong_bo("movie:p02", "Tâm lý, Tình cảm (Cập nhật Toàn Cục)")

    # 5. Demo Đồng bộ Delete (Cẩn thận khi chạy lệnh này vì nó sẽ xóa mất phim)
    # xoa_phim_dong_bo("movie:p01")

    # 6. Demo Đồng bộ Insert (Thêm phim mới vào cả 2 Node)
    # them_phim_dong_bo("movie:p05", "Bố Già", "Tâm lý, Gia đình", 128, "Trấn Thành")
    
    # 7. Demo Reset Database (Đưa tên file chính xác)
    # reset_database(r"C:\Users\LENOVO\Desktop\BTL2_IS211.Q21\Node_MN.surql")

    # 8. Demo Insert Khách hàng Local
    # them_khach_hang_local("customer:kh_mn_99", "Nguyễn Minh Khoa", "khoa.nguyen@gmail.com", 50)
    
    # 9. Demo Insert Lịch chiếu Local
    # them_lich_chieu_local("showtime:lc_mn_99", "movie:p02", "cinema:cgv_mn_01", "P_MN_01", "2026-06-10T19:00:00Z", 95000)
    
    # 10. Demo Tạo Hóa đơn (Graph Edge) Local
    # danh_sach_ve_demo = [
    #     {"ma_ghe": "H01", "loai_ghe": "VIP", "gia_tien": 95000},
    #     {"ma_ghe": "H02", "loai_ghe": "VIP", "gia_tien": 95000}
    # ]
    # dat_ve_local("customer:kh_mn_99", "showtime:lc_mn_99", "HDMN_999", "MoMo", danh_sach_ve_demo, 190000)

    # 11. Đọc dữ liệu nội bộ
    # doc_du_lieu_local("movie", "p01")
    # doc_du_lieu_local("movie")

    doc_du_lieu_local("showtime", "lc_mn_04")