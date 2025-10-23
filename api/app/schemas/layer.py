from pydantic import BaseModel, Field, AnyHttpUrl
from typing import List


class WMSInfo(BaseModel):
    url: AnyHttpUrl
    layer: str


class LayerInfo(BaseModel):
    name: str = Field(default="regions")
    title: str = Field(default="Regions")
    srs: str = Field(default="EPSG:4326")
    bbox: List[float]
    wms: WMSInfo

