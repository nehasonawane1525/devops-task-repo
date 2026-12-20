FROM python:3.12.8-slim as build

#set work directory
WORKDIR /app

COPY . .

RUN pip install --upgrade pip && pip install --no-cache-dir --default-timeout=60 -r app/requirements.txt 

FROM python:3.12.8-slim AS runtime

#set work directory
WORKDIR /app

# Copy installed Python packages
COPY --from=build /usr/local /usr/local

COPY --from=build /app .

# create and set non-root USER
RUN groupadd --gid 1001 appuser && \
    useradd --uid 1001 --gid appuser --no-create-home --shell /usr/sbin/nologin appuser

RUN chown -R appuser:appuser /app/app

USER appuser

EXPOSE 5000

# Healthcheck
HEALTHCHECK CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health', timeout=5)" || exit 1

CMD ["python", "app/main.py"]
