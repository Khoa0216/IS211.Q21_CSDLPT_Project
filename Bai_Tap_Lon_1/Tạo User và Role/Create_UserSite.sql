--------------------------------------------------------
-- GIAI ĐOẠN 1: TẠO SCHEMA OWNERS CHO 3 NODE
-- Lưu ý: Đăng nhập bằng quyền SYS (SYSDBA) để chạy các lệnh này.
--------------------------------------------------------

-- Lệnh này bắt buộc trong Oracle 12c trở lên để tạo user không cần tiền tố C##
ALTER SESSION SET "_ORACLE_SCRIPT"=true;

-- ==========================================
-- 1. CHẠY TẠI MÁY NODE 1 (MIỀN BẮC)
-- ==========================================
CREATE USER SITE_MB IDENTIFIED BY 123456;

-- Cấp quyền kết nối, tạo bảng, và tạo DB Link xuyên máy chủ
GRANT CONNECT, RESOURCE, CREATE DATABASE LINK TO SITE_MB;
GRANT CREATE VIEW, CREATE MATERIALIZED VIEW TO SITE_MB;

-- Cho phép user này dùng không giới hạn dung lượng ổ cứng để chứa 1 triệu dòng
ALTER USER SITE_MB QUOTA UNLIMITED ON USERS;


-- ==========================================
-- 2. CHẠY TẠI MÁY NODE 2 (MIỀN TRUNG)
-- ==========================================
CREATE USER SITE_MT IDENTIFIED BY 123456;
GRANT CONNECT, RESOURCE, CREATE DATABASE LINK TO SITE_MT;
GRANT CREATE VIEW TO SITE_MT;
ALTER USER SITE_MT QUOTA UNLIMITED ON USERS;


-- ==========================================
-- 3. CHẠY TẠI MÁY NODE 3 (MIỀN NAM)
-- ==========================================
CREATE USER SITE_MN IDENTIFIED BY 123456;
GRANT CONNECT, RESOURCE, CREATE DATABASE LINK TO SITE_MN;
GRANT CREATE VIEW TO SITE_MN;
ALTER USER SITE_MN QUOTA UNLIMITED ON USERS;

--------------------------------------------------------
-- SAU KHI CHẠY XONG:
-- Hãy mở file Python import dữ liệu, sửa username thành SITE_MB (hoặc MT/MN)
-- và password thành 123456 rồi bắt đầu Import nhé!
--------------------------------------------------------



--------------------------------------------------------
-- LỆNH XÓA TOÀN BỘ SCHEMA OWNERS CỦA 3 NODE
-- Cảnh báo: Lệnh này sẽ xóa user và TOÀN BỘ dữ liệu, bảng, view... bên trong!
--------------------------------------------------------

-- Bật cờ script cho Oracle 12c+ (Tương tự lúc tạo)
ALTER SESSION SET "_ORACLE_SCRIPT"=true;

-- 1. Xóa user Miền Bắc và toàn bộ dữ liệu bên trong
DROP USER SITE_MB CASCADE;

-- 2. Xóa user Miền Trung và toàn bộ dữ liệu bên trong
DROP USER SITE_MT CASCADE;

-- 3. Xóa user Miền Nam và toàn bộ dữ liệu bên trong
DROP USER SITE_MN CASCADE;

PROMPT ===> ĐÃ XÓA THÀNH CÔNG 3 USER VÀ TOÀN BỘ DỮ LIỆU CỦA HỌ!