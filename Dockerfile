FROM node:26.13.1
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY server.js ./
COPY public/ ./public/
EXPOSE 3000
CMD ["npm", "start"]
