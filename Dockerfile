FROM node:24-alpine
RUN apk upgrade --no-cache && apk add --no-cache tzdata
RUN npm install --global npm@12

USER node
WORKDIR /home/node

COPY --chown=node:node package*.json ./
RUN npm ci
ADD --chown=node:node . .

RUN mkdir -p /home/node/data
VOLUME /home/node/data

ENV HTTPS_PORT=443
ENV SUMA_SECRETS=/home/node/data/.secrets/
ENV SUMA_BACKUP=/home/node/data/backup/
ENV SUMA_DB=/home/node/data/SUMA.db
ENV SUMA_KEYFILE=server.key
ENV SUMA_CERTFILE=server.crt
ENV CRON_EVAL="0 0 10,22 * * *"
ENV CRON_BACKUP="0 0 23 * * *"

HEALTHCHECK --interval=60m --timeout=5s --start-period=15s --retries=3 \
  CMD node -e "require('https').get({hostname:'localhost',port:443,path:'/api/health',rejectUnauthorized:false}, (r) => {r.statusCode === 200 ? process.exit(0) : process.exit(1)})"

CMD [ "node", "server.js" ]