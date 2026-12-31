# DevOps Technical Test — Flask Application

## 1. Project Description

This project demonstrates the containerization and deployment preparation of a Flask application using Docker, Docker Compose, PostgreSQL, Nginx, and GitHub Actions.

The application provides two endpoints:

- `/health`: checks application availability.
- `/visits`: inserts a new visit into PostgreSQL and returns the total number of visits.

## 2. Architecture

The project contains three services:

- **Flask + Gunicorn:** runs the Python application.
- **PostgreSQL:** stores visit data using persistent Docker volume storage.
- **Nginx:** acts as a reverse proxy and exposes the application on port 80.

## 3. Prerequisites

- Docker Desktop
- Docker Compose
- Git Bash (for running the backup script)

## 4. Configuration

Before starting the application, create a `.env` file at the project root.

Copy the example configuration:

```bash
cp .env.example .env

Configure the following variables:

- `POSTGRES_DB`: database name.
- `POSTGRES_USER`: database username.
- `POSTGRES_PASSWORD`: database password.

Do not commit `.env` or expose its credentials.

## 5. Launch the Application

Build and start the three services:

```bash
docker compose up -d --build
```

Check the running services and their health:

```bash
docker compose ps
```

View application logs:

```bash
docker compose logs app
```

The application is accessible through Nginx at:

`http://localhost`

## 6. Test the Application

### Health check

```bash
curl http://localhost/health
```

Expected response:

```json
{"status":"ok"}
```

### Visit counter

```bash
curl http://localhost/visits
```

Each request inserts a new visit into PostgreSQL and returns the updated visit count.

## 7. Verification and Validation

### Database persistence

The PostgreSQL database uses a named Docker volume called `postgres_data`.

To verify persistence:

1. Send a request to `/visits` and note the returned count.
2. Stop the services without deleting the volume:

```bash
docker compose down
```

3. Start the services again:

```bash
docker compose up -d
```

4. Send another request:

```bash
curl http://localhost/visits
```

The returned count should increase by one, confirming that previous database records were preserved.

**Important:** Do not use `docker compose down -v` for this test because it deletes the persistent volume.

### Backup retention

Run the backup script:

```bash
bash backup.sh
```

Check the number of backup files:

```bash
ls -1 backups/backup_*.sql.gz | wc -l
```

To test the retention policy, generate enough backups to exceed seven:

```bash
for i in {1..8}; do
    bash backup.sh
    sleep 1
done
```

Check the number again:

```bash
ls -1 backups/backup_*.sql.gz | wc -l
```

The expected result is `7`.

The script retains the seven most recent compressed backups and deletes older ones.

## 8. Database Backup

Run the backup script using Bash:

```bash
bash backup.sh
```

The script:

- Uses `pg_dump` inside the PostgreSQL container.
- Compresses the database export using `gzip`.
- Includes the date and time in the filename.
- Retains the seven most recent backup files.

Backups are stored in the local `backups/` directory.

## 9. Stop the Application

Stop and remove the containers and network:

```bash
docker compose down
```

The PostgreSQL data remains stored in the persistent Docker volume.

To remove the containers and database volume:

```bash
docker compose down -v
```

**Warning:** The `-v` option deletes the persistent database data.

## 10. CI/CD Pipeline

GitHub Actions automatically executes three jobs:

1. **Lint:** checks Python code using Flake8.
2. **Build:** builds the Docker image.
3. **Publish:** publishes the Docker image to GitHub Container Registry (GHCR) on pushes to the main or master branch.

The pipeline was successfully executed, and all three jobs completed successfully.

## 11. Production Monitoring

In production, I would monitor:

1. **Application availability:** check the `/health` endpoint.
2. **CPU and memory:** monitor container resource consumption.
3. **Database health:** monitor PostgreSQL availability and connection errors.
4. **Application logs:** detect errors and unexpected behavior.
5. **Backup status:** verify successful backups and their ability to be restored.