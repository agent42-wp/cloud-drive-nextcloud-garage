# Dịch vụ Lưu trữ Đám mây Cá nhân (Nextcloud + Garage S3)

> **Đồ án cuối kỳ môn Điện toán Đám mây**  
> Hệ thống lưu trữ đám mây tách 2 tầng (SaaS trên nền IaaS) vận hành trên hạ tầng ảo hóa **Microsoft Hyper-V**, công bố ra Internet qua **Cloudflare Tunnel**, quản trị bảo mật qua **Tailscale VPN**, bảo vệ bằng **tường lửa 2 lớp** và giám sát tự động với **Uptime Kuma v2 + Telegram**.

---

## 1. Thông tin nhóm & Dịch vụ

- **Thành viên thực hiện:**
  - `2324802010261 - Nguyễn Minh Khôi` – Nhóm trưởng (Hạ tầng ảo hóa, mạng 2 vùng, Garage S3, Nextcloud, sao lưu & giám sát)
  - `2324802010354 - Đặng Hưng Thịnh` – Thành viên (Cấu hình bảo mật, Fail2ban, tài liệu hướng dẫn sử dụng, hậu kiểm & kiểm thử)
- **Dịch vụ công bố:**
  - Ứng dụng lưu trữ đám mây: `https://drive.minhnguyen-dev.id.vn`
  - Trang trạng thái & SLO: `https://status.minhnguyen-dev.id.vn`
- **Mô hình dịch vụ:**
  - Tầng người dùng cuối: **SaaS** (Nextcloud)
  - Tầng lưu trữ đối tượng: **IaaS** (Garage S3)

---

## 2. Kiến trúc hệ thống & Quy hoạch mạng

Hệ thống được tách thành **2 vùng mạng riêng biệt** trên Hyper-V nhằm cô lập tầng ứng dụng và tầng dữ liệu:

```text
[Người dùng Internet]                       [Quản trị viên (Laptop cá nhân)]
         │ HTTPS (:443)                                    │ SSH (:22)
         ▼                                                 ▼
[Cloudflare Edge + Tunnel]                        [Tailscale VPN (ACL)]
         │ Outbound Tunnel                                 │
         ▼                                                 ▼
┌────────────────────────────────────┐    ┌────────────────────────────────────┐
│ Vùng Dịch vụ (vSwitch-Service)     │    │ Vùng Dữ liệu (vSwitch-Data)        │
│ Subnet: 10.10.10.0/24 (GW .1)      │    │ Subnet: 10.10.20.0/24 (GW .1)      │
│                                    │    │                                    │
│ VM: app01-2324802010261            │    │ VM: stor01-2324802010261           │
│ IP tĩnh: 10.10.10.10/24            │    │ IP tĩnh: 10.10.20.20/24            │
│ • cloudflared (Outbound)           │    │ • Garage S3 v2.3.0                 │
│ • Nextcloud + Postgres 16 + Redis  │───►│   - S3 API: 10.10.20.20:3900       │
│   (127.0.0.1:8080)                 │S3  │   - RPC/Admin: 127.0.0.1:3901/3903 │
│ • Uptime Kuma v2 (127.0.0.1:3001)  │    │ • Ổ dữ liệu riêng: /srv/garage     │
│ • UFW + Fail2ban (sshd, nextcloud) │    │ • UFW + Fail2ban (sshd)            │
└────────────────────────────────────┘    └────────────────────────────────────┘
```

### Bảng quy hoạch máy chủ ảo

| Tên VM / Hostname      | Hệ điều hành            | Cấu hình                                          | Vùng mạng & IP tĩnh                  | Vai trò                                                       |
| :--------------------- | :---------------------- | :------------------------------------------------ | :----------------------------------- | :------------------------------------------------------------ |
| `app01-2324802010261`  | Ubuntu Server 26.04 LTS | 2 vCPU, Dynamic RAM 2–4 GB, OS 30 GB              | `vSwitch-Service` (`10.10.10.10/24`) | Chạy Nextcloud, PostgreSQL, Redis, Uptime Kuma, `cloudflared` |
| `stor01-2324802010261` | Ubuntu Server 26.04 LTS | 2 vCPU, Dynamic RAM 1–2 GB, OS 20 GB + Data 70 GB | `vSwitch-Data` (`10.10.20.20/24`)    | Chạy Garage S3 Object Storage, lưu trữ dữ liệu & bản sao DB   |

---

## 3. Cấu trúc kho lưu trữ

```text
.
├── README.md                        # Tài liệu hướng dẫn dựng lại toàn bộ hệ thống
├── .gitignore                       # Chặn tệp .env, khóa SSH, dữ liệu và bản sao lưu
├── hyperv/
│   └── setup-network-acl.ps1        # Script tạo 2 vSwitch, NetNat /16 và Extended Port ACL
├── stor01/
│   ├── compose.yaml                 # Docker Compose triển khai Garage S3 v2.3.0
│   ├── garage.toml.example          # Tệp cấu hình mẫu Garage (đã ẩn rpc_secret & metrics_token)
│   ├── ufw-rules.sh                 # Luật tường lửa lớp 2 (UFW) cho stor01
│   └── fail2ban-jail.local          # Cấu hình Fail2ban bảo vệ SSH
├── app01/
│   ├── compose.yaml                 # Docker Compose triển khai Nextcloud + Postgres + Redis
│   ├── .env.example                 # Biến môi trường mẫu (không chứa mật khẩu thật)
│   ├── ufw-rules.sh                 # Luật tường lửa lớp 2 (UFW) cho app01
│   ├── ssh-01-hardening.conf        # Cấu hình khóa cứng SSH (chỉ khóa, cấm root)
│   └── fail2ban/
│       ├── jail.local               # Cấu hình Fail2ban cho sshd & nextcloud
│       └── nextcloud.conf           # Bộ lọc regex đọc log đăng nhập thất bại Nextcloud
├── monitoring/
│   └── compose.yaml                 # Docker Compose triển khai Uptime Kuma v2
├── scripts/
│   └── backup-daily.sh              # Script sao lưu tự động 2 chiều hằng ngày
└── docs/
    ├── HuongDanSuDung.md            # Hướng dẫn sử dụng cho người dùng cuối (2–4 trang)
    └── Postmortem.md                # Bản hậu kiểm diễn tập sự cố mất tầng lưu trữ
```

> **Lưu ý bảo mật:** Kho lưu trữ này **không chứa bất kỳ mật khẩu, khóa bí mật, token hay tệp `.env` thật nào**. Khi triển khai mới, người dùng tạo tệp cấu hình thật từ các tệp `.example` và điền thông tin bí mật riêng.

---

## 4. Yêu cầu chuẩn bị

- **Máy chủ vật lý / Laptop:** Hỗ trợ ảo hóa (Intel VT-x / AMD-V), RAM tối thiểu 8 GB (khuyến nghị 16 GB), ổ cứng trống tối thiểu 100 GB, cài đặt **Microsoft Hyper-V**.
- **Tên miền & DNS:** 1 tên miền `.id.vn` (ví dụ `minhnguyen-dev.id.vn`) đã trỏ Nameserver sang **Cloudflare**.
- **Tài khoản dịch vụ hỗ trợ (miễn phí):**
  - **Cloudflare:** Dùng cho DNS và Cloudflare Tunnel (`cloudflared`).
  - **Tailscale:** Dùng cho mạng quản trị VPN nội bộ (ACL phân quyền `group:admin`).
  - **Telegram Bot:** Tạo qua `@BotFather` để nhận cảnh báo từ Uptime Kuma.

---

## 5. Hướng dẫn dựng lại hệ thống từ đầu

### Bước 1: Dựng hạ tầng mạng 2 vùng & Tường lửa Lớp 1 trên Hyper-V

Mở **PowerShell (Run as Administrator)** trên máy chủ Hyper-V (`hyperv-core`):

1. Tạo 2 Internal Virtual Switch (`vSwitch-Service`, `vSwitch-Data`), gán Gateway, bật định tuyến và tạo `NetNat` supernet `10.10.0.0/16`:
   ```powershell
   .\hyperv\setup-network-acl.ps1
   ```
2. Tạo 2 máy ảo Ubuntu Server 26.04 LTS (Generation 2) gắn tên `app01-2324802010261` (nối vào `vSwitch-Service`) và `stor01-2324802010261` (nối vào `vSwitch-Data`, gắn thêm 1 ổ đĩa VHDX riêng cho dữ liệu Garage).
3. Cấu hình IP tĩnh trong `/etc/netplan/50-cloud-init.yaml` trên từng VM (`10.10.10.10/24` gw `10.10.10.1` cho `app01`; `10.10.20.20/24` gw `10.10.20.1` cho `stor01`), sau đó chạy `sudo netplan apply`.
4. Cài đặt **Docker Engine**, **Docker Compose** và **Tailscale** trên cả 2 VM, đưa cả 2 máy vào Tailnet với tag tương ứng (`tag:app` và `tag:storage`).
5. Tạo tài khoản `sudo` riêng cho từng thành viên kèm khóa SSH Ed25519 và áp dụng **Hyper-V Extended Port ACL** (đã có trong `hyperv/setup-network-acl.ps1`) để chỉ cho phép `10.10.10.10` gọi TCP cổng `3900` của `stor01`.

---

### Bước 2: Triển khai tầng lưu trữ Garage S3 trên `stor01`

1. Định dạng ổ đĩa dữ liệu `/dev/sdb` sang `ext4`, cấu hình `/etc/fstab` và mount vào `/srv/garage/{meta,data}`.
2. Chuẩn bị cấu hình từ tệp mẫu:
   ```bash
   mkdir -p ~/garage && cd ~/garage
   cp /path/to/repo/stor01/compose.yaml .
   cp /path/to/repo/stor01/garage.toml.example garage.toml
   ```
3. Sinh `rpc_secret` (`openssl rand -hex 32`) và `metrics_token`, điền vào `garage.toml`, đảm bảo cấu hình bind đúng địa chỉ nội bộ:
   - `rpc_bind_addr = "127.0.0.1:3901"`
   - `api_bind_addr = "10.10.20.20:3900"`
   - `admin_bind_addr = "127.0.0.1:3903"`
4. Khóa quyền tệp cấu hình và khởi chạy Garage:
   ```bash
   chmod 600 garage.toml
   docker compose up -d
   ```
5. Gán layout lưu trữ, tạo bucket `nextcloud` (kèm quota) và tạo khóa truy cập `nextcloud-key` (ghi lại `Key ID` và `Secret key` để điền ở Bước 3):
   ```bash
   docker exec -it garage /garage status
   docker exec -it garage /garage layout assign -z dc1 -c 65G <NODE_ID>
   docker exec -it garage /garage layout apply --version 1
   docker exec -it garage /garage bucket create nextcloud
   docker exec -it garage /garage key create nextcloud-key
   docker exec -it garage /garage bucket allow --read --write --owner nextcloud --key nextcloud-key
   ```

---

### Bước 3: Triển khai Nextcloud + PostgreSQL + Redis trên `app01`

1. Chuẩn bị thư mục và tệp `.env`:
   ```bash
   mkdir -p ~/nextcloud && cd ~/nextcloud
   cp /path/to/repo/app01/compose.yaml .
   cp /path/to/repo/app01/.env.example .env
   nano .env   # Điền DB_PASS, NC_ADMIN_PASS, S3_HOST=10.10.20.20, S3_KEY, S3_SECRET
   chmod 600 .env
   ```
2. Khởi chạy hệ thống:
   ```bash
   docker compose up -d
   ```
3. Cấu hình tên miền công khai, proxy Cloudflare và mức ghi log cho Fail2ban:
   ```bash
   docker compose exec -u www-data app php occ config:system:set trusted_domains 1 --value="drive.minhnguyen-dev.id.vn"
   docker compose exec -u www-data app php occ config:system:set overwrite.cli.url --value="https://drive.minhnguyen-dev.id.vn"
   docker compose exec -u www-data app php occ config:system:set overwriteprotocol --value="https"
   docker compose exec -u www-data app php occ config:system:set overwritehost --value="drive.minhnguyen-dev.id.vn"
   docker compose exec -u www-data app php occ config:system:set loglevel --value=2 --type=integer
   docker compose exec -u www-data app php occ config:system:set trusted_proxies 0 --value="127.0.0.1"
   docker compose exec -u www-data app php occ config:system:set trusted_proxies 1 --value="172.16.0.0/12"
   docker compose exec -u www-data app php occ config:system:set forwarded_for_headers 0 --value="HTTP_CF_CONNECTING_IP"
   ```
4. Tạo tối thiểu 10 tài khoản người dùng kèm hạn mức dung lượng, 1 tài khoản dùng thử cho giảng viên và bật 2FA (`twofactor_totp`) cho nhóm `admin`.

---

### Bước 4: Công bố dịch vụ qua Cloudflare Tunnel & Dựng Uptime Kuma v2

1. **Dựng Uptime Kuma v2** trên `app01`:
   ```bash
   mkdir -p ~/monitoring && cd ~/monitoring
   cp /path/to/repo/monitoring/compose.yaml .
   docker compose up -d
   ```
2. **Cài đặt `cloudflared` trên `app01`:** Vào Cloudflare Dashboard → **Networking → Tunnels → Create a tunnel**, chạy lệnh cài đặt kèm token trên `app01`.
3. **Khai báo 2 Routes (Published application):**
   - `drive.minhnguyen-dev.id.vn` → `http://127.0.0.1:8080`
   - `status.minhnguyen-dev.id.vn` → `http://127.0.0.1:3001`
4. **Cấu hình giám sát & cảnh báo:** Truy cập `https://status.minhnguyen-dev.id.vn`, kết nối Telegram Bot trong **Settings → Notifications**, tạo 2 monitor:
   - `Nextcloud Drive`: `HTTP(s) - Keyword` trỏ `https://drive.minhnguyen-dev.id.vn/status.php`, keyword `"installed":true`.
   - `Garage S3 Storage`: `TCP Port` trỏ `10.10.20.20:3900`.
   - Tạo **Status Page** công khai kèm mô tả SLO và đặt làm **Entry Page**.

---

### Bước 5: Tường lửa Lớp 2 (UFW) & Cứng hóa bảo mật

Thực hiện trên cả 2 VM:

1. **Áp dụng UFW:**
   - Trên `app01`: chạy `sudo bash app01/ufw-rules.sh` (chặn mặc định chiều vào, chỉ mở `22/tcp` trên giao diện `tailscale0`).
   - Trên `stor01`: chạy `sudo bash stor01/ufw-rules.sh` (chặn mặc định chiều vào, chỉ mở `22/tcp` trên `tailscale0` và `3900/tcp` từ `10.10.10.10`).
2. **Tự động cập nhật bản vá bảo mật:**
   ```bash
   sudo apt update && sudo apt install -y unattended-upgrades fail2ban
   sudo dpkg-reconfigure -plow unattended-upgrades
   ```
3. **Khóa cứng SSH:** Chép `app01/ssh-01-hardening.conf` vào `/etc/ssh/sshd_config.d/01-hardening.conf` trên cả 2 máy, kiểm tra bằng `sudo sshd -t` rồi chạy `sudo systemctl restart ssh`.
4. **Kích hoạt Fail2ban:**
   - Trên `app01`: chép `app01/fail2ban/nextcloud.conf` vào `/etc/fail2ban/filter.d/` và `app01/fail2ban/jail.local` vào `/etc/fail2ban/`, sau đó chạy `sudo systemctl enable --now fail2ban`.
   - Trên `stor01`: chép `stor01/fail2ban-jail.local` vào `/etc/fail2ban/jail.local` rồi bật dịch vụ `fail2ban`.

---

### Bước 6: Sao lưu tự động hằng ngày & Kiểm chứng khôi phục

1. Tạo cặp khóa SSH không mật khẩu `~/.ssh/id_ed25519_backup` trên `app01`, thêm khóa công khai vào `~/.ssh/authorized_keys` trên `stor01` và mở rule Tailscale ACL cho phép `tag:app` → `tag:storage:22`.
2. Cài đặt script sao lưu trên `app01`:
   ```bash
   mkdir -p ~/scripts
   cp /path/to/repo/scripts/backup-daily.sh ~/scripts/
   chmod 700 ~/scripts/backup-daily.sh
   ```
3. Đặt lịch chạy tự động trong `crontab -e` trên `app01`:
   ```cron
   */5 * * * * cd /home/ubuntu/nextcloud && docker compose exec -T -u www-data app php -f /var/www/html/cron.php
   0 2 * * * /home/ubuntu/scripts/backup-daily.sh >> /home/ubuntu/scripts/backup.log 2>&1
   ```
4. **Kiểm chứng khôi phục:** Kéo tệp `nextcloud_db.sql.gz` mới nhất từ `stor01:/srv/backups/app01/` về `app01`, nạp vào cơ sở dữ liệu tạm `nextcloud_restore_test` và truy vấn `SELECT uid, displayname FROM oc_users;` để xác nhận dữ liệu toàn vẹn.

---

## 6. Kiểm thử & Xác minh hệ thống

- **Truy cập từ Internet (không bật VPN):** Mở `https://drive.minhnguyen-dev.id.vn` và `https://status.minhnguyen-dev.id.vn` qua mạng 4G để kiểm tra chứng chỉ HTTPS và chức năng tải tệp/chia sẻ.
- **Quét cổng từ bên ngoài:**
  ```bash
  nmap -Pn -sV -p 22,80,443,3900,8080,2220,2230 drive.minhnguyen-dev.id.vn
  ```
  _(Các cổng `22`, `3900`, `2220`, `2230` đều ở trạng thái `filtered`; chỉ cổng HTTP/HTTPS của Cloudflare Proxy mở.)_
- **Diễn tập sự cố:** Tắt tạm container Garage trên `stor01` (`docker compose stop`), xác nhận Uptime Kuma chuyển trạng thái đỏ và gửi cảnh báo về Telegram trong vòng 60–90 giây, sau đó bật lại (`docker compose start`) và kiểm tra hồi phục. Chi tiết xem tại `docs/Postmortem.md`.

---

## 7. Cam kết SLO & Tài liệu tham khảo

- **SLO vận hành:** Độ sẵn sàng $\ge 99{,}5\%$/tháng; thời gian phản hồi web trung bình $< 500\text{ ms}$; phát hiện sự cố $\le 2\text{ phút}$ (MTTD); RPO sao lưu tối đa 24 giờ.
- **Tài liệu tham khảo:**
  - Nextcloud Administration Manual – https://docs.nextcloud.com
  - Garage S3 Documentation – https://garagehq.deuxfleurs.fr/documentation/
  - Cloudflare Tunnel Documentation – https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/
  - Tailscale ACL Documentation – https://tailscale.com/kb/1018/acls
  - Uptime Kuma Documentation – https://github.com/louislam/uptime-kuma
