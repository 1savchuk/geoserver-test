from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import AnyHttpUrl, Field


class Settings(BaseSettings):
    # Read exact environment variable names via aliases
    model_config = SettingsConfigDict(env_prefix="")

    geoserver_url: AnyHttpUrl = Field(
        "http://geoserver:8080/geoserver", alias="GEOSERVER_URL"
    )
    geoserver_public_url: AnyHttpUrl | None = Field(
        default=None, alias="GEOSERVER_PUBLIC_URL"
    )
    geoserver_workspace: str = Field("gis_test", alias="GEOSERVER_WORKSPACE")
    geoserver_admin_user: str = Field("admin", alias="GEOSERVER_ADMIN_USER")
    geoserver_admin_password: str = Field(
        "geoserver", alias="GEOSERVER_ADMIN_PASSWORD"
    )


settings = Settings()

