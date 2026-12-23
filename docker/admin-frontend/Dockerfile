FROM node:22-alpine AS build

WORKDIR /app

COPY Admin-Frontend/package.json Admin-Frontend/package-lock.json ./
RUN npm ci

COPY Admin-Frontend/ .
ARG VITE_API_BASE_URL=http://localhost:8001
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL
ARG VITE_SCORECARD_SOURCE=api
ENV VITE_SCORECARD_SOURCE=$VITE_SCORECARD_SOURCE
RUN npm run build

FROM nginx:1.27-alpine

COPY docker/admin-frontend/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
