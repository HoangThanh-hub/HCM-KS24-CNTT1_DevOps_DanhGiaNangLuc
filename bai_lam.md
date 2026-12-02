# Bài làm DevOps – ShopLite

Họ tên: Trần Hoàng Thanh
Mã sinh viên: N24DTCN077
Lớp: CNTT1
Repository: https://github.com/HoangThanh-hub/HCM-KS24-CNTT1_DevOps_DanhGiaNangLuc

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [X] 4.1.1 Git  - [X] 4.1.2 Nginx  - [X] 4.1.3 PostgreSQL
- [X] 4.2.1 Dockerfile  - [X] 4.2.2 docker-compose  - [X] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | Stack `junior/` không khởi động ổn định; API/gateway có thể chạy trước khi PostgreSQL/API sẵn sàng. | Build context, mạng và cổng chưa đồng bộ; thứ tự `depends_on` mặc định không đợi service khỏe. | Sửa build context, dùng mạng backend chung, thêm healthcheck và `depends_on` với `condition: service_healthy`; expose gateway tại `8090:80`. | `docker compose -f junior/docker-compose.yml config`; `docker compose -f junior/docker-compose.yml up -d --wait`; kiểm tra API health và version qua gateway. |
| 2 | Release build được image nhưng GHCR từ chối push với `403 Forbidden` ở bước lấy token. | GHCR không cấp quyền push cho workflow/token; log chưa xác định được chính xác do package access hay credential propagation. | Đảm bảo workflow có `packages: write`, đăng nhập GHCR bằng `GITHUB_TOKEN`; workflow mới dùng `docker build` và `docker push` CLI thay cho Buildx push. Cần chạy lại để xác nhận. | Chạy release workflow với tag `deploy-*`; xác nhận hai lệnh `docker push` thành công và image xuất hiện trên GHCR. |

### Pipeline phát hành (release.yml)

Workflow chạy khi push tag `deploy-*`, chạy test và build ứng dụng, đăng nhập GHCR rồi publish tag phiên bản và `latest`. Lần chạy `deploy-v2.1.1` build thành công nhưng GHCR trả `403` khi push. Bản dùng Docker CLI đã được đẩy lên `main` tại commit `1bcfb81`; vì workflow chỉ trigger theo tag, bản sửa chưa được chạy xác nhận. Chưa ghi nhận phát hành thành công.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Bắt đầu Pha 2 và sửa các lỗi trong Compose của `junior/`. | Đồng bộ build context, network, cổng; thêm healthcheck để chờ PostgreSQL/API sẵn sàng. | Giữ; cấu hình đã được chỉnh và stack được kiểm tra healthy. |
| 2 | Thêm thông tin phiên bản ứng dụng vào image/API. | Truyền `APP_VERSION` qua build argument và biến môi trường runtime. | Giữ; đã build image thử và xác nhận API trả đúng phiên bản truyền vào. |
| 3 | Hoàn thiện pipeline phát hành image lên GHCR. | Chạy test/build, cấp quyền `packages: write`, đăng nhập GHCR và gắn tag cùng OCI labels. | Giữ; workflow được cập nhật, nhưng lần publish `deploy-v2.1.0` thất bại ở bước push GHCR. |
| 4 | Sửa lỗi publish GHCR `403` và hoàn thành việc đẩy thay đổi. | Thêm cấu hình Buildx; kiểm tra quyền package và xác thực token. | Giữ phần cấu hình, nhưng `deploy-v2.1.1` vẫn lỗi `403`; không xem là đã khắc phục. |
| 5 | Thử cách push khác sau khi Buildx bị từ chối token. | Đăng nhập GHCR rồi dùng Docker CLI để build và push hai tag. | Đã đẩy thay đổi workflow lên `main` (`1bcfb81`); cần chạy release bằng tag mới để xác nhận. |
