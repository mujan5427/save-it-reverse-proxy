#!/usr/bin/env sh
set -eu

echo "Starting Nginx reverse proxy with env:"
echo "  FRONTEND_UPSTREAM=${FRONTEND_UPSTREAM:-"(not set)"}"
echo "  BACKEND_UPSTREAM=${BACKEND_UPSTREAM:-"(not set)"}"

# 正式環境必須設定，未設定則直接失敗
if [ -z "${FRONTEND_UPSTREAM}" ] || [ -z "${BACKEND_UPSTREAM}" ]; then
  echo "ERROR: FRONTEND_UPSTREAM and BACKEND_UPSTREAM must be set." >&2
  exit 1
fi

# 使用 envsubst 將樣板轉換成真正的 Nginx 設定檔
envsubst '$FRONTEND_UPSTREAM $BACKEND_UPSTREAM' \
  < /etc/nginx/templates/app.conf.template \
  > /etc/nginx/conf.d/app.conf

envsubst '$FRONTEND_UPSTREAM $BACKEND_UPSTREAM' \
  < /etc/nginx/templates/api.conf.template \
  > /etc/nginx/conf.d/api.conf

# 主設定目前不需要 envsubst，直接複製
cp /etc/nginx/templates/nginx.conf /etc/nginx/nginx.conf

echo "Rendered Nginx configs:"
ls -l /etc/nginx/conf.d

exec nginx -g 'daemon off;'

