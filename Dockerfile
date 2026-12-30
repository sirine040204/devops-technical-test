#Use a lightweight Python image
FROM python:3.12-slim

#Configure Python
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

#Set the working directory inside the container
WORKDIR /app

#Copy dependencies first
COPY requirements.txt .

#Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

#Create a non-root user
RUN useradd --create-home appuser

#Copy the Flask application
COPY app/app.py ./app.py

#Run as a non-root user
USER appuser

#Document the application port
EXPOSE 5000

#Start the application with Gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app:app"]