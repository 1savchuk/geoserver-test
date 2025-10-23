#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
ROOT_DIR=$(cd "${SCRIPT_DIR}/.." && pwd)

# Config (env with defaults)
POSTGRES_USER=${POSTGRES_USER:-gis}
POSTGRES_PASSWORD=${POSTGRES_PASSWORD:-gis}
POSTGRES_DB=${POSTGRES_DB:-gis}
DB_HOST=${DB_HOST:-db}
DB_PORT=${DB_PORT:-5432}
DB_SCHEMA=${DB_SCHEMA:-public}
DB_TABLE=${DB_TABLE:-regions}
DB_EPSG=${DB_EPSG:-4326}

GEOJSON_PATH=${GEOJSON_PATH:-"${ROOT_DIR}/data/regions.geojson"}

echo "Seeding PostGIS at ${DB_HOST}:${DB_PORT}/${POSTGRES_DB} table ${DB_SCHEMA}.${DB_TABLE} from ${GEOJSON_PATH}..."

DOCKER_NETWORK=${DOCKER_NETWORK:-test_gis_network}

docker run --rm \
  --network ${DOCKER_NETWORK} \
  -v "${GEOJSON_PATH}:/data/regions.geojson:ro" \
  ghcr.io/osgeo/gdal:ubuntu-small-latest \
  bash -lc "ogr2ogr -f PostgreSQL \"PG:host=${DB_HOST} port=${DB_PORT} dbname=${POSTGRES_DB} user=${POSTGRES_USER} password=${POSTGRES_PASSWORD}\" /data/regions.geojson -nln ${DB_SCHEMA}.${DB_TABLE} -nlt PROMOTE_TO_MULTI -lco GEOMETRY_NAME=geom -lco FID=id -lco precision=NO -t_srs EPSG:${DB_EPSG} -s_srs EPSG:${DB_EPSG} -overwrite"

# Ensure SRID and index
docker run --rm \
  --network ${DOCKER_NETWORK} \
  -e PGPASSWORD="${POSTGRES_PASSWORD}" \
  postgres:14-alpine \
  psql -h ${DB_HOST} -U ${POSTGRES_USER} -d ${POSTGRES_DB} -v ON_ERROR_STOP=1 -c "
    ALTER TABLE ${DB_SCHEMA}.${DB_TABLE} ALTER COLUMN geom TYPE geometry(MultiPolygon, ${DB_EPSG}) USING ST_SetSRID(ST_Multi(geom), ${DB_EPSG});
    DO \$\$ BEGIN
      IF NOT EXISTS (
        SELECT 1 FROM pg_indexes WHERE schemaname='${DB_SCHEMA}' AND indexname='${DB_TABLE}_geom_gist'
      ) THEN
        EXECUTE 'CREATE INDEX ${DB_TABLE}_geom_gist ON ${DB_SCHEMA}.${DB_TABLE} USING GIST (geom)';
      END IF;
    END \$\$;
  "

echo "Seed complete. Row count:"
docker run --rm \
  --network ${DOCKER_NETWORK} \
  -e PGPASSWORD="${POSTGRES_PASSWORD}" \
  postgres:14-alpine \
  psql -h ${DB_HOST} -U ${POSTGRES_USER} -d ${POSTGRES_DB} -t -c "SELECT COUNT(*) FROM ${DB_SCHEMA}.${DB_TABLE};"


