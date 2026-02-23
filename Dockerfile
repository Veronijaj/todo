# Используем Node.js 20 (Prisma требует >=20)
FROM node:20-alpine

# Создаем пользователя (без root)
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Рабочая директория
WORKDIR /app

RUN apk add --no-cache openssl

# Копируем package.json
COPY package*.json ./

# Устанавливаем зависимости
RUN npm install

# Копируем проект
COPY . .

# Генерируем Prisma client
RUN npx prisma generate

# Собираем Next.js standalone build
RUN npm run build

# Меняем владельца файлов
RUN chown -R appuser:appgroup /app

# Переключаемся на пользователя
USER appuser

# Переходим в standalone директорию

# Открываем порт
EXPOSE 3000

# Запускаем сервер
CMD sh -c "npx prisma db push && node .next/standalone/server.js"
