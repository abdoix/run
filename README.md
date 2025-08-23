# iResponse v4 Docker Setup

This repository contains Docker configuration for running iResponse v4 with CentOS 7, PHP 7.0, PostgreSQL 12, and pgAdmin 4.

## Prerequisites

- Docker
- Docker Compose

## Setup Instructions

1. Clone this repository
2. Place your iResponse application files in the `iresponse` directory
3. Run the following command to start all services:

```bash
docker-compose up -d
```

## Accessing Services

- iResponse Application: http://localhost
- pgAdmin 4: http://localhost:5050
  - Email: admin@admin.com
  - Password: admin

## Database Credentials

- Host: postgres
- Port: 5432
- Username: admin
- Password: pW@ZpDctSzc5w@ii1
- Databases: ir_system, ir_clients

## Notes

- The PostgreSQL data is persisted in a Docker volume
- The pgAdmin configuration is persisted in a Docker volume
- To stop all services, run:

```bash
docker-compose down
```

- To rebuild the iResponse container after making changes to the Dockerfile:

```bash
docker-compose build iresponse
docker-compose up -d
```