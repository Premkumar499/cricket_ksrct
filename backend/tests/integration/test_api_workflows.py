import uuid
from io import BytesIO

import httpx
from PIL import Image
from sqlalchemy import select

from app.modules.audit.models import AuditLog


async def test_health_and_correlation_headers(client: httpx.AsyncClient):
    live = await client.get("/health/live", headers={"X-Request-ID": "req_custom_12345"})
    assert live.status_code == 200
    assert live.json()["status"] == "alive"
    assert live.headers["X-Request-ID"] == "req_custom_12345"

    ready = await client.get("/health/ready")
    assert ready.status_code == 200
    assert ready.json()["checks"]["database"] == "ok"


async def test_tournament_teams_and_etag_304(client: httpx.AsyncClient):
    t_resp = await client.get("/api/v1/tournament/current")
    assert t_resp.status_code == 200
    t_data = t_resp.json()["data"]
    assert t_data["total_teams"] >= 142
    assert t_data["total_matches"] >= 142

    etag = t_resp.headers.get("ETag")
    assert etag is not None
    cached_resp = await client.get(
        "/api/v1/tournament/current", headers={"If-None-Match": etag}
    )
    assert cached_resp.status_code == 304

    search_resp = await client.get("/api/v1/teams?q=ANNA%20UNIVERSITY")
    assert search_resp.status_code == 200
    names = [t["name"] for t in search_resp.json()["data"]]
    assert any("ANNA UNIVERSITY" in n for n in names)


async def test_auth_refresh_rotation(client: httpx.AsyncClient, app_instance):
    from app.core.config import get_settings

    settings = get_settings()
    login_res = await client.post(
        "/api/v1/auth/login",
        json={
            "email": settings.initial_admin_email,
            "password": settings.initial_admin_password,
        },
    )
    assert login_res.status_code == 200
    first_refresh = login_res.json()["data"]["refresh_token"]
    async with app_instance.state.session_factory() as session:
        audit_log = await session.scalar(
            select(AuditLog)
            .where(AuditLog.action == "AUTH_LOGIN_SUCCESS")
            .order_by(AuditLog.id.desc())
        )
    assert audit_log is not None
    assert audit_log.id > 0

    rot_res = await client.post(
        "/api/v1/auth/refresh", json={"refresh_token": first_refresh}
    )
    assert rot_res.status_code == 200
    second_refresh = rot_res.json()["data"]["refresh_token"]
    assert second_refresh != first_refresh

    # Replaying the rotated token must fail and revoke the token family
    replay_res = await client.post(
        "/api/v1/auth/refresh", json={"refresh_token": first_refresh}
    )
    assert replay_res.status_code == 401


async def test_score_update_atomic_bracket_progression_and_nrr(
    client: httpx.AsyncClient,
    scorer_headers: dict[str, str],
    admin_headers: dict[str, str],
):
    # Fetch Match #1 (Mandya Univ vs Annamalai Univ -> advances winner to Match #27 team2)
    m1_res = await client.get("/api/v1/matches/1")
    assert m1_res.status_code == 200
    m1 = m1_res.json()["data"]
    winner_id = m1["team2_id"]
    winner_name = m1["team2"]

    score_res = await client.patch(
        f"/api/v1/matches/{m1['id']}/score",
        headers=scorer_headers,
        json={
            "status": "COMPLETED",
            "team1_runs": 140,
            "team1_wickets": 8,
            "team1_overs": "20.0",
            "team2_runs": 144,
            "team2_wickets": 4,
            "team2_overs": "18.0",
            "winner_team_id": winner_id,
            "result_type": "NORMAL",
            "result_summary": f"{winner_name} won by 6 wickets",
            "player_of_match": "K. Vignesh",
            "version": m1["version"],
        },
    )
    assert score_res.status_code == 200, score_res.text
    payload = score_res.json()["data"]
    assert payload["match"]["status"] == "completed"
    assert any(d["match_number"] == 27 for d in payload["advanced_downstream_matches"])

    # Verify downstream Match #27 automatically has winner populated in team2
    m27 = (await client.get("/api/v1/matches/27")).json()["data"]
    assert m27["team2_id"] == winner_id
    assert m27["team2"] == winner_name

    # Verify standings NRR updated: (144/18) - (140/20) = 8.000 - 7.000 = +1.000
    standings = (await client.get("/api/v1/standings?only_active=true")).json()["data"]
    winner_row = next(r for r in standings if r["team_id"] == winner_id)
    assert winner_row["won"] == 1
    assert winner_row["points"] == 2
    assert winner_row["nrr"] == 1.0

    # Reset Match #1 back to UPCOMING so dev DB stays clean
    m1_latest = payload["match"]
    reset_res = await client.patch(
        f"/api/v1/matches/{m1['id']}/score",
        headers=admin_headers,
        json={
            "status": "UPCOMING",
            "team1_runs": None,
            "team1_wickets": None,
            "team1_overs": None,
            "team1_score_display": None,
            "team2_runs": None,
            "team2_wickets": None,
            "team2_overs": None,
            "team2_score_display": None,
            "winner_team_id": None,
            "result_summary": None,
            "player_of_match": None,
            "version": m1_latest["version"],
        },
    )
    assert reset_res.status_code == 200
    await client.patch(
        f"/api/v1/matches/{m27['id']}",
        headers=admin_headers,
        json={"team2_id": None, "version": m27["version"]},
    )


async def test_gallery_webp_upload_and_feedback_idempotency(
    client: httpx.AsyncClient,
    admin_headers: dict[str, str],
):
    # Multipart WebP photo upload
    img_buf = BytesIO()
    Image.new("RGB", (800, 600), color=(30, 140, 80)).save(img_buf, format="JPEG")
    upload_res = await client.post(
        "/api/v1/gallery",
        headers=admin_headers,
        files={"file": ("ground.jpg", img_buf.getvalue(), "image/jpeg")},
        data={"caption": "Integration Test Photo", "category": "matches"},
    )
    assert upload_res.status_code == 201, upload_res.text
    photo_id = upload_res.json()["data"]["id"]
    assert upload_res.json()["data"]["image_url"].endswith(".webp")

    del_res = await client.delete(f"/api/v1/gallery/{photo_id}", headers=admin_headers)
    assert del_res.status_code == 204

    # Idempotent feedback submission
    idem_key = f"test-idem-{uuid.uuid4().hex}"
    fb_body = {"name": "Arjun Kumar", "role": "Player", "message": "Shuttle timing query"}
    r1 = await client.post(
        "/api/v1/feedback", json=fb_body, headers={"Idempotency-Key": idem_key}
    )
    r2 = await client.post(
        "/api/v1/feedback", json=fb_body, headers={"Idempotency-Key": idem_key}
    )
    assert r1.status_code == 201
    assert r2.status_code == 201
    assert r1.json()["data"]["id"] == r2.json()["data"]["id"]
