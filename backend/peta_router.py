"""
peta_router.py — Adapter Router Program B (Pemeriksaan Peta Batas Desa)
=========================================================================
File ini berfungsi sebagai jembatan antara Program A (main.py) dan
Program B (peta_audit/main_peta.py).

Cara kerja:
  - Mengimpor fungsi endpoint dari main_peta.py
  - Mendaftarkannya sebagai APIRouter
  - Router ini kemudian di-include oleh main.py

PENTING:
  - File ini TIDAK mengubah main_peta.py sama sekali
  - Semua logika audit tetap di peta_audit/modules/
  - Endpoint /api/peta/audit dan /api/peta/health tetap sama persis
"""

from fastapi import APIRouter

# Import fungsi handler dari main_peta
from peta_audit.main_peta import (
    audit_peta,
    health_check as peta_health_check,
)

peta_router = APIRouter(tags=["Pemeriksaan Peta Batas Desa"])

# Daftarkan ulang endpoint dengan path yang sama persis
peta_router.add_api_route(
    "/api/peta/audit",
    audit_peta,
    methods=["POST"],
    summary="Audit file Peta Batas Desa",
    description="Terima file PDF peta batas desa. Kembalikan JSON hasil audit lengkap 18 komponen kartografi.",
)

peta_router.add_api_route(
    "/api/peta/health",
    peta_health_check,
    methods=["GET"],
    summary="Health check Pemeriksaan Peta",
)
