#!/usr/bin/env bash
set -euo pipefail


SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
ROOT_DIR=$(cd "${SCRIPT_DIR}/.." && pwd)

GEOSERVER_URL=${GEOSERVER_URL:-http://localhost:8080/geoserver}
GEOSERVER_ADMIN_USER=${GEOSERVER_ADMIN_USER:-admin}
GEOSERVER_ADMIN_PASSWORD=${GEOSERVER_ADMIN_PASSWORD:-geoserver}
GEOSERVER_WORKSPACE=${GEOSERVER_WORKSPACE:-gis_test}

POSTGRES_DB=${POSTGRES_DB:-gis}
POSTGRES_USER=${POSTGRES_USER:-gis}
POSTGRES_PASSWORD=${POSTGRES_PASSWORD:-gis}
DB_HOST=${DB_HOST:-db}
DB_PORT=${DB_PORT:-5432}
DB_SCHEMA=${DB_SCHEMA:-public}
DB_TABLE=${DB_TABLE:-regions}
DB_EPSG=${DB_EPSG:-4326}

STYLE_NAME=${STYLE_NAME:-regions}
STYLE_FILE=${STYLE_FILE:-"${ROOT_DIR}/data/styles/regions.sld"}

auth() { echo -n "${GEOSERVER_ADMIN_USER}:${GEOSERVER_ADMIN_PASSWORD}" | base64; }

curl_json() {
  local method=$1; shift
  local url=$1; shift
  curl -sS -f -X "$method" "$url" \
    -H "Authorization: Basic $(auth)" \
    -H 'Content-Type: application/json' "$@"
}

curl_xml() {
  local method=$1; shift
  local url=$1; shift
  curl -sS -f -X "$method" "$url" \
    -H "Authorization: Basic $(auth)" \
    -H 'Content-Type: application/xml' "$@"
}

echo "Creating workspace ${GEOSERVER_WORKSPACE} (idempotent)..."
curl_xml POST "${GEOSERVER_URL}/rest/workspaces" \
  --data "<workspace><name>${GEOSERVER_WORKSPACE}</name></workspace>" || true

echo "Creating or updating PostGIS datastore..."
DATASTORE_JSON=$(cat <<JSON
{
  "dataStore": {
    "name": "${GEOSERVER_WORKSPACE}_store",
    "connectionParameters": {
      "entry": [
        {"@key":"host","$":"${DB_HOST}"},
        {"@key":"port","$":"${DB_PORT}"},
        {"@key":"database","$":"${POSTGRES_DB}"},
        {"@key":"user","$":"${POSTGRES_USER}"},
        {"@key":"passwd","$":"${POSTGRES_PASSWORD}"},
        {"@key":"dbtype","$":"postgis"},
        {"@key":"schema","$":"${DB_SCHEMA}"}
      ]
    }
  }
}
JSON
)

curl_json POST "${GEOSERVER_URL}/rest/workspaces/${GEOSERVER_WORKSPACE}/datastores" --data "${DATASTORE_JSON}" || true

echo "Publishing layer ${DB_TABLE}..."
FEATURETYPE_JSON=$(cat <<JSON
{
  "featureType": {
    "name": "${DB_TABLE}",
    "title": "Regions",
    "srs": "EPSG:${DB_EPSG}"
  }
}
JSON
)
curl_json POST "${GEOSERVER_URL}/rest/workspaces/${GEOSERVER_WORKSPACE}/datastores/${GEOSERVER_WORKSPACE}_store/featuretypes" --data "${FEATURETYPE_JSON}" || true

echo "Uploading style ${STYLE_NAME}..."
curl -sS -f -u "${GEOSERVER_ADMIN_USER}:${GEOSERVER_ADMIN_PASSWORD}" -X POST \
  -H 'Content-Type: application/vnd.ogc.sld+xml' \
  --data-binary @"${STYLE_FILE}" \
  "${GEOSERVER_URL}/rest/styles?name=${STYLE_NAME}" || true

echo "Setting default style on layer..."
curl_xml PUT "${GEOSERVER_URL}/rest/layers/${GEOSERVER_WORKSPACE}:${DB_TABLE}" \
  --data "<layer><enabled>true</enabled><defaultStyle><name>${STYLE_NAME}</name></defaultStyle></layer>" || true

CAPS_URL="${GEOSERVER_URL}/${GEOSERVER_WORKSPACE}/wms?service=WMS&request=GetCapabilities"
echo "Success. WMS GetCapabilities: ${CAPS_URL}"


