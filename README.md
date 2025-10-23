# GIS Stack with FastAPI, GeoServer and React Frontend

A complete GIS solution with PostgreSQL/PostGIS, GeoServer, FastAPI backend, and React + OpenLayers frontend.

## Quick Start

1. **Make scripts executable:**
   ```bash
   chmod +x scripts/seed.sh
   chmod +x scripts/publish_layer.sh
   ```

2. **Start the stack:**
   ```bash
   docker compose up -d
   ```

3. **Seed PostGIS with sample data:**
   ```bash
   ./scripts/seed.sh
   ```

4. **Publish layer in GeoServer:**
   ```bash
   ./scripts/publish_layer.sh
   ```

5. **Test the API:**
   ```bash
   curl http://localhost:8000/layers
   ```

6. **Start the frontend:**
   ```bash
   cd web/
   npm install
   npm run dev
   ```

## API Endpoints

### GET /layers

Returns information about the published regions layer.

**Response:**
```json
{
  "name": "regions",
  "title": "Regions", 
  "srs": "EPSG:4326",
  "bbox": [-8.14, 45.23, 40.13, 60.83],
  "wms": {
    "url": "http://localhost:8080/geoserver/gis_test/wms",
    "layer": "gis_test:regions"
  }
}
```

## Services

- **Frontend**: http://localhost:5173 (React + OpenLayers map viewer)
- **API**: http://localhost:8000 (FastAPI backend)
- **GeoServer**: http://localhost:8080/geoserver (WMS/WFS services)
- **PostgreSQL**: localhost:5432 (PostGIS database)

## Frontend Features

- Interactive map with pan/zoom controls
- WMS layer visualization from GeoServer
- Dynamic layer configuration from FastAPI
- Automatic extent fitting to data bounds
- Layer information display
- Responsive design for mobile devices

## Data

- **Sample data**: `data/regions.geojson` (EPSG:4326)
- **Style**: `data/styles/regions.sld`

## Prerequisites

- Docker & Docker Compose
- Node.js (v16+) for frontend development
