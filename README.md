# 🍽️ GrubPlan (Meal Planner & Grocery List)

> A premium, full-stack web application for seamless weekly meal planning, automatic grocery list aggregation, and daily nutrition tracking.

## 🚀 Quick Start (Docker)

To run the entire application stack locally using Docker, execute the following commands in your terminal:

```bash
# Clone the repository (if you haven't already)
# cd meal_planner

# Build and start the containers in detached mode
docker-compose up -d --build
```

Once the containers are successfully running, the application and its services will be available at the following locally mapped ports:

*   **🌐 Frontend (Flutter Web):** `http://localhost:3000`
*   **⚙️ Backend API (Django):** `http://localhost:8000`
*   **🗄️ Database (PostgreSQL):** `localhost:5432`

*Note: Ensure your Docker daemon is running and ports 3000, 8000, and 5432 are not in use by other services.*

## 🏗️ System Architecture

*   **Backend:** Django 5.x, Django REST Framework (DRF), PostgreSQL
*   **Frontend:** Flutter Web, BLoC (State Management), Dio (Networking)
*   **Network:** The frontend container communicates with the backend API exposed on port `8000`. The backend maintains a persistent connection to the isolated PostgreSQL database container (`db`) on its internal network for secure data storage.

## ✨ Core Features

*   **🔐 Secure Authentication:** Full user registration, login, and secure session management.
*   **🍽️ Interactive Meal Planning:** Drag-and-drop weekly meal planner with custom recipe support and week-to-week copying.
*   **🛒 Automated Grocery Lists:** Instantly generates categorized grocery lists from planned meals with manual adjustment capabilities.
*   **📊 Nutrition Tracking:** Calculates real-time daily and weekly macronutrient summaries based on your schedule.
*   **🔍 Recipe Organization:** Robust search, dietary filtering (e.g., vegetarian, gluten-free), and sorting functionality.
*   **🔗 Shareable Plans:** Generate read-only, shareable URLs for weekly meal plans.

## 📚 Documentation Navigation

For deep dives into specific system components, refer to the following documentation:

*   [Link to Backend API Docs](./backend/README.md)
*   [Link to Frontend Architecture Docs](./frontend/README.md)
