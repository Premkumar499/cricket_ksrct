from fastapi import APIRouter, Depends
from fastapi.responses import StreamingResponse

from app.api.dependencies import get_event_broker
from app.modules.events.broker import EventBroker

router = APIRouter(prefix="/events", tags=["Real-Time SSE"])


@router.get("/stream")
async def stream_tournament_events(
    broker: EventBroker = Depends(get_event_broker),
) -> StreamingResponse:
    return StreamingResponse(
        broker.subscribe(),
        media_type="text/event-stream",
        headers={
            "Cache-Control": "no-cache, no-transform",
            "Connection": "keep-alive",
            "X-Accel-Buffering": "no",
        },
    )
