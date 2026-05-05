# Phase 3: Docker & Deployment

## Execution Steps
1.  **Backend Dockerfile:** Create a Python 3.13 image, install requirements, run migrations, and start gunicorn/uvicorn.
2.  **Frontend Dockerfile:** Create a Flutter Web build image, compile to web, and serve using Nginx.
3.  **Docker Compose:** Generate `docker-compose.yml`.
    *   Service: `db` (Postgres with persisted volumes).
    *   Service: `backend` (Django, port 8000).
    *   Service: `frontend` (Flutter web, port 3000).
4.  **Documentation:** Generate `README.md` with explicit `docker-compose up` instructions and a table of API endpoints.