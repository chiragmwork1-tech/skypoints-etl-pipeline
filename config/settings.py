"""Configuration settings for the SkyPoints ETL pipeline."""

from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import Field


class Settings(BaseSettings):
    """Application settings loaded from environment variables."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    # Snowflake Configuration
    snowflake_account: str = Field(default="", description="Snowflake account identifier")
    snowflake_user: str = Field(default="", description="Snowflake username")
    snowflake_password: str = Field(default="", description="Snowflake password")
    snowflake_warehouse: str = Field(default="COMPUTE_WH", description="Snowflake warehouse")
    snowflake_database: str = Field(default="SYKPOINTS_DB", description="Snowflake database")
    snowflake_schema: str = Field(default="PUBLIC", description="Snowflake schema")
    snowflake_role: str = Field(default="", description="Snowflake role")

    # Data Paths
    raw_data_path: str = Field(default="data/raw", description="Path to raw data files")
    processed_data_path: str = Field(default="data/processed", description="Path to processed data")

    # Pipeline Configuration
    stale_threshold_days: int = Field(default=90, description="Days since flight date to mark as stale")
    batch_size: int = Field(default=10000, description="Batch size for bulk operations")


settings = Settings()
