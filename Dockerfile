FROM node:22-slim
RUN apt-get update && apt-get install -y openssl ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY c*.b64 ./
RUN cat c*.b64 | base64 -d > solid-demo.tgz && tar xzf solid-demo.tgz && rm solid-demo.tgz c*.b64
RUN npm ci --no-audit --no-fund
RUN cd apps/api && npx prisma generate
ENV NEXT_PUBLIC_API_URL=/api
RUN cd apps/web && npm run build
RUN chmod +x start.sh
EXPOSE 3000
CMD ["/app/start.sh"]
