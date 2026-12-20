FROM python:3.12.8-slim 

WORKDIR /app

COPY . .

RUN pip install --no-cache-dir -r app/requirements.txt 


# create and set non-root USER
RUN groupadd --gid 1001 appuser && \
    useradd --uid 1001 --gid appuser --no-create-home --shell /usr/sbin/nologin appuser

USER appuser

EXPOSE 5000

# Healthcheck
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
CMD curl -f http://localhost:5000/ || exit 1

CMD ["python", "app/main.py"]
