#!/usr/bin/env bash
# Tạo hoặc cập nhật bộ label chung cho 3 repo (S0-05). Chạy lại nhiều lần được.
# Cần gh đã đăng nhập với quyền repo. Không xoá label có sẵn.
set -euo pipefail

OWNER="${OWNER:-HuynhHHuy}"
REPOS=(ai-job-backend ai-job-frontend ai-job-infra)

# name|color|description
LABELS=(
  "feat|a2eeef|Tính năng mới"
  "fix|d73a4a|Sửa lỗi"
  "docs|0075ca|Tài liệu"
  "chore|cfd3d7|Cấu hình, CI, phụ thuộc, dọn dẹp"
  "test|bfd4f2|Chỉ thêm hoặc sửa test"
  "prio: must|b60205|Must: bắt buộc cho MVP"
  "prio: should|fbca04|Should: bỏ được nếu trễ"
  "prio: could|0e8a16|Could: làm nếu dư thời gian"
  "epic: AUTH|5319e7|Tài khoản và phân quyền"
  "epic: JOB|5319e7|Công ty và tin tuyển dụng"
  "epic: CV|5319e7|Quản lý CV"
  "epic: APP|5319e7|Ứng tuyển"
  "epic: AI|5319e7|Tính năng AI"
  "epic: NOTI|5319e7|Thông báo"
  "epic: ADMIN|5319e7|Quản trị"
  "blocked|000000|Đang chờ việc khác hoặc quyết định"
)

for repo in "${REPOS[@]}"; do
  for entry in "${LABELS[@]}"; do
    IFS='|' read -r name color desc <<<"$entry"
    gh label create "$name" --repo "$OWNER/$repo" --color "$color" --description "$desc" --force
  done
done
