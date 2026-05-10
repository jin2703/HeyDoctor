from fastapi import APIRouter, Depends, Header, HTTPException

from app.models.schemas import (
    AuthLanguageUpdateRequest,
    AuthLoginRequest,
    AuthSignupRequest,
    AuthTokenResponse,
    AuthUserResponse,
)
from app.services.user_store import AuthError, DuplicateUserError, UserRecord, UserStore


router = APIRouter()
user_store = UserStore()


def _to_user_response(user: UserRecord) -> AuthUserResponse:
    return AuthUserResponse(
        user_id=user.user_id,
        email=user.email,
        preferred_language=user.preferred_language,
    )


def _to_token_response(user: UserRecord) -> AuthTokenResponse:
    return AuthTokenResponse(
        access_token=user_store.build_token(user),
        user=_to_user_response(user),
    )


def get_current_user(authorization: str = Header(default="")) -> UserRecord:
    scheme, _, token = authorization.partition(" ")
    if scheme.lower() != "bearer" or not token:
        raise HTTPException(status_code=401, detail="authorization required")

    try:
        return user_store.get_user_from_token(token)
    except AuthError as exc:
        raise HTTPException(status_code=401, detail="invalid token") from exc


@router.post("/signup", response_model=AuthTokenResponse)
async def signup(payload: AuthSignupRequest) -> AuthTokenResponse:
    try:
        user = user_store.create_user(
            email=str(payload.email),
            password=payload.password,
            preferred_language=payload.preferred_language,
        )
    except DuplicateUserError as exc:
        raise HTTPException(status_code=409, detail="email already registered") from exc
    return _to_token_response(user)


@router.post("/login", response_model=AuthTokenResponse)
async def login(payload: AuthLoginRequest) -> AuthTokenResponse:
    try:
        user = user_store.authenticate(
            email=str(payload.email),
            password=payload.password,
        )
    except AuthError as exc:
        raise HTTPException(status_code=401, detail="invalid email or password") from exc
    return _to_token_response(user)


@router.get("/me", response_model=AuthUserResponse)
async def get_me(current_user: UserRecord = Depends(get_current_user)) -> AuthUserResponse:
    return _to_user_response(current_user)


@router.patch("/me/language", response_model=AuthUserResponse)
async def update_language(
    payload: AuthLanguageUpdateRequest,
    current_user: UserRecord = Depends(get_current_user),
) -> AuthUserResponse:
    user = user_store.update_language(
        user_id=current_user.user_id,
        preferred_language=payload.preferred_language,
    )
    return _to_user_response(user)
