import os
import pandas as pd
import numpy as np
import oracledb

# ==========================================
# 1. CẤU HÌNH KẾT NỐI VÀ THƯ MỤC
# ==========================================
# CHÚ Ý: Đổi NODE_SUFFIX tương ứng với máy đang chạy (MB, MT, hoặc MN)
NODE_SUFFIX = "MN"  
username = f"SITE_{NODE_SUFFIX}"
password = "123456"
dsn = "26.186.30.101:1521/Oracle8" # Thay đổi DSN cho phù hợp

# ĐỔI TÊN THƯ MỤC TƯƠNG ỨNG VỚI NƠI CHỨA FILE CSV
FOLDER_PATHS = [r"C:\Users\LENOVO\Desktop\BTL1_IS211.Q21\Generate_Data\SIMULATEDULIEU"]

# ==========================================
# 2. THỨ TỰ INSERT BẮT BUỘC (CHA TRƯỚC - CON SAU)
# ==========================================
TABLE_INSERT_ORDER = [
    "CUM_RAP", 
    "PHONG_CHIEU", 
    "LOAI_GHE", 
    "GHE", 
    "PHIM_CO_BAN",
    "PHIM_CHI_TIET",    # Node MT, MN không có sẽ tự bỏ qua
    "KH_AUTH",          # Node MT, MN không có sẽ tự bỏ qua
    "KH_INFO", 
    "LICH_CHIEU", 
    "HOA_DON_CO_BAN", 
    "HOA_DON_QUAN_TRI", # Node MT, MN không có sẽ tự bỏ qua
    "CHI_TIET_VE"       # Insert cuối cùng
]

BATCH_SIZE = 50000  

# ==========================================
# HÀM DÒ TÌM TÊN FILE THÔNG MINH
# ==========================================
def find_csv_file(folders, table_name, node):
    """Tìm file CSV theo nhiều định dạng tên khác nhau (có FINAL, có Node, hoặc tên gốc)"""
    possible_names = [
        f"FINAL_{table_name}_{node}.csv",   # VD: FINAL_HOA_DON_CO_BAN_MN.csv
        f"{table_name}_{node}.csv",         # VD: KH_INFO_MN.csv
        f"FINAL_{table_name}.csv",          # VD: FINAL_HOA_DON_QUAN_TRI_MB.csv
        f"{table_name}.csv"                 # VD: CUM_RAP.csv
    ]
    
    for folder in folders:
        for name in possible_names:
            path = os.path.join(folder, name)
            if os.path.exists(path):
                return path
    return None

# ==========================================
# 3. THỰC THI IMPORT
# ==========================================
try:
    # Mở kết nối Database
    connection = oracledb.connect(user=username, password=password, dsn=dsn)
    cursor = connection.cursor()
    print(f"✅ Đã kết nối thành công tới Database User: {username}\n" + "="*50)

    # ĐỒNG BỘ FORMAT NGÀY GIỜ
    cursor.execute("ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD'")
    cursor.execute("ALTER SESSION SET NLS_TIMESTAMP_FORMAT = 'YYYY-MM-DD HH24:MI:SS'")
    # Ép Oracle nhận diện đúng dấu thập phân nếu có
    cursor.execute("ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,'")

    for table_name in TABLE_INSERT_ORDER:
        # Gọi hàm dò tìm file
        file_path = find_csv_file(FOLDER_PATHS, table_name, NODE_SUFFIX)
        
        if not file_path:
            print(f"⏭️ BỎ QUA bảng {table_name} (Không tìm thấy file tương ứng).")
            continue

        print(f"⏳ Đang xử lý bảng: {table_name} \n   (Nguồn: {os.path.basename(file_path)})")
        total_inserted = 0
        
        try:
            for chunk in pd.read_csv(file_path, chunksize=BATCH_SIZE):
                
                # BƯỚC QUAN TRỌNG: Làm sạch dữ liệu cho Oracle
                # Chuyển đổi mọi loại NaT, NaN của pandas/numpy về None gốc của Python
                chunk = chunk.replace({np.nan: None})
                
                # Chuyển đổi an toàn sang list of tuples (Ép kiểu native Python)
                data_to_insert = [tuple(None if pd.isna(item) else item for item in row) for row in chunk.itertuples(index=False)]

                # Tạo chuỗi SQL động
                columns_str = ", ".join(chunk.columns)
                placeholders = ", ".join([f":{i+1}" for i in range(len(chunk.columns))])
                sql = f"INSERT INTO {table_name} ({columns_str}) VALUES ({placeholders})"

                try:
                    cursor.executemany(sql, data_to_insert)
                    connection.commit()
                    total_inserted += cursor.rowcount
                    print(f"   -> Đã insert lô {cursor.rowcount} dòng...")
                except oracledb.DatabaseError as db_err:
                    print(f"   ❌ [LỖI DATABASE] Dừng Insert lô này. Chi tiết: {db_err}")
                    connection.rollback()
                    break 

            print(f"✅ Hoàn tất bảng {table_name}. Tổng insert: {total_inserted} dòng\n" + "-"*50)
            
        except UnicodeDecodeError:
             print(f"   ❌ [LỖI ENCODING] File {os.path.basename(file_path)} bị lỗi font chữ. Hãy mở CSV, Save As lại dưới dạng UTF-8.")
             
except oracledb.Error as e:
    print(f"❌ LỖI KẾT NỐI: {e}")
except Exception as e:
    print(f"❌ LỖI HỆ THỐNG: {e}")
finally:
    if 'cursor' in locals(): cursor.close()
    if 'connection' in locals(): connection.close()
    print("🏁 KẾT THÚC QUÁ TRÌNH IMPORT!")