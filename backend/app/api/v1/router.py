from fastapi import APIRouter

from app.modules.announcements.router import router as announcements_router
from app.modules.audit.router import router as audit_router
from app.modules.auth.router import router as auth_router
from app.modules.content.router import router as content_router
from app.modules.events.router import router as events_router
from app.modules.feedback.router import router as feedback_router
from app.modules.gallery.router import router as gallery_router
from app.modules.logistics.router import router as logistics_router
from app.modules.matches.router import router as matches_router
from app.modules.teams.router import router as teams_router
from app.modules.tournaments.router import router as tournaments_router
from app.modules.users.router import router as users_router
from app.modules.venues.router import router as venues_router

api_v1_router = APIRouter()
api_v1_router.include_router(auth_router)
api_v1_router.include_router(users_router)
api_v1_router.include_router(tournaments_router)
api_v1_router.include_router(teams_router)
api_v1_router.include_router(venues_router)
api_v1_router.include_router(matches_router)
api_v1_router.include_router(announcements_router)
api_v1_router.include_router(gallery_router)
api_v1_router.include_router(logistics_router)
api_v1_router.include_router(content_router)
api_v1_router.include_router(feedback_router)
api_v1_router.include_router(events_router)
api_v1_router.include_router(audit_router)
