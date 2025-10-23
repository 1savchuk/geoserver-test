from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers.layers import router as layers_router


def create_app() -> FastAPI:
    app = FastAPI(title="GIS API")

    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    app.include_router(layers_router)
    return app


app = create_app()

