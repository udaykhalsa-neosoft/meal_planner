# Phase 1: Django Backend Execution Plan

## Pre-Flight Check
Read `00_master_kpi_manifest.md` and `06_technical_prd.md`. Do not begin coding until you understand the exact schema and the `{'success', 'message', 'data'}` response rule.

## Execution Steps (One file at a time)
1.  **Setup & Config:** Generate `settings.py` (DRF, CORS, JWT, PostgreSQL setup, Pillow config).
2.  **Models:** Generate `models.py` matching the PRD exactly. Do not add timestamps unless necessary.
3.  **Auth & Middleware:** Generate custom JWT authentication class and user registration/login `APIView`s.
4.  **Serializers:** Generate DRF serializers. Ensure robust validation.
5.  **Core APIViews:** Generate views for Recipe CRUD, Search, and Sorting.
6.  **Business Logic Views:** Generate the complex `APIView`s for Meal Plan Copying, Shareable URL fetching, and Grocery List Aggregation.
7.  **URLs:** Generate `urls.py` linking all views.
8.  **Tests:** Generate `tests.py` focusing strictly on the math and aggregation KPIs.