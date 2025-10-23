// API service for communicating with FastAPI backend

export interface LayerInfo {
  name: string;
  title: string;
  srs: string;
  bbox: [number, number, number, number];
  wms: {
    url: string;
    layer: string;
  };
}

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL;

export class ApiService {
  static async getLayers(): Promise<LayerInfo> {
    try {
      const response = await fetch(`${API_BASE_URL}/layers`);
      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
      }
      return await response.json();
    } catch (error) {
      console.error('Error fetching layers:', error);
      throw error;
    }
  }

  static async checkHealth(): Promise<boolean> {
    try {
      const response = await fetch(`${API_BASE_URL}/layers`);
      return response.ok;
    } catch (error) {
      console.error('API health check failed:', error);
      return false;
    }
  }
}
