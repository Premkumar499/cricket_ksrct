import asyncio

import httpx


async def test_optimistic_locking_rejects_lost_update(
    app_instance,
    scorer_headers: dict[str, str],
    admin_headers: dict[str, str],
):
    """
    Two concurrent PATCH requests with the exact same `version` must result in
    exactly one 200 OK and one 409 CONCURRENT_MODIFICATION (zero silent overwrites).
    Uses two independent ASGI DB sessions in parallel against PostgreSQL 16.
    """
    transport = httpx.ASGITransport(app=app_instance)
    async with (
        httpx.AsyncClient(transport=transport, base_url="http://c1") as c1,
        httpx.AsyncClient(transport=transport, base_url="http://c2") as c2,
    ):
        m2 = (await c1.get("/api/v1/matches/2")).json()["data"]
        start_version = m2["version"]

        res1, res2 = await asyncio.gather(
            c1.patch(
                f"/api/v1/matches/{m2['id']}/score",
                headers=scorer_headers,
                json={
                    "status": "LIVE",
                    "team1_score_display": "54/1 (7.0)",
                    "version": start_version,
                },
            ),
            c2.patch(
                f"/api/v1/matches/{m2['id']}/score",
                headers=admin_headers,
                json={
                    "status": "LIVE",
                    "team1_score_display": "58/2 (7.2)",
                    "version": start_version,
                },
            ),
        )

        statuses = sorted([res1.status_code, res2.status_code])
        assert statuses == [200, 409], f"Unexpected concurrent statuses: {statuses}"

        conflict_resp = res1 if res1.status_code == 409 else res2
        assert conflict_resp.json()["error"]["code"] == "CONCURRENT_MODIFICATION"

        # Restore Match #2 back to clean UPCOMING state
        latest = (await c1.get("/api/v1/matches/2")).json()["data"]
        await c1.patch(
            f"/api/v1/matches/{m2['id']}/score",
            headers=admin_headers,
            json={
                "status": "UPCOMING",
                "team1_score_display": None,
                "version": latest["version"],
            },
        )


async def test_partial_unique_index_blocks_double_booking_venue(
    client: httpx.AsyncClient,
    admin_headers: dict[str, str],
):
    venues = (await client.get("/api/v1/venues")).json()["data"]
    g1_id = venues[0]["id"]

    m3 = (await client.get("/api/v1/matches/3")).json()["data"]
    m4 = (await client.get("/api/v1/matches/4")).json()["data"]

    # Assign Ground 1 to Match #3 (17 Dec 2026 FN)
    assign1 = await client.patch(
        f"/api/v1/matches/{m3['id']}",
        headers=admin_headers,
        json={"venue_id": g1_id, "version": m3["version"]},
    )
    assert assign1.status_code == 200

    # Attempting to assign Ground 1 to Match #4 on the exact same date & FN session must 409
    assign2 = await client.patch(
        f"/api/v1/matches/{m4['id']}",
        headers=admin_headers,
        json={"venue_id": g1_id, "version": m4["version"]},
    )
    assert assign2.status_code == 409
    assert assign2.json()["error"]["code"] == "VENUE_SLOT_OCCUPIED"

    # Cleanup Match #3 venue back to TBD
    m3_after = assign1.json()["data"]
    await client.patch(
        f"/api/v1/matches/{m3['id']}",
        headers=admin_headers,
        json={"venue_id": None, "version": m3_after["version"]},
    )
