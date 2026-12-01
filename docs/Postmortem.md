# Bản Hậu kiểm Sự cố (Incident Postmortem)

## 1. Thông tin tổng quan sự cố

| Hạng mục                           | Chi tiết                                                                                                                      |
| :--------------------------------- | :---------------------------------------------------------------------------------------------------------------------------- |
| **Mã sự cố**                       | `INC-2026-1201-01`                                                                                                            |
| **Tiêu đề sự cố**                  | Gián đoạn tầng lưu trữ đối tượng Garage S3 trên máy dữ liệu `stor01-2324802010261`                                            |
| **Loại sự cố**                     | Diễn tập sự cố có kiểm soát (Chaos / Failure Drill)                                                                           |
| **Ngày thực hiện**                 | `01/12/2026` _(cập nhật lại nếu diễn tập ngày khác)_                                                                          |
| **Mức độ nghiêm trọng**            | **SEV-1 (Nghiêm trọng)** — Gián đoạn chức năng đọc/ghi tệp cốt lõi của dịch vụ                                                |
| **Dịch vụ bị ảnh hưởng**           | Tầng lưu trữ Garage S3 (`10.10.20.20:3900`), chức năng tải lên/tải xuống/xem tệp của Nextcloud (`drive.minhnguyen-dev.id.vn`) |
| **Thời gian phát hiện (MTTD)**     | `[20:32:55]`                                                                                                                  |
| **Thời gian khắc phục (MTTR)**     | `[20:33:50]`                                                                                                                  |
| **Thành viên xử lý & lập báo cáo** | `2324802010261` (Vận hành hạ tầng) & `2324802010354` (Giám sát & tổng hợp hậu kiểm)                                           |

---

## 2. Tóm tắt điều hành (Executive Summary)

Vào lúc `[20:32:00]` ngày `01/12/2026`, nhóm tiến hành diễn tập tình huống mất đột ngột tầng lưu trữ dữ liệu bằng cách dừng dịch vụ container **Garage S3** trên máy ảo `stor01-2324802010261` thuộc vùng dữ liệu (`10.10.20.0/24`). Sự cố khiến toàn bộ thao tác đọc, ghi và tải tệp trên `https://drive.minhnguyen-dev.id.vn` bị gián đoạn, trong khi giao diện web và xác thực đăng nhập của Nextcloud trên `app01-2324802010261` vẫn hoạt động bình thường.

Hệ thống giám sát **Uptime Kuma v2** đã phát hiện cổng TCP `10.10.20.20:3900` ngừng phản hồi trong khoảng `[~1 phút]`, tự động chuyển trạng thái **Garage S3 Storage** sang màu đỏ (**Down**) trên trang công khai `https://status.minhnguyen-dev.id.vn` và gửi cảnh báo tức thời qua **Telegram Bot** đến nhóm quản trị. Quản trị viên đã kết nối SSH qua mạng riêng **Tailscale VPN** vào `stor01-2324802010261`, xác định container bị dừng và khởi động lại dịch vụ thành công. Toàn bộ dữ liệu người dùng được bảo toàn nguyên vẹn, không xảy ra mất mát dữ liệu.

---

## 3. Tác động đến hệ thống và người dùng

- **Phạm vi ảnh hưởng:** 100% tài khoản người dùng (gồm 10+ tài khoản thường và tài khoản dùng thử của giảng viên) không thể tải tệp lên, tải tệp xuống hoặc xem trước nội dung tệp trong khoảng thời gian gián đoạn (`[X phút Y giây]`).
- **Hành vi từng tầng kiến trúc:**
  - **Tầng Ứng dụng (`app01-2324802010261`):** Nextcloud, PostgreSQL, Redis, `cloudflared` và Uptime Kuma vẫn hoạt động ổn định; điểm kiểm tra `https://drive.minhnguyen-dev.id.vn/status.php` tiếp tục trả về `HTTP 200` (`"installed":true`). Tuy nhiên, khi người dùng bấm mở hoặc tải tệp, Nextcloud ghi nhận lỗi kết nối tới S3 endpoint `10.10.20.20:3900` và hiển thị thông báo lỗi trên trình duyệt.
  - **Tầng Lưu trữ (`stor01-2324802010261`):** Cổng `10.10.20.20:3900` đóng hoàn toàn do container `garage` ngừng chạy.
- **Tổn thất dữ liệu:** **0 byte.** Dữ liệu lưu bền vững trên ổ đĩa ảo VHDX riêng (`/srv/garage`) và có bản sao lưu chéo máy hằng ngày giữa `app01` và `stor01`.

---

## 4. Dòng thời gian sự cố (Incident Timeline)

> _Lưu ý: Thành viên 2 cập nhật lại các mốc `[HH:MM:SS]` khớp chính xác với đồng hồ trên video demo khi diễn tập thực tế._

| Mốc thời gian (`+07`) | Sự kiện / Hành động thực hiện                                                                            | Kết quả quan sát                                                                                                                                                   |
| :-------------------- | :------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `[20:32:10]` _(T0)_   | Bắt đầu diễn tập: chạy `docker compose stop` trong thư mục `~/garage` trên `stor01-2324802010261`.       | Container Garage dừng hoạt động; cổng `10.10.20.20:3900` ngừng lắng nghe.                                                                                          |
| `[20:32:25]`          | Thử tải lên và mở tệp trên `https://drive.minhnguyen-dev.id.vn` từ tài khoản người dùng.                 | Giao diện web vẫn mở được nhưng thao tác tải lên/tải xuống tệp báo lỗi hệ thống.                                                                                   |
| `[20:32:55]` _(T1)_   | Uptime Kuma hoàn tất chu kỳ kiểm tra và xác nhận thất bại sau lần thử lại (retry).                       | Monitor **Garage S3 Storage (stor01)** chuyển đỏ (**Down**) trên `status.minhnguyen-dev.id.vn`; **Telegram Bot** bắn tin nhắn cảnh báo `[Down]` tới nhóm quản trị. |
| `[20:33:20]` _(T2)_   | Quản trị viên nhận cảnh báo, mở kết nối SSH qua Tailscale (`100.84.154.117`) vào `stor01-2324802010261`. | Kiểm tra bằng `docker compose ps` và `docker compose logs --tail 30` xác nhận container `garage` ở trạng thái `Exited`.                                            |
| `[20:33:50]` _(T3)_   | Tiến hành khôi phục dịch vụ bằng lệnh `docker compose start` trong `~/garage`.                           | Container `garage` chuyển trạng thái `Up`; kiểm tra `ss -tlnp` xác nhận cổng `10.10.20.20:3900` lắng nghe trở lại.                                                 |
| `[20:34:40]` _(T4)_   | Kiểm tra xác minh trên giám sát và phía người dùng cuối.                                                 | Uptime Kuma chuyển xanh (**Up**), Telegram nhận thông báo `[Up]`; tải lên và mở tệp trên `drive.minhnguyen-dev.id.vn` hoạt động bình thường trở lại.               |

---

## 5. Phân tích nguyên nhân gốc (Root Cause Analysis)

Áp dụng phương pháp **5 Whys** để xác định nguyên nhân gốc về mặt kiến trúc:

1. **Vì sao người dùng không tải lên/tải xuống được tệp trên Nextcloud?**
   Vì Nextcloud không kết nối được tới tầng lưu trữ đối tượng S3 tại `10.10.20.20:3900`.
2. **Vì sao kết nối tới `10.10.20.20:3900` bị từ chối?**
   Vì dịch vụ container `garage` trên máy ảo `stor01-2324802010261` đã dừng hoạt động (do kịch bản diễn tập `docker compose stop`).
3. **Vì sao khi một container dừng mà toàn bộ dịch vụ đọc/ghi tệp bị ảnh hưởng ngay lập tức?**
   Vì tầng lưu trữ hiện tại chỉ triển khai trên **một nút dữ liệu duy nhất (Single Point of Failure – SPOF)** không có nút dự phòng tự động chuyển đổi (failover).
4. **Vì sao tầng ứng dụng (`status.php`) vẫn báo xanh khi người dùng đã gặp lỗi tải tệp?**
   Vì tệp `status.php` của Nextcloud chỉ kiểm tra trạng thái sống của máy chủ PHP/Web và kết nối cơ sở dữ liệu PostgreSQL, không thực hiện kiểm tra đọc/ghi đối tượng S3 ở mỗi chu kỳ ping.

**Kết luận nguyên nhân gốc:** Tầng lưu trữ Garage S3 đang vận hành ở mô hình đơn nút (`1-node`) trên một máy chủ ảo hóa vật lý duy nhất, chưa có tính sẵn sàng cao (High Availability) ở lớp lưu trữ.

---

## 6. Đánh giá phản ứng sự cố

### Những điểm đã hoạt động tốt

- **Phát hiện sự cố nhanh, đạt SLO:** Nhờ tách riêng monitor **TCP Port** cho `10.10.20.20:3900`, Uptime Kuma phát hiện chính xác lỗi tầng dữ liệu và gửi cảnh báo Telegram trong thời gian $\le 2\text{ phút}$ dù cổng web Nextcloud vẫn trả về `HTTP 200`.
- **Khoanh vùng lỗi tức thì nhờ kiến trúc 2 tầng:** Khi nhận cảnh báo đỏ riêng cho mục **Garage S3 Storage**, quản trị viên biết ngay sự cố nằm ở `stor01` mà không mất thời gian dò lỗi trên `app01` hay Cloudflare Tunnel.
- **Kênh quản trị độc lập luôn thông suốt:** Tailscale VPN tách biệt hoàn toàn với luồng ứng dụng người dùng, cho phép quản trị viên SSH an toàn vào `stor01` xử lý ngay cả khi dịch vụ gặp sự cố.
- **Toàn vẹn dữ liệu:** Tách ổ đĩa VHDX riêng cho Garage và duy trì cơ chế sao lưu chéo máy hằng ngày đảm bảo không phát sinh hỏng tệp khi dừng đột ngột.

### Những điểm cần cải thiện

- Tầng lưu trữ vẫn tồn tại điểm lỗi đơn (**Single Point of Failure**), chưa thể tự duy trì hoạt động khi một máy chủ lưu trữ hỏng phần cứng.
- Monitor `Nextcloud Drive` hiện chỉ kiểm tra `status.php`, chưa phản ánh đầy đủ trải nghiệm tải tệp đầu-cuối (end-to-end) của người dùng.

---

## 7. Kế hoạch hành động phòng ngừa (Action Items)

| STT | Hành động khắc phục & Phòng ngừa                                                                                                                                                     |  Mức ưu tiên   | Người phụ trách | Trạng thái               |
| :-: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------: | :-------------- | :----------------------- |
|  1  | Đảm bảo cấu hình `restart: unless-stopped` cho toàn bộ container (`garage`, `app`, `db`, `redis`, `uptime-kuma`) để tự khởi động lại khi tiến trình gặp lỗi ngoài ý muốn             |      Cao       | `2324802010261` | Đã hoàn thành            |
|  2  | Duy trì giám sát độc lập cả tầng ứng dụng (`drive.`) và tầng dữ liệu (`10.10.20.20:3900`) kèm cảnh báo Telegram với chu kỳ retry 20 giây                                             |      Cao       | `2324802010261` | Đã hoàn thành            |
|  3  | Kiểm thử định kỳ quy trình khôi phục dữ liệu từ bản sao lưu chéo máy (`backup-daily.sh`) mỗi tháng 1 lần và cập nhật sổ tay ứng cứu sự cố                                            |   Trung bình   | `2324802010354` | Đã kiểm chứng lần 1      |
|  4  | Nghiên cứu mở rộng cụm Garage S3 lên mô hình **3 nút lưu trữ** (replication factor $= 3$) đặt trên các máy chủ vật lý tách biệt để loại bỏ SPOF trong giai đoạn phát triển tiếp theo | Thấp (Dài hạn) | Cả nhóm         | Đề xuất hướng phát triển |
