import Map from './components/Map';
import './App.css';

function App() {
  return (
    <div className='app'>
      <header className='app-header'>
        <h1>GeoServer WMS Viewer</h1>
        <p>Visualizing regions layer from GeoServer using OpenLayers</p>
      </header>
      <main className='app-main'>
        <Map height='80vh' />
      </main>
    </div>
  );
}

export default App;
