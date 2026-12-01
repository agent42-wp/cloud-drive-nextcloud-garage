# Hướng dẫn Sử dụng Dịch vụ Lưu trữ Đám mây Cá nhân (Cloud Drive)

> **Dành cho người dùng cuối** (Sinh viên, Giảng viên và thành viên được cấp tài khoản)
>
> * **Địa chỉ dịch vụ:** `https://drive.minhnguyen-dev.id.vn`
> * **Trang theo dõi trạng thái hệ thống:** `https://status.minhnguyen-dev.id.vn`
> * **Nhóm vận hành:** `2324802010261` & `2324802010354`

---

## 1. Giới thiệu dịch vụ

**Cloud Drive** là dịch vụ lưu trữ đám mây cá nhân chạy trên nền tảng mã nguồn mở **Nextcloud**, cho phép bạn lưu trữ tài liệu học tập, truy cập mọi lúc mọi nơi qua Internet có mã hóa HTTPS, chia sẻ tệp an toàn qua liên kết và đồng bộ tự động giữa máy tính và điện thoại.

### Thông tin hạn mức & Cam kết chất lượng dịch vụ (SLA)

| Nhóm người dùng | Hạn mức dung lượng | Phạm vi sử dụng |
| :--- | :--- | :--- |
| **Nhóm A (`nhom-a`)** | 2 GB / tài khoản | Lưu trữ cá nhân, chia sẻ liên kết, đồng bộ đa thiết bị |
| **Nhóm B (`nhom-b`)** | 1 GB / tài khoản | Lưu trữ cá nhân, chia sẻ liên kết, đồng bộ đa thiết bị |
| **Tài khoản dùng thử (Giảng viên)** | 500 MB | Kiểm thử toàn bộ tính năng người dùng cuối |

* **Độ sẵn sàng cam kết:** $\ge 99{,}5\%$ mỗi tháng (giám sát tự động 24/7 tại `https://status.minhnguyen-dev.id.vn`).
* **Sao lưu bảo vệ dữ liệu:** Dữ liệu được sao lưu tự động hằng ngày sang máy chủ dự phòng vào lúc 02:00 sáng và lưu giữ trong 7 ngày gần nhất.

---

## 2. Đăng nhập lần đầu & Bảo mật tài khoản

### Bước 1: Đăng nhập trên trình duyệt
1. Mở trình duyệt web bất kỳ (Chrome, Firefox, Edge, Safari) trên máy tính hoặc điện thoại.
2. Truy cập địa chỉ **`https://drive.minhnguyen-dev.id.vn`** (kiểm tra biểu tượng ổ khóa HTTPS hợp lệ trên thanh địa chỉ).
3. Nhập **Tên đăng nhập** và **Mật khẩu** do quản trị viên cấp, sau đó bấm **Log in**.

*(Gợi ý cho thành viên 2: Chèn ảnh chụp màn hình đăng nhập tại `https://drive.minhnguyen-dev.id.vn`)*

### Bước 2: Đổi mật khẩu ngay sau lần đăng nhập đầu tiên
1. Bấm vào **biểu tượng ảnh đại diện (Avatar)** ở góc trên cùng bên phải màn hình.
2. Chọn **Personal settings** (Cài đặt cá nhân) → chọn mục **Security** (Bảo mật) ở menu bên trái.
3. Trong phần **Password**, nhập mật khẩu hiện tại và đặt mật khẩu mới (tối thiểu 10 ký tự, gồm chữ hoa, chữ thường, chữ số và ký tự đặc biệt) rồi bấm **Change password**.

### Bước 3: Kiểm tra dung lượng đã sử dụng
Tại giao diện **Files** (Tệp), nhìn xuống góc dưới cùng bên trái màn hình để theo dõi dung lượng đang dùng so với hạn mức được cấp (ví dụ: `125 MB of 2 GB used`). Khi dung lượng đạt giới hạn, hệ thống sẽ tự động chặn tải lên tệp mới cho đến khi bạn giải phóng bộ nhớ.

---

## 3. Quản lý tệp và thư mục cơ bản

Toàn bộ thao tác lưu trữ thực hiện tại thẻ **Files** (biểu tượng thư mục trên thanh công cụ trên cùng):

* **Tải tệp lên hoặc tạo thư mục mới:**
  1. Bấm nút **`+ New`** (dấu cộng ở phía trên danh sách tệp).
  2. Chọn **Upload files** để tải tệp từ máy tính/điện thoại lên, hoặc chọn **New folder** để tạo thư mục sắp xếp tài liệu.
  3. Bạn cũng có thể **kéo và thả (drag & drop)** trực tiếp tệp từ máy tính vào cửa sổ trình duyệt.
* **Xem, tải xuống, đổi tên, di chuyển hoặc xóa tệp:**
  * Bấm trực tiếp vào tệp ảnh, PDF hoặc văn bản để xem nhanh ngay trên trình duyệt.
  * Bấm biểu tượng **ba chấm (`...`)** ở cuối dòng tên tệp để mở menu thao tác: **Download** (Tải xuống), **Rename** (Đổi tên), **Move or copy** (Di chuyển/Sao chép) hoặc **Delete file** (Xóa tệp).

*(Gợi ý cho thành viên 2: Chèn ảnh chụp giao diện quản lý tệp và menu thao tác)*

---

## 4. Chia sẻ tệp và thư mục an toàn

Cloud Drive hỗ trợ hai hình thức chia sẻ: chia sẻ nội bộ cho thành viên khác cùng hệ thống và chia sẻ công khai bằng liên kết cho người bên ngoài.

### Cách tạo liên kết chia sẻ công khai
1. Bấm vào **biểu tượng chia sẻ** (hình mạng lưới kết nối) bên cạnh tệp hoặc thư mục cần chia sẻ.
2. Ở khung bên phải, bấm dấu **`+`** tại mục **Share link** (Liên kết chia sẻ) — hệ thống sẽ tự động tạo đường dẫn và sao chép vào bộ nhớ tạm.
3. Bấm biểu tượng **ba chấm (`...`)** ngay bên cạnh liên kết vừa tạo để tăng cường bảo mật:
   * **Read only / Allow upload and editing:** Chỉ cho phép xem/tải xuống hoặc cho phép chỉnh sửa.
   * **Password protect:** Đặt mật khẩu bắt buộc trước khi người nhận mở được tệp.
   * **Set expiration date:** Đặt ngày tự động hết hạn cho liên kết.
   * **Unshare:** Thu hồi liên kết ngay lập tức khi không còn nhu cầu chia sẻ.

*(Gợi ý cho thành viên 2: Chèn ảnh chụp khung thiết lập liên kết chia sẻ có đặt mật khẩu và hạn dùng)*

---

## 5. Đồng bộ trên máy tính, điện thoại và WebDAV

> **Lưu ý quan trọng:** Mật khẩu chính chỉ dùng để đăng nhập trên **trình duyệt web**. Khi kết nối ứng dụng máy tính, điện thoại hoặc WebDAV, bạn nên tạo **App Password** (mật khẩu ứng dụng riêng) để tăng độ an toàn và dễ dàng thu hồi từng thiết bị khi bị mất máy.

### Bước 1: Tạo App Password (Mật khẩu ứng dụng)
1. Đăng nhập web `https://drive.minhnguyen-dev.id.vn` → bấm vào **Avatar** → **Personal settings** → **Security**.
2. Cuộn xuống mục **Devices & sessions** ở cuối trang.
3. Nhập tên thiết bị vào ô **App name** (ví dụ: `Laptop-CaNhan` hoặc `DienThoai-Android`) rồi bấm **Create new app password**.
4. Lưu lại chuỗi mật khẩu ứng dụng hiển thị một lần duy nhất (hoặc giữ nguyên màn hình để quét mã QR trên điện thoại).

### Bước 2: Kết nối thiết bị

* **Ứng dụng máy tính (Nextcloud Desktop — Windows / macOS / Linux):**
  1. Tải và cài đặt *Nextcloud Desktop Client* từ trang chủ `nextcloud.com/install`.
  2. Mở ứng dụng → bấm **Log in** → nhập địa chỉ máy chủ `https://drive.minhnguyen-dev.id.vn`.
  3. Xác thực trên trình duyệt theo hướng dẫn (hoặc đăng nhập bằng App Password) và chọn thư mục trên máy để đồng bộ tự động.
* **Ứng dụng điện thoại (Android / iOS):**
  1. Tải ứng dụng **Nextcloud** từ Google Play hoặc App Store.
  2. Mở ứng dụng → bấm **Log in** → nhập `https://drive.minhnguyen-dev.id.vn` (hoặc quét mã QR từ mục *Devices & sessions* ở Bước 1).
  3. Bạn có thể bật tính năng **Auto upload** trong cài đặt ứng dụng để tự động sao lưu ảnh chụp từ điện thoại lên đám mây.
* **Kết nối ổ đĩa mạng qua WebDAV (Windows File Explorer / Linux Dolphin / macOS Finder):**
  * **Địa chỉ WebDAV:** `https://drive.minhnguyen-dev.id.vn/remote.php/dav/files/<ten_tai_khoan>/`
  * **Tài khoản / Mật khẩu:** Dùng tên tài khoản của bạn và **App Password** vừa tạo ở Bước 1.

---

## 6. Tự khôi phục tệp xóa nhầm và phiên bản cũ

Bạn có thể tự khôi phục tài liệu mà không cần liên hệ quản trị viên trong hai tình huống sau:

* **Khôi phục tệp vừa xóa nhầm:**
  1. Ở giao diện **Files**, chọn mục **Deleted files** (Tệp đã xóa) ở thanh menu bên trái.
  2. Tìm tệp bị xóa và bấm nút **Restore** để đưa tệp quay lại đúng thư mục ban đầu.
* **Quay về phiên bản trước khi chỉnh sửa:**
  1. Bấm biểu tượng **ba chấm (`...`)** bên cạnh tệp → chọn **Open details** (Mở chi tiết).
  2. Chuyển sang thẻ **Versions** (Phiên bản) ở bảng bên phải, chọn mốc thời gian muốn khôi phục rồi bấm biểu tượng mũi tên quay lại (**Restore this version**).

---

## 7. Kiểm tra trạng thái hệ thống & Xử lý sự cố thường gặp

### Theo dõi tình trạng hoạt động
Khi nghi ngờ dịch vụ chậm hoặc không truy cập được, bạn mở **`https://status.minhnguyen-dev.id.vn`** để xem trạng thái trực tuyến của hai thành phần: **Nextcloud Drive** (tầng ứng dụng) và **Garage S3 Storage** (tầng lưu trữ).

### Các lỗi thường gặp và cách xử lý nhanh

| Tình huống | Nguyên nhân phổ biến | Cách khắc phục |
| :--- | :--- | :--- |
| Báo lỗi **Không đủ dung lượng (Not enough space)** khi tải tệp | Dung lượng sử dụng đã chạm hạn mức hoặc thùng rác đang chiếm chỗ | Vào mục **Deleted files** xóa vĩnh viễn các tệp không cần thiết, hoặc liên hệ quản trị viên xin nâng hạn mức |
| Đăng nhập web báo sai mật khẩu dù copy từ *Security* | Nhầm giữa **App Password** và mật khẩu chính | Dùng mật khẩu chính để đăng nhập trình duyệt; App Password chỉ dùng cho Desktop/Mobile/WebDAV |
| Đăng nhập sai nhiều lần bị chậm hoặc tạm chặn | Cơ chế chống dò mật khẩu (Brute-Force Protection & Fail2ban) kích hoạt | Chờ khoảng 10 phút rồi thử lại đúng mật khẩu, hoặc liên hệ quản trị viên để đặt lại mật khẩu |
| Mở được web nhưng không tải lên/tải xuống được tệp | Tầng lưu trữ đang bảo trì hoặc gặp sự cố tạm thời | Kiểm tra đèn trạng thái **Garage S3 Storage** tại `status.minhnguyen-dev.id.vn` và chờ hệ thống hồi phục |

### Kênh liên hệ hỗ trợ quản trị
* **Email hỗ trợ:** `<dien-email-nhom@example.com>`
* **Thời gian phản hồi:** Trong vòng 30 phút đối với sự cố gián đoạn dịch vụ; trong vòng 24 giờ đối với yêu cầu cấp mới tài khoản hoặc thay đổi hạn mức.