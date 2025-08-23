#!/bin/bash

# This script manually runs the database migrations
# Run this with: docker-compose exec postgres bash /run-migrations.sh

# Create databases directly
psql -U admin -d postgres -c "CREATE DATABASE ir_system WITH OWNER admin;" || echo "ir_system database already exists or couldn't be created"
psql -U admin -d postgres -c "CREATE DATABASE ir_clients WITH OWNER admin;" || echo "ir_clients database already exists or couldn't be created"

# Import database schemas
psql -U admin -d ir_system -a -f /usr/gm/install/ir_system.sql || echo "Failed to import ir_system.sql"
psql -U admin -d ir_clients -a -f /usr/gm/install/ir_clients.sql || echo "Failed to import ir_clients.sql"

echo "Database migrations completed"