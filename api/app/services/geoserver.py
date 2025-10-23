import httpx
import xml.etree.ElementTree as ET
from typing import List

from app.config import settings
from app.schemas.layer import LayerInfo, WMSInfo

async def fetch_layer_info() -> LayerInfo:
    workspace = settings.geoserver_workspace
    layer_name = "regions"

    internal_base = str(settings.geoserver_url).rstrip("/")  
    public_base = str(
        (settings.geoserver_public_url or settings.geoserver_url)
    ).rstrip("/") 

    wms_internal = f"{internal_base}/{workspace}/wms"
    caps_url = f"{wms_internal}?service=WMS&request=GetCapabilities&version=1.3.0"

    async with httpx.AsyncClient(timeout=20) as client:
        resp = await client.get(caps_url)
        resp.raise_for_status()
        bbox = _parse_bbox(resp.text, f"{workspace}:{layer_name}")

    wms_public = f"{public_base}/{workspace}/wms"
    return LayerInfo(
        name=layer_name,
        title="Regions",
        srs="EPSG:4326",
        bbox=bbox,
        wms=WMSInfo(url=wms_public, layer=f"{workspace}:{layer_name}"),
    )


def _default_public_url() -> str:
    return "http://localhost:8080/geoserver"


def _parse_bbox(xml_text: str, qualified_layer_name: str) -> List[float]:
    ns = {
        "wms": "http://www.opengis.net/wms",
        "xlink": "http://www.w3.org/1999/xlink",
    }
    root = ET.fromstring(xml_text)

    unqualified = qualified_layer_name.split(":", 1)[-1]

    for layer in root.findall(".//wms:Layer", ns):
        name_el = layer.find("wms:Name", ns)
        if name_el is None:
            continue
        name_text = name_el.text or ""
        if name_text in (qualified_layer_name, unqualified):
            # Prefer EX_GeographicBoundingBox
            ex_geo = layer.find("wms:EX_GeographicBoundingBox", ns)
            if ex_geo is not None:
                west = float(ex_geo.findtext("wms:westBoundLongitude", namespaces=ns))
                south = float(ex_geo.findtext("wms:southBoundLatitude", namespaces=ns))
                east = float(ex_geo.findtext("wms:eastBoundLongitude", namespaces=ns))
                north = float(ex_geo.findtext("wms:northBoundLatitude", namespaces=ns))
                return [west, south, east, north]

            for bb in layer.findall("wms:BoundingBox", ns):
                crs = bb.attrib.get("CRS") or bb.attrib.get("SRS")
                if crs and crs.endswith(":4326"):
                    minx = float(bb.attrib["minx"])  # lon
                    miny = float(bb.attrib["miny"])  # lat
                    maxx = float(bb.attrib["maxx"])  # lon
                    maxy = float(bb.attrib["maxy"])  # lat
                    return [minx, miny, maxx, maxy]

    raise ValueError(f"Layer {qualified_layer_name} not found in capabilities")

