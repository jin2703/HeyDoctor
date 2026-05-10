from typing import Literal

from pydantic import BaseModel, EmailStr, Field


class HospitalSummary(BaseModel):
    id: str
    name: str
    distance: float
    department: str
    min_price: int
    max_price: int
    price_source: Literal["matched_hira", "department_average"]
    data_source: Literal["hira", "kakao", "fallback", "merged"] = "fallback"
    address: str
    phone: str
    lat: float
    lng: float
    languages: list[str] = Field(default_factory=list)


class HospitalDetail(HospitalSummary):
    opening_hours: str
    price_range: str


class AuthSignupRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8)
    preferred_language: Literal["en", "ko"] = "en"


class AuthLoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8)


class AuthUserResponse(BaseModel):
    user_id: str
    email: EmailStr
    preferred_language: Literal["en", "ko"]


class AuthLanguageUpdateRequest(BaseModel):
    preferred_language: Literal["en", "ko"]


class AuthTokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: AuthUserResponse
