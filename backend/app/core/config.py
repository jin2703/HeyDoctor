from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    kakao_rest_api_key: str = ""
    hira_api_key: str = ""
    hira_endpoint: str = "https://apis.data.go.kr/B551182/hospInfoServicev2"
    hira_non_payment_endpoint: str = (
        "https://apis.data.go.kr/B551182/nonPaymentDamtInfoService"
    )
    jwt_secret: str = "change-me"
    database_url: str = "sqlite:///./hey_doctor.db"
    allowed_origins: str = "http://localhost:3000,http://127.0.0.1:3000"

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def allowed_origins_list(self) -> list[str]:
        return [item.strip() for item in self.allowed_origins.split(",") if item.strip()]


settings = Settings()
