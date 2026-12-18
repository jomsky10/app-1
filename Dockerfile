FROM nginx:1.28-alpine@sha256:a8b39bd9cf0f83869a2162827a0caf6137ddf759d50a171451b335cecc87d236

ARG REVISION
COPY VERSION /tmp/app-version
COPY site/index.html /usr/share/nginx/html/index.html
RUN set -eu; \
    version="$(cat /tmp/app-version)"; \
    test -n "$REVISION"; \
    sed -i "s/__VERSION__/$version/g; s/__REVISION__/$REVISION/g" /usr/share/nginx/html/index.html; \
    printf 'version=%s\nrevision=%s\n' "$version" "$REVISION" > /usr/share/nginx/html/version.txt; \
    rm /tmp/app-version
LABEL org.opencontainers.image.source="https://github.com/jomsky10/app-1" \
      org.opencontainers.image.revision="$REVISION"
EXPOSE 80
