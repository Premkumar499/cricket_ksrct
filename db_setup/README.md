# Database Setup (New System)

Restore the full PostgreSQL schema and data (including the active tournament, teams, venues, matches, standings, and users):

```bash
psql -h localhost -p 5433 -U cricket_user -d cricket -f db_setup/full_db.sql
```
