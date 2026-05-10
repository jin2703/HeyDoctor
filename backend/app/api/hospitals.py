from fastapi import APIRouter, HTTPException, Query

from app.models.schemas import HospitalDetail, HospitalSummary
from app.services.hospital_service import HospitalNotFoundError, HospitalService


router = APIRouter()
service = HospitalService()


@router.get("/hospitals", response_model=list[HospitalSummary])
async def list_hospitals(
    lat: float = Query(...),
    lng: float = Query(...),
    symptoms: list[str] = Query(...),
    sort: str = Query("distance", pattern="^(distance|price)$"),
    radius_km: int = Query(3, ge=1, le=10),
) -> list[HospitalSummary]:
    if not symptoms:
        raise HTTPException(status_code=400, detail="symptoms are required")
    if len(symptoms) > 3:
        raise HTTPException(status_code=400, detail="up to 3 symptoms are allowed")
    return await service.list_hospitals(
        lat=lat,
        lng=lng,
        symptoms=symptoms,
        sort=sort,
        radius_km=radius_km,
    )


@router.get("/hospital/{hospital_id}", response_model=HospitalDetail)
async def get_hospital(hospital_id: str) -> HospitalDetail:
    try:
        return await service.get_hospital(hospital_id)
    except HospitalNotFoundError as exc:
        raise HTTPException(status_code=404, detail="hospital not found") from exc
