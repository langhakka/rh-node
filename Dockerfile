FROM ghcr.io/langhakka/ms-node:latest
COPY entrypoint-quick.sh /entrypoint-quick.sh
RUN chmod 755 /entrypoint-quick.sh && mkdir -p /opt && mv /app /opt/app && ln -s /tmp/app /app
WORKDIR /
ENV UUID=a47c2e91-6b3d-4f8a-9c15-3e7d0b92f641 PORT=8080 ARGO_PORT=8001 NAME=HS-1 HOME=/tmp
EXPOSE 8080
CMD ["/entrypoint-quick.sh"]
