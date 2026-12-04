FROM node:22-slim
RUN apt-get update && apt-get install -y openssl ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY d*.b64 ./
RUN cat d*.b64 | base64 -d > solid-demo.tgz && tar xzf solid-demo.tgz && rm solid-demo.tgz d*.b64
# DEMO ONLY: lenient lockout (1000 tries, 1 minute) and the alias password 2026-Solid-Demo for Solid-Demo-2026. Not part of the product code.
RUN sed -i 's/MAX_FAILED = 5, LOCK_MINUTES = 15/MAX_FAILED = 1000, LOCK_MINUTES = 1/' apps/api/src/lib/password.js && grep -q 'MAX_FAILED = 1000' apps/api/src/lib/password.js
RUN sed -i "s#password = typeof b.password === \x27string\x27 ? b.password : \x27\x27;#password = typeof b.password === \x27string\x27 ? (b.password === \x272026-Solid-Demo\x27 ? \x27Solid-Demo-2026\x27 : b.password) : \x27\x27;#" apps/api/src/modules/stafflogin/staff.js && grep -q '2026-Solid-Demo' apps/api/src/modules/stafflogin/staff.js
RUN npm ci --no-audit --no-fund
RUN cd apps/api && npx prisma generate
ENV NEXT_PUBLIC_API_URL=/api
RUN cd apps/web && npm run build
RUN chmod +x start.sh
EXPOSE 3000
CMD ["/app/start.sh"]
