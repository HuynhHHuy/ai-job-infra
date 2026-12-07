# AI Job Platform — Infrastructure

[![CI](https://github.com/HuynhHHuy/ai-job-infra/actions/workflows/ci.yml/badge.svg)](https://github.com/HuynhHHuy/ai-job-infra/actions/workflows/ci.yml)

Hạ tầng của **AI Job Platform**, nền tảng tuyển dụng dùng AI để rút ngắn khâu sàng lọc hồ sơ và giúp ứng viên tìm đúng việc. Repo này cung cấp môi trường chạy local bằng Docker Compose, đồng nhất giữa máy phát triển và CI, và (từ S1) cấu hình deploy production lên VPS: `docker-compose.prod.yml`, `Caddyfile`, hướng dẫn ở `docs/deploy.md`.

Tài liệu chung của dự án nằm ở [`ai-job-backend/docs`](https://github.com/HuynhHHuy/ai-job-backend/tree/main/docs).

| Repo | Vai trò |
|---|---|
| [ai-job-backend](https://github.com/HuynhHHuy/ai-job-backend) | API REST, worker xử lý AI, logic nghiệp vụ. **Mô tả đầy đủ vấn đề và giải pháp ở README của repo này** |
| [ai-job-frontend](https://github.com/HuynhHHuy/ai-job-frontend) | Giao diện web |
| **ai-job-infra** | Môi trường chạy local, cấu hình deploy |

## Vai trò của từng dịch vụ trong hệ thống

| Dịch vụ | Image | Cổng | Dùng cho |
|---|---|---|---|
| PostgreSQL + pgvector | `pgvector/pgvector:pg17` | 5432 | Dữ liệu chính; lưu embedding của tin tuyển dụng và CV để tìm việc theo ngữ nghĩa |
| Redis | `redis:7-alpine` | 6379 | Hàng đợi BullMQ cho các tác vụ AI và email; bộ đếm rate limit |
| RustFS | `rustfs/rustfs:1.0.7` | 9000 (S3 API), 9001 (console tại `/rustfs/console/`) | Lưu file CV qua S3 API |

Một số cấu hình đáng chú ý:
- Extension `vector` được bật tự động khi Postgres khởi tạo lần đầu (`postgres/init/01-extensions.sql`).
- Redis chạy với `maxmemory-policy noeviction` (BullMQ yêu cầu, tránh mất job khi đầy bộ nhớ) và bật AOF để giữ hàng đợi qua lần khởi động lại.
- Lưu file dùng RustFS, tương thích S3, nên backend dùng cùng một client cho local và dịch vụ S3 khi triển khai.
- CI dựng toàn bộ stack, chờ healthcheck, kiểm tra extension `vector` và health của RustFS.

## Sử dụng

Yêu cầu: Docker và Docker Compose v2.

```bash
cp .env.example .env      # sửa mật khẩu, cổng nếu cần
docker compose up -d      # bật các dịch vụ
docker compose ps         # xem trạng thái, healthcheck
docker compose logs -f    # xem log
docker compose down       # tắt (giữ dữ liệu)
docker compose down -v    # tắt và xoá toàn bộ dữ liệu
```

Chuỗi kết nối mặc định cho backend:

```
DATABASE_URL=postgresql://aijob:aijob@localhost:5432/aijob
REDIS_URL=redis://localhost:6379
S3_ENDPOINT=http://localhost:9000
```

## Biến môi trường

Xem `.env.example`. File `.env` không được commit.

| Biến | Mặc định |
|---|---|
| `POSTGRES_USER` / `POSTGRES_PASSWORD` / `POSTGRES_DB` | `aijob` |
| `POSTGRES_PORT` | `5432` |
| `REDIS_PORT` | `6379` |
| `RUSTFS_ACCESS_KEY` / `RUSTFS_SECRET_KEY` | `rustfsadmin` |
| `RUSTFS_PORT` / `RUSTFS_CONSOLE_PORT` | `9000` / `9001` |

Các giá trị mặc định chỉ dùng cho môi trường local.

## Cấu trúc

```
docker-compose.yml
postgres/init/       # script chạy khi Postgres khởi tạo lần đầu
.env.example
```
