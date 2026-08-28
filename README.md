# National Geospatial Data Hub — Phase 1 (Scaffold)

## Requirements
- Docker & Docker Compose
- (Optional) Python 3.11 for local dev without Docker

## Run (dev)
1. git clone https://github.com/Sadamalhaj/national-geospatial-data-hub
2. docker compose up --build
3. Backend will be at http://localhost:8000
4. Apply migrations:
   - Exec into db container and run SQL in `000_init_postgis.sql` OR use alembic (coming)
5. Open API docs: http://localhost:8000/docs

## Notes
- DB user: ngdh / ngdh_pass
- PostGIS is enabled.
- Next steps: implement alembic migrations, auth routes, routers for sources/layers.
