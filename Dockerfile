FROM python:3.12.8-slim

WORKDIR /app

COPY . .

RUN pip install -r app/requirements.txt

EXPOSE 5000

CMD ["python", "app/main.py"]
