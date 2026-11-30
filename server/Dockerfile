FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY prisma.config.ts ./
COPY prisma ./prisma
RUN npx prisma generate
COPY . .
EXPOSE 3000
CMD ["npx", "tsx", "watch", "src/server.ts"]
