FROM python:3.9-slim 
WORKDIR /app 
COPY requirements.txt . 
RUN pip install --no-cache-dir -r requirements.txt 
COPY *.py . 
RUN mkdir -p /app/data 
CMD ["python", "background_parser.py", "--interval", "3600", "--city", "piter"] 
