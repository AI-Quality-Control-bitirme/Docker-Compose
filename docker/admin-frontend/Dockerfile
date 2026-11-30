FROM node:22-alpine AS build

WORKDIR /app

COPY Admin-Frontend/package.json Admin-Frontend/package-lock.json ./
RUN npm ci

COPY Admin-Frontend/ .
RUN npm run build

FROM nginx:1.27-alpine

COPY docker/admin-frontend/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
