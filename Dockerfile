FROM node:18.17.1-alpine

WORKDIR /app 

COPY package*.json ./ 

RUN npm install 

COPY . . 

RUN npm run build 

ENV NODE_ENV=production 

EXPOSE 3000 

WORKDIR /app/.next/standalone 

CMD ["node", "server.js"]