from fastapi import APIRouter, HTTPException

from app.schemas.layer import LayerInfo
from app.services.geoserver import fetch_layer_info


router = APIRouter()


@router.get("/layers", response_model=LayerInfo)
async def get_layers() -> LayerInfo:
    try:
        return await fetch_layer_info()
    except Exception as exc:  
        raise HTTPException(status_code=502, detail=str(exc))

