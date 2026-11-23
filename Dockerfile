FROM python:3.12-slim AS build
WORKDIR /site
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY mkdocs.yml .
COPY docs ./docs
COPY overrides ./overrides
ENV NO_MKDOCS_2_WARNING=1
RUN mkdocs build --strict -d /out

# Static site served by nginx on :8000 (same port as the old mkdocs serve)
FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /out /usr/share/nginx/html
EXPOSE 8000
