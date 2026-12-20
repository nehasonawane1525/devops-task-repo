FROM python:3.12.8-slim 

WORKDIR /app

COPY . .

RUN pip install --no-cache-dir -r app/requirements.txt 


# create and set non-root USER
RUN addgroup -g 1001 appuser && \
    adduser -S -u 1001 -G appuser appuser
RUN chown -R appuser:appuser /usr/src/app && chmod 755 /usr/src/app

USER appuser

EXPOSE 5000

# Healthcheck
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
CMD curl -f http://localhost:5000/ || exit 1

CMD ["python", "app/main.py"]
