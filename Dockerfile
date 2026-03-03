FROM nginx:1.27-alpine

# 安裝 curl 供 shell 使用
RUN apk add --no-cache curl

# 移除預設站台設定，避免干擾自訂反向代理
RUN rm -f /etc/nginx/conf.d/default.conf

# 建立 templates 目錄，用來存放待 envsubst 的 Nginx 設定
RUN mkdir -p /etc/nginx/templates

# 複製 Nginx 設定樣板到容器內
COPY nginx.conf /etc/nginx/templates/nginx.conf
COPY conf.d/app.conf /etc/nginx/templates/app.conf.template
COPY conf.d/api.conf /etc/nginx/templates/api.conf.template

# 複製啟動腳本，負責由環境變數產生實際的設定檔
COPY docker-entrypoint.sh /docker-entrypoint.sh

RUN chmod +x /docker-entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/docker-entrypoint.sh"]
