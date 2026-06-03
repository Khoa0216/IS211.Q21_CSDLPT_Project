# Đồ án Môn học: Cơ sở Dữ Liệu Phân Tán
**Mã môn học:** IS211.Q21  
**Đề tài:** Xây dựng Cơ sở Dữ liệu Phân tán cho Hệ thống Rạp chiếu phim (Cinema Booking System)

---

## 📝 Giới thiệu dự án
Dự án này là minh chứng thực tế cho việc áp dụng các kỹ thuật thiết kế, triển khai và tối ưu hóa cơ sở dữ liệu trong môi trường phân tán. Hệ thống được thiết kế mô phỏng cho một chuỗi rạp chiếu phim quy mô quốc gia, với dữ liệu được phân mảnh (fragmentation) và định vị (allocation) theo 3 cụm chi nhánh: **Miền Bắc (MB), Miền Trung (MT), và Miền Nam (MN)**.

Đồ án được chia thành 2 giai đoạn chính (Bài Tập Lớn 1 & 2):
1. **Bài Tập Lớn 1 (Oracle RDBMS):** Thiết kế CSDL phân tán trên hệ quản trị CSDL quan hệ (Oracle). Thực hiện thiết kế cơ sở dữ liệu phân tán phân mảnh, tạo trigger, phân quyền bảo mật (User/Role), giả lập dữ liệu (Data Simulation), kiểm tra mức độ cô lập (Isolation Test), thực hiện Query phân tán và Tối ưu hóa Truy vấn.
2. **Bài Tập Lớn 2 (NoSQL):** Nghiên cứu và triển khai cơ chế phân tán trên hệ quản trị CSDL NoSQL (SurrealDB), kết hợp với mã nguồn Python để quản lý các Node phân tán.

---

## 👥 Thành viên thực hiện - Nhóm 03
| STT | Họ và Tên | Mã số Sinh viên |

| 1 | Phạm Nhật Khoa | 23520753 |

| 2 | Cam Hồng Mạnh | 23520914 |

| 3 | Đinh Nhật Luân | 23520894 |

---

## 📁 Cấu trúc thư mục dự án

### 🗄️ Bài Tập Lớn 1 (Oracle RDBMS)
- **`Thiết kế database/`**: Chứa các script SQL thiết kế lược đồ toàn cục (`Global.sql`), thực tế và các script cấp phát cho từng site phân tán (`Site_MB.sql`, `Site_MN.sql`, `Site_MT.sql`).
- **`Tạo dữ liệu/`**: Bộ công cụ Python (Jupyter Notebook, Pandas) dùng để cào dữ liệu (`crawldata.ipynb`), giả lập và sinh dữ liệu tự động cho hàng loạt bảng (Vé, Lịch chiếu, Phim, Khách hàng,...) trải dài qua 3 miền.
- **`Tạo User và Role/`**: Các script cấp quyền và phân quyền truy cập cục bộ/toàn cục cho các Site.
- **`Trigger/` & `Isolation test/` & `Queries/`**: Các kịch bản truy vấn, trigger xử lý logic phân tán và kiểm thử đồng thời (Concurrency control).
- **`Tối ưu hóa/`**: Chứa lược đồ phân mảnh và định vị.

### 🍃 Bài Tập Lớn 2 (NoSQL)
- **`Node_MB.surql` / `Node_MN.surql`**: Các script cấu hình/truy vấn cho các Node NoSQL theo từng khu vực.
- **`distributed_node_mb.py` / `distributed_node_mn.py`**: Mã nguồn Python đóng vai trò giao tiếp và điều phối dữ liệu giữa các node NoSQL phân tán.
- **`Requirement 1/`**: Tài liệu nghiên cứu lý thuyết về phân loại và lịch sử NoSQL.

### 📄 Tài liệu & Báo cáo
- **`Báo cáo/`**: Thư mục chứa báo cáo chi tiết `.docx` và `.pdf` cho từng giai đoạn.
- **`YeuCauDoAn/`**: Các file PDF chứa yêu cầu đề tài gốc từ giảng viên.
- Danh sách link video demo chi tiết nằm trong các file `Link_Video_Demo.txt` và `LINK VIDEO YOUTUBE.docx`.

---

## 🛠 Công nghệ & Công cụ sử dụng
- **Hệ quản trị CSDL Quan hệ:** Oracle Database
- **Hệ quản trị CSDL NoSQL:** SurrealDB (hoặc hệ NoSQL tương ứng sử dụng `.surql`)
- **Ngôn ngữ lập trình:** Python (Pandas cho Data Simulation, xử lý kết nối Node)
- **Ngôn ngữ truy vấn:** SQL, SurQL

---

## 🚀 Hướng dẫn triển khai (Deployment)
1. **Oracle Database (BTL1):**
   - Chạy file `BTL1_CINEMA_Global.sql` trên server master.
   - Thiết lập Database Links giữa các Site.
   - Chạy các script `Site_MB.sql`, `Site_MN.sql`, `Site_MT.sql` tại các server phân mảnh tương ứng.
   - Chạy script Python `Import_Data.py` để đẩy hàng loạt dữ liệu `.csv` vào các node.
2. **NoSQL (BTL2):**
   - Khởi động các instance NoSQL độc lập cho từng Node.
   - Thực thi các file `.surql` để khởi tạo schema.
   - Chạy `distributed_node_mb.py` và `distributed_node_mn.py` để kiểm thử cơ chế liên kết.
