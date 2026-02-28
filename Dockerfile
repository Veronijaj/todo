FROM node:20-alpine

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

RUN apk add --no-cache openssl

COPY package*.json ./

RUN npm install

COPY . .

RUN npx prisma generate

RUN npm run build

RUN chown -R appuser:appgroup /app

USER appuser

EXPOSE 3000

CMD sh -c "npx prisma db push && node .next/standalone/server.js"
