FROM ghcr.io/langhakka/ms-node:latest
COPY entrypoint-quick.sh /app/entrypoint-quick.sh
RUN chmod 755 /app/entrypoint-quick.sh
ENV UUID=a47c2e91-6b3d-4f8a-9c15-3e7d0b92f641 PORT=8080 ARGO_PORT=8001 NAME=HS-1
EXPOSE 8080
CMD ["/app/entrypoint-quick.sh"]
