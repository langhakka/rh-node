FROM ghcr.io/langhakka/ms-node:latest
COPY entrypoint-quick.sh /app/entrypoint-quick.sh
RUN chmod 755 /app/entrypoint-quick.sh
ENV UUID=b4a8ed64-d1d9-42e9-a96f-f511c92e2b36 PORT=8080 ARGO_PORT=8001
EXPOSE 8080
CMD ["/app/entrypoint-quick.sh"]
