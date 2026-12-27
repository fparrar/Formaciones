FROM python:3.12-slim
WORKDIR /srv/web
COPY index.html .
USER 65534:65534
EXPOSE 8000
CMD ["python", "-m", "http.server", "8000", "--bind", "0.0.0.0"]
