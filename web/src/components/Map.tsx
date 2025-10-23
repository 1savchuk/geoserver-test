import React, { useEffect, useRef, useState } from 'react';
import { Map as OLMap, View } from 'ol';
import TileLayer from 'ol/layer/Tile';
import ImageLayer from 'ol/layer/Image';
import OSM from 'ol/source/OSM';
import ImageWMS from 'ol/source/ImageWMS';
import { fromLonLat } from 'ol/proj';
import { transformExtent } from 'ol/proj';
import 'ol/ol.css';
import { ApiService, type LayerInfo } from '../services/api';
import { styles } from './Map.styles';

interface MapProps {
  width?: string;
  height?: string;
}

const Map: React.FC<MapProps> = ({ width = '100%', height = '500px' }) => {
  const mapRef = useRef<HTMLDivElement>(null);
  const mapInstanceRef = useRef<OLMap | null>(null);
  const [layerInfo, setLayerInfo] = useState<LayerInfo | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    // Fetch layer information from API
    const fetchLayerInfo = async () => {
      try {
        const info = await ApiService.getLayers();
        setLayerInfo(info);
        setError(null);
      } catch (err) {
        console.warn(
          'Failed to fetch layer info from API, using defaults:',
          err
        );
        // Fallback to default configuration
        setLayerInfo({
          name: 'regions',
          title: 'Regions',
          srs: 'EPSG:4326',
          bbox: [-8.14, 45.23, 40.13, 60.83],
          wms: {
            url: 'http://localhost:8080/geoserver/gis_test/wms',
            layer: 'gis_test:regions',
          },
        });
        setError('Using default configuration');
      } finally {
        setIsLoading(false);
      }
    };

    fetchLayerInfo();
  }, []);

  useEffect(() => {
    if (!mapRef.current || !layerInfo) return;

    // Base OSM layer
    const osmLayer = new TileLayer({
      source: new OSM(),
    });

    // WMS layer from GeoServer using API data
    const wmsLayer = new ImageLayer({
      source: new ImageWMS({
        url: layerInfo.wms.url,
        params: {
          LAYERS: layerInfo.wms.layer,
          FORMAT: 'image/png',
          TRANSPARENT: true,
        },
        serverType: 'geoserver',
        crossOrigin: 'anonymous',
      }),
    });

    // Calculate center from bbox
    const [minX, minY, maxX, maxY] = layerInfo.bbox;
    const centerLon = (minX + maxX) / 2;
    const centerLat = (minY + maxY) / 2;

    // Transform bbox to map projection for fitting
    const extent = transformExtent(layerInfo.bbox, 'EPSG:4326', 'EPSG:3857');

    // Create map
    const map = new OLMap({
      target: mapRef.current,
      layers: [osmLayer, wmsLayer],
      view: new View({
        center: fromLonLat([centerLon, centerLat]),
        zoom: 6,
      }),
    });

    // Fit to layer extent
    map.getView().fit(extent, { padding: [20, 20, 20, 20] });

    mapInstanceRef.current = map;

    // Cleanup function
    return () => {
      if (mapInstanceRef.current) {
        mapInstanceRef.current.setTarget(undefined);
        mapInstanceRef.current = null;
      }
    };
  }, [layerInfo]);

  if (isLoading) {
    return (
      <div style={styles.loadingContainer(width, height)}>
        <div>Loading map...</div>
      </div>
    );
  }

  return (
    <div style={{ width, ...styles.container }}>
      {error && (
        <div style={styles.errorBanner}>
          ⚠️ {error}
        </div>
      )}
      {layerInfo && (
        <div style={styles.layerInfo}>
          <strong>{layerInfo.title}</strong>
          <br />
          Layer: {layerInfo.wms.layer}
          <br />
          SRS: {layerInfo.srs}
        </div>
      )}
      <div ref={mapRef} style={styles.mapContainer(height)} />
    </div>
  );
};

export default Map;
