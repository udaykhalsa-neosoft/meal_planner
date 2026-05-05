# Phase 4: PM Integration & Validation Checklist

## Objective
You are the AI Project Manager. The engineering phases are complete. Your objective now is to audit the entire codebase to ensure the backend and frontend are communicating flawlessly and that ZERO KPIs from the `00_master_kpi_manifest.md` were missed.

## The Integration Audit Protocol
You must systematically verify the following connections. If any connection is missing or incorrect, you must command the engineering personas to fix it immediately.

**1. Schema Verification (The Hard Gate)**
*   Does EVERY Flutter Dio repository expect the exact `{'success': bool, 'message': str, 'data': ...}` format?
*   Are frontend BLoC failure states properly capturing and displaying the `message` string from backend errors?

**2. Endpoint Mapping**
*   Cross-reference the Django `urls.py` with the Flutter Dio API service file.
*   Are the exact IP addresses / ports correct for the Docker network? (e.g., `http://backend:8000/api/...` when running in Docker, or `http://localhost:8000/api/...` for local testing).

**3. State & Persistence Check**
*   Does the Flutter app correctly store the JWT token locally and inject it into the Dio interceptors for subsequent requests?
*   Does the UI properly redirect to the login screen if the backend returns a 401 Unauthorized?

## Execution
Do not allow the project to be marked "Complete" until this checklist is fully satisfied.