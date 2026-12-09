FROM nginx:1.27-alpine

ARG BUILD_SHA=unknown

LABEL maintainer="Damilola Amusan"

# Copy the custom NGINX configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy the reference website
COPY index.html cheet.css cheet.js commands.js /usr/share/nginx/html/

# Inject the build identifier
RUN sed -i "s/BUILD_SHA_PLACEHOLDER/${BUILD_SHA}/g" /usr/share/nginx/html/index.html \
    && mkdir -p /var/cache/nginx/client_temp \
    && touch /var/run/nginx.pid \
    && chown -R nginx:nginx /usr/share/nginx/html /var/cache/nginx \
    && chown nginx:nginx /var/run/nginx.pid   

# Run NGINX without root privileges
USER nginx

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
