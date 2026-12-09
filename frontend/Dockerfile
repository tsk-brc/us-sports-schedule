# syntax=docker/dockerfile:1

# CIと同じNode.jsの版にそろえる。上げるときはCIのnode-versionも変える
FROM docker.io/library/node:26-slim

WORKDIR /repo/frontend

COPY package.json package-lock.json ./
RUN npm ci

# 既定ではlocalhostでしか待ち受けず、コンテナの外のブラウザからつながらない
CMD ["npm", "run", "dev", "--", "--hostname", "0.0.0.0", "--port", "6004"]
