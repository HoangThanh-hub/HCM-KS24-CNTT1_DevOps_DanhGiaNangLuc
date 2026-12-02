# Bài làm DevOps – ShopLite

Họ tên: Trần Hoàng Thanh
Mã sinh viên: N24DTCN077
Lớp: CNTT1
Repository:https://github.com/HoangThanh-hub/HCM-KS24-CNTT1_DevOps_DanhGiaNangLuc

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [X] 4.1.1 Git  - [X] 4.1.2 Nginx  - [X] 4.1.3 PostgreSQL
- [X] 4.2.1 Dockerfile  - [X] 4.2.2 docker-compose  - [X] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | Compose không dựng được API vì không tìm thấy Dockerfile. | `build: ./app` được tính từ thư mục `junior/`, không trỏ đến ứng dụng ở `app/`. | Đổi build context thành `../app`. | `docker compose --env-file junior/.env.example -f junior/docker-compose.yml up -d --build` |
| 2 | API không kết nối được PostgreSQL khi khởi động. | DB và API nằm trên hai network khác nhau, API dùng cổng `5433`, và không chờ DB sẵn sàng. | Dùng chung network, cổng nội bộ `5432`, healthcheck `pg_isready` và `depends_on: condition: service_healthy`. | `docker compose --env-file junior/.env.example -f junior/docker-compose.yml ps`; `curl -fsS http://127.0.0.1:8090/actuator/health` |
| 3 | Gateway không truy cập được Nginx qua host port `8090`. | Nginx lắng nghe `80` nhưng mapping container đặt `8080`. | Đổi mapping thành `8090:80` và chờ API healthy. | `curl -fsS http://127.0.0.1:8090/actuator/health` |

### Pipeline phát hành (release.yml): lỗi đã sửa

- Sửa runner thành `ubuntu-latest`; chạy Gradle trong `app/` với Java 17.
- Chạy test trước bước đóng gói/publish; cấp quyền `packages: write` để phát hành lên GHCR.
- Cấu hình tag `deploy-*` và `latest`, gắn tag phát hành vào `APP_VERSION` để `/api/version` khớp tag.

### Lịch sử commit Pha 2

| Commit | Nội dung |
|---|---|
| `610c984` | `Sua loi compose production junior` |
| `4439840` | `Them pipeline phat hanh GHCR` |

### Nhật ký dùng AI

| # | Nội dung yêu cầu/Prompt (tóm tắt) | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Phân tích `junior/docker-compose.yml` để tìm cấu hình làm API không dựng được. | Sửa build context trỏ đến thư mục `app/`. | Giữ sau khi Compose build API thành công. |
| 2 | Kiểm tra vì sao API không liên lạc được PostgreSQL và sửa thứ tự khởi động. | Đồng nhất network/cổng DB; thêm healthcheck và chờ `service_healthy`. | Giữ sau khi stack chạy ổn định với volume mới. |
| 3 | Rà soát gateway Nginx và sửa đường dẫn truy cập từ host. | Map host `8090` đến container port `80` và đợi API healthy. | Giữ sau khi gọi health endpoint qua gateway thành công. |
| 4 | Sửa release workflow để test trước khi publish image theo tag `deploy-*`. | Dùng runner hợp lệ, chạy Gradle tại `app/`, cấp quyền GHCR và gắn tag `latest`. | Giữ cấu hình; chỉ phát hành khi test thành công. |
| 5 | Làm cho `/api/version` trả đúng tag của image được phát hành. | Truyền tag vào Docker build arg `APP_VERSION` và đưa vào runtime environment. | Giữ sau khi endpoint trả đúng tag trong kiểm thử container. |
