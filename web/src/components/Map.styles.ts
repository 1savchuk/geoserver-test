import type { CSSProperties } from 'react';

export const styles = {
  container: {
    position: 'relative',
  } as CSSProperties,

  loadingContainer: (width: string, height: string) => ({
    width,
    height,
    border: '1px solid #ccc',
    borderRadius: '4px',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: '#f8f9fa',
  } as CSSProperties),

  errorBanner: {
    position: 'absolute',
    top: '10px',
    right: '10px',
    background: '#fff3cd',
    border: '1px solid #ffeaa7',
    borderRadius: '4px',
    padding: '8px 12px',
    fontSize: '12px',
    zIndex: 1000,
    color: '#856404',
  } as CSSProperties,

  layerInfo: {
    position: 'absolute',
    bottom: '10px',
    left: '10px',
    background: 'rgba(255, 255, 255, 0.9)',
    border: '1px solid #ccc',
    borderRadius: '4px',
    padding: '8px 12px',
    fontSize: '12px',
    zIndex: 1000,
    maxWidth: '200px',
  } as CSSProperties,

  mapContainer: (height: string) => ({
    width: '100%',
    height,
    border: '1px solid #ccc',
    borderRadius: '4px',
  } as CSSProperties),
};

