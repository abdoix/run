#!/bin/bash
set -e

# Create databases and roles
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE ROLE admin WITH PASSWORD 'pW@ZpDctSzc5w@ii1' SUPERUSER CREATEDB CREATEROLE INHERIT LOGIN;
    CREATE DATABASE ir_system WITH OWNER admin;
    CREATE DATABASE ir_clients WITH OWNER admin;
EOSQL

# Import database schemas
psql -U admin -d ir_system -a -f /usr/gm/install/ir_system.sql || echo "Failed to import ir_system.sql"
psql -U admin -d ir_clients -a -f /usr/gm/install/ir_clients.sql || echo "Failed to import ir_clients.sql"