# ai-job-infra
[![CI](https://github.com/HuynhHHuy/ai-job-infra/actions/workflows/ci.yml/badge.svg)](https://github.com/HuynhHHuy/ai-job-infra/actions/workflows/ci.yml)

Hạ tầng cho **AI Job Platform**: môi trường chạy local bằng Docker Compose, sau này thêm cấu hình deploy.

Các repo liên quan: [ai-job-backend](https://github.com/HuynhHHuy/ai-job-backend), [ai-job-frontend](https://github.com/HuynhHHuy/ai-job-frontend).

## Dịch vụ

| Dịch vụ | Image | Cổng | Dùng cho |
|---|---|---|---|
| PostgreSQL + pgvector | `pgvector/pgvector:pg17` | 5432 | Dữ liệu chính, embedding cho semantic search |
| Redis | `redis:7-alpine` | 6379 | Hàng đợi BullMQ, cache |
| MinIO | `minio/minio` | 9000 (API), 9001 (Console) | Lưu file CV (tương thích S3) |

Extension `vector` được bật tự động lần đầu Postgres khởi tạo, qua `postgres/init/01-extensions.sql`.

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
| `MINIO_ROOT_USER` / `MINIO_ROOT_PASSWORD` | `minioadmin` |
| `MINIO_PORT` / `MINIO_CONSOLE_PORT` | `9000` / `9001` |

Các giá trị mặc định chỉ dùng cho môi trường local.

## Cấu trúc

```
docker-compose.yml
postgres/init/       # script chạy khi Postgres khởi tạo lần đầu
.env.example
```
