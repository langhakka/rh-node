FROM ghcr.io/langhakka/ms-node:latest
COPY entrypoint-quick.sh /app/entrypoint-quick.sh
RUN chmod 755 /app/entrypoint-quick.sh
ENV UUID=c9a41f72-5b8e-4d3a-a6f1-2e7b90d84c15 PORT=8080 ARGO_PORT=8001 NAME=DZ-1
EXPOSE 8080
CMD ["/app/entrypoint-quick.sh"]
