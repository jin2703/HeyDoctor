from __future__ import annotations

import base64
import hashlib
import hmac
import os
import secrets
import sqlite3
from dataclasses import dataclass
from pathlib import Path

from app.core.config import settings


SUPPORTED_LANGUAGES = {"en", "ko", "zh", "ja"}


class AuthError(Exception):
    pass


class DuplicateUserError(Exception):
    pass


@dataclass(frozen=True)
class UserRecord:
    user_id: str
    email: str
    preferred_language: str


class UserStore:
    def __init__(self) -> None:
        self.database_path = self._resolve_database_path(settings.database_url)
        self._initialize()

    def create_user(
        self,
        *,
        email: str,
        password: str,
        preferred_language: str,
    ) -> UserRecord:
        language = self._normalize_language(preferred_language)
        normalized_email = email.strip().lower()
        salt = secrets.token_hex(16)
        password_hash = self._hash_password(password=password, salt=salt)
        user_id = f"user_{secrets.token_hex(8)}"

        try:
            with self._connect() as connection:
                connection.execute(
                    """
                    INSERT INTO users (
                        user_id,
                        email,
                        password_salt,
                        password_hash,
                        preferred_language
                    )
                    VALUES (?, ?, ?, ?, ?)
                    """,
                    (user_id, normalized_email, salt, password_hash, language),
                )
        except sqlite3.IntegrityError as exc:
            raise DuplicateUserError(normalized_email) from exc

        return UserRecord(
            user_id=user_id,
            email=normalized_email,
            preferred_language=language,
        )

    def authenticate(self, *, email: str, password: str) -> UserRecord:
        normalized_email = email.strip().lower()
        row = self._fetch_user_by_email(normalized_email)
        if row is None:
            raise AuthError("invalid email or password")

        expected_hash = self._hash_password(
            password=password,
            salt=row["password_salt"],
        )
        if not hmac.compare_digest(expected_hash, row["password_hash"]):
            raise AuthError("invalid email or password")

        return self._row_to_user(row)

    def build_token(self, user: UserRecord) -> str:
        payload = f"{user.user_id}:{user.email}"
        signature = hmac.new(
            settings.jwt_secret.encode("utf-8"),
            payload.encode("utf-8"),
            hashlib.sha256,
        ).hexdigest()
        token_bytes = f"{payload}:{signature}".encode("utf-8")
        return base64.urlsafe_b64encode(token_bytes).decode("utf-8").rstrip("=")

    def get_user_from_token(self, token: str) -> UserRecord:
        try:
            padded = token + "=" * (-len(token) % 4)
            decoded = base64.urlsafe_b64decode(padded.encode("utf-8")).decode("utf-8")
            user_id, email, signature = decoded.split(":", 2)
        except (ValueError, UnicodeDecodeError) as exc:
            raise AuthError("invalid token") from exc

        payload = f"{user_id}:{email}"
        expected_signature = hmac.new(
            settings.jwt_secret.encode("utf-8"),
            payload.encode("utf-8"),
            hashlib.sha256,
        ).hexdigest()
        if not hmac.compare_digest(signature, expected_signature):
            raise AuthError("invalid token")

        row = self._fetch_user_by_id(user_id)
        if row is None:
            raise AuthError("invalid token")
        return self._row_to_user(row)

    def update_language(self, *, user_id: str, preferred_language: str) -> UserRecord:
        language = self._normalize_language(preferred_language)
        with self._connect() as connection:
            connection.execute(
                "UPDATE users SET preferred_language = ? WHERE user_id = ?",
                (language, user_id),
            )
        row = self._fetch_user_by_id(user_id)
        if row is None:
            raise AuthError("user not found")
        return self._row_to_user(row)

    def _initialize(self) -> None:
        self.database_path.parent.mkdir(parents=True, exist_ok=True)
        with self._connect() as connection:
            connection.execute(
                """
                CREATE TABLE IF NOT EXISTS users (
                    user_id TEXT PRIMARY KEY,
                    email TEXT NOT NULL UNIQUE,
                    password_salt TEXT NOT NULL,
                    password_hash TEXT NOT NULL,
                    preferred_language TEXT NOT NULL DEFAULT 'en',
                    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
                )
                """
            )

    def _connect(self) -> sqlite3.Connection:
        connection = sqlite3.connect(self.database_path)
        connection.row_factory = sqlite3.Row
        return connection

    def _fetch_user_by_email(self, email: str) -> sqlite3.Row | None:
        with self._connect() as connection:
            return connection.execute(
                "SELECT * FROM users WHERE email = ?",
                (email,),
            ).fetchone()

    def _fetch_user_by_id(self, user_id: str) -> sqlite3.Row | None:
        with self._connect() as connection:
            return connection.execute(
                "SELECT * FROM users WHERE user_id = ?",
                (user_id,),
            ).fetchone()

    def _row_to_user(self, row: sqlite3.Row) -> UserRecord:
        return UserRecord(
            user_id=row["user_id"],
            email=row["email"],
            preferred_language=row["preferred_language"],
        )

    def _hash_password(self, *, password: str, salt: str) -> str:
        digest = hashlib.pbkdf2_hmac(
            "sha256",
            password.encode("utf-8"),
            salt.encode("utf-8"),
            120_000,
        )
        return digest.hex()

    def _normalize_language(self, preferred_language: str) -> str:
        language = preferred_language.strip().lower()
        if language not in SUPPORTED_LANGUAGES:
            return "en"
        return language

    def _resolve_database_path(self, database_url: str) -> Path:
        if database_url.startswith("sqlite:///"):
            raw_path = database_url.removeprefix("sqlite:///")
            path = Path(raw_path)
            if path.is_absolute():
                return path
            return Path.cwd() / path
        return Path.cwd() / "hey_doctor.db"
