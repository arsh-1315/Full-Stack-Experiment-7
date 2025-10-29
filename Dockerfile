# ---------- STAGE 1: build the react app ----------
FROM node:18-alpine AS builder

WORKDIR /app

# copy package files first (for caching)
COPY package.json package-lock.json* ./ 

# install deps
RUN npm ci --silent

# copy rest of source
COPY . .

# build for production
RUN npm run build

# ---------- STAGE 2: serve with nginx (smaller runtime) ----------
FROM nginx:stable-alpine

# remove default nginx website
RUN rm -rf /usr/share/nginx/html/*

# copy built files from builder
COPY --from=builder /app/build /usr/share/nginx/html

# copy custom nginx config (if provided)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# expose port 80
EXPOSE 80

# healthcheck (optional)
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s \
  CMD wget -qO- --tries=1 --timeout=3 http://localhost/ || exit 1

# start nginx in foreground
CMD ["nginx", "-g", "daemon off;"]
