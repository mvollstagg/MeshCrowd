FROM node:22-slim

WORKDIR /app

# Install production dependencies only
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force

# Copy only what the web app + server need
COPY server ./server
COPY web ./web
COPY lang ./lang
COPY docker-entrypoint.sh ./docker-entrypoint.sh

RUN chmod +x ./docker-entrypoint.sh

ENV NODE_ENV=production \
    DISMESH_DATA_DIR=/app/data \
    MESHCROWD_NO_CONSOLE=1

VOLUME ["/app/data"]
EXPOSE 8080

ENTRYPOINT ["./docker-entrypoint.sh"]
CMD ["npm", "start"]
