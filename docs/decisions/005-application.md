# 005: The application

Status: accepted

What: a small FastAPI app with PostgreSQL. Five actions: health, ready, products, create order, list orders. Settings and passwords come from environment variables.

Why: FastAPI gives an interactive docs page, which helps teaching. Each request opens a new database connection, so the app recovers by itself after a database failover. The load balancer will use /health; /ready is for people, because a database failover must not mark every app copy unhealthy.

Trade-offs: no connection pool yet (a later improvement). The first version ran on one server with its own database to show the single point of failure; it was terminated after recording.