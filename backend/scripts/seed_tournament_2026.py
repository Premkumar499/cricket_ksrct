"""
Idempotent PostgreSQL seeder for the South Zone Inter-University Men's Cricket Tournament 2026-27.
Migrates all 142 seeded teams, 142 knockout matches (with 2-pass bracket DAG links),
venues, hostels, meals/restaurants, transport, contacts/emergencies, AIU rules, tourist spots,
quick links, announcements, and default admin/scorer accounts.
"""
import asyncio
import json
import re
import sys
from datetime import UTC, date, datetime, time
from decimal import Decimal
from pathlib import Path

BACKEND_ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = BACKEND_ROOT.parent
if str(BACKEND_ROOT) not in sys.path:
    sys.path.insert(0, str(BACKEND_ROOT))

# ruff: noqa: E402  — imports below are intentionally after sys.path setup
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.security import hash_password
from app.db.registry import (
    Accommodation,
    Announcement,
    Contact,
    FoodSpot,
    GalleryItem,
    Match,
    QuickLink,
    RuleSection,
    Team,
    TeamStanding,
    TouristPlace,
    Tournament,
    TransportRoute,
    User,
    Venue,
)
from app.db.session import build_engine, build_session_factory


def _derive_short_name(name: str) -> str:
    cleaned = re.sub(r"\([^)]*\)", "", name)
    words = [w for w in re.split(r"[^A-Za-z]+", cleaned) if w and w.upper() not in {"OF", "AND", "THE", "TO", "BE", "DEEMED"}]
    abbr = "".join(w[0].upper() for w in words[:4])
    return abbr or name[:4].upper()


def _infer_state(name: str) -> str:
    upper = name.upper()
    if "PONDICHERRY" in upper or "PUDUCHERRY" in upper:
        return "Puducherry"
    if any(k in upper for k in ["KERALA", "KOTTAYAM", "KANNUR", "CALICUT", "COCHIN", "CHINMAYA", "SHANKARACHARYA", "FISHERIES", "ABDUL KALAM"]):
        return "Keralam"
    if any(k in upper for k in ["TELANGANA", "HYDERABAD", "WARANGAL", "KAKATIYA", "OSMANIA", "PALAMURU", "SATAVAHANA", "ANURAG", "MALLA REDDY", "GURU NANAK", "CHAITANYA", "URDU"]):
        return "Telangana"
    if any(k in upper for k in [
        "ANDHRA", "ANANTAPUR", "NAGARJUNA", "KAKINADA", "SRIKAKULAM", "KRISHNA", "MADANAPALLE",
        "TIRUPATI", "VENKATESWARA", "VIKRAMA", "CLUSTER", "GODAVARI", "VIGNAN", "RAYALASEEMA",
        "VIZIANAGARAM", "ADITYA", "SIDDHARTHA", "NANNAYA", "VIT-AP", "SRM UNIVERSITY - AP",
        "APOLLO", "CENTURION", "GITAM", "MOHAN BABU", "NTR", "RGUKT", "KNOWLEDGE TECHNOLOGIES"
    ]):
        return "Andhra Pradesh"
    if any(k in upper for k in [
        "TAMIL NADU", "CHENNAI", "ANNAMALAI", "PERIYAR", "SRM INSTITUTE", "CRESCENT",
        "THIRUVALLUVAR", "ST PETER", "CHETTINAD", "SARASWATHI", "MADURAI", "MADRAS",
        "SHIV NADAR", "ALAGAPPA", "HINDUSTAN", "VELLORE", "ANNA UNIVERSITY", "JEPPIAAR",
        "VEL TECH", "SATHYABAMA", "RAMAKRISHNA", "VELS", "MANONMANIAM", "DHANALAKSHMI",
        "BHARATHIDASAN", "AMRITA", "KALASALINGAM", "BHARATHIAR", "RAMACHANDRA", "PHYSICAL EDUCATION",
        "KARUNYA", "SASTRA", "M G R", "SAVEETHA", "KARPAGAM", "AMBEDKAR LAW", "TAKSHASHILA",
        "MARITIME", "VINAYAKA", "FOOD TECHNOLOGY", "ST. JOSEPH UNIVERSITY"
    ]):
        return "Tamil Nadu"
    return "Karnataka"


def _parse_schedule_ts() -> list[dict]:
    sched_path = REPO_ROOT / "frontend" / "src" / "data" / "scheduleData.ts"
    content = sched_path.read_text(encoding="utf-8")
    row_re = re.compile(
        r"\{\s*id:\s*(\d+),\s*(?:stage:\s*\"([^\"]+)\",\s*)?date:\s*\"([^\"]+)\",\s*session:\s*\"([^\"]+)\",\s*venue:\s*\"([^\"]+)\",\s*team1:\s*\"([^\"]+)\",\s*team2:\s*\"([^\"]+)\"\s*\}"
    )
    matches = []
    for m in row_re.finditer(content):
        matches.append(
            {
                "match_number": int(m.group(1)),
                "stage": m.group(2) or "POOL",
                "date_str": m.group(3),
                "session_label": m.group(4),
                "venue": m.group(5),
                "team1": m.group(6),
                "team2": m.group(7),
            }
        )
    return matches


def _parse_mock_shortnames() -> dict[str, str]:
    mock_path = REPO_ROOT / "frontend" / "src" / "data" / "mockData.ts"
    if not mock_path.exists():
        return {}
    content = mock_path.read_text(encoding="utf-8")
    mapping: dict[str, str] = {}
    for m in re.finditer(r"name:\s*'([^']+)',\s*shortName:\s*'([^']+)'", content):
        mapping[m.group(1).replace("\\'", "'")] = m.group(2)
    return mapping


def _overs_for_stage(stage: str) -> int:
    if stage.startswith("QF"):
        return 30
    if stage in {"SF1", "SF2", "LSF", "FINALS"}:
        return 50
    return 20


async def seed_all(session: AsyncSession) -> dict[str, int]:
    settings = get_settings()

    # 1. Users (Super Admin + Scorer)
    for email, pwd, name, role in [
        (settings.initial_admin_email, settings.initial_admin_password, "KSRCT Tournament Admin", "SUPER_ADMIN"),
        (settings.initial_scorer_email, settings.initial_scorer_password, "TNCA Official Scorer", "SCORER"),
    ]:
        existing_user = await session.scalar(select(User).where(User.email == email))
        if not existing_user:
            session.add(
                User(
                    email=email,
                    full_name=name,
                    password_hash=await hash_password(pwd),
                    role=role,
                    is_active=True,
                )
            )

    # 2. Tournament
    slug = "sziu-men-2026-27"
    tournament = await session.scalar(select(Tournament).where(Tournament.slug == slug))
    if not tournament:
        tournament = Tournament(
            slug=slug,
            name="South Zone Inter-University Men's Cricket Tournament 2026-27",
            organizing_university="Anna University Sports Board (AUSB), Anna University, Chennai",
            host_institution="K.S. Rangasamy College of Technology (KSRCT), Tiruchengode",
            location="Tiruchengode, Namakkal District, Tamil Nadu",
            start_date=date(2026, 12, 17),
            end_date=date(2026, 12, 27),
            countdown_target=datetime(2026, 12, 17, 2, 30, tzinfo=UTC),  # 08:00 IST
            whatsapp_group_url="https://chat.whatsapp.com/HEJ7diAJAc12i0IzdfeCm7?s=cl&p=a&iam=2",
            overs_by_stage={"POOL": 20, "PQ": 20, "QF": 30, "SF": 50, "LSF": 50, "FINALS": 50},
            is_active=True,
        )
        session.add(tournament)
        await session.flush()

    # 3. Venues (9 official from Venue.tsx + G9..G13 slots for Dec 17-18 13-match sessions)
    venues_seed = [
        ("G1", "Ground 1 (The Wonderland)", "K. S. Rangasamy College of Technology, Tiruchengode", "The ground is located approximately 500 meters from the main block", Decimal("0.50"), "https://maps.app.goo.gl/ev8gUyMmfSHt4EDg8", False, 1),
        ("G2", "Ground 2: SPB Colony School Ground", "Pallipalayam", "The ground is located approximately 5.9 km from the main block", Decimal("5.90"), "https://maps.app.goo.gl/ULEjsVbMCuAkkM36A", False, 2),
        ("G3", "Ground 3: Bharath Polytechnic Ground", "Manickkapalayam", "The ground is located approximately 26.3 km from the main block", Decimal("26.30"), "https://maps.app.goo.gl/asdvPGDPNAstZVjj9", False, 3),
        ("G4", "Ground 4: Sri Shanmuga Ground", "Sankari", "The ground is located approximately 14.8 km from the main block", Decimal("14.80"), "https://maps.app.goo.gl/MPta8i1yfbDPeu858", False, 4),
        ("G5", "Ground 5: Sengunthar Engineering College", "Tiruchengode", "The ground is located approximately 15.5 km from the main block", Decimal("15.50"), "https://maps.app.goo.gl/aoB22aUfqcbkWUYbA", False, 5),
        ("G6", "Ground 6: Mahendra Engineering College", "Mallasamutharam", "The ground is located approximately 28.5 km from the main block", Decimal("28.50"), "https://maps.app.goo.gl/ZX9KLXG85XnjLVH67", False, 6),
        ("G7", "Ground 7: Nandha Engineering College", "Erode", "This ground is located approximately 29.6 km from the main block", Decimal("29.60"), "https://maps.app.goo.gl/kJKBVzT2SMS9kbhD7", False, 7),
        ("G8", "Ground 8: Kongu Engineering College", "Perundurai", "This ground is located approximately 29.7 km from the main block", Decimal("29.70"), "https://maps.app.goo.gl/CerhKfHPQxQ7TCzq9", False, 8),
        ("RG1", "Reserve Ground 1: Erode Sengunthar Engineering College", "Thudupathy", "This ground is located approximately 38.7 km from the main block", Decimal("38.70"), "https://maps.app.goo.gl/iDhasKXwAL3wnjxr5", True, 9),
    ]
    for code, name, addr, desc, dist, link, is_res, order in venues_seed:
        v = await session.scalar(select(Venue).where(Venue.code == code))
        if not v:
            session.add(
                Venue(
                    code=code,
                    name=name,
                    address=addr,
                    description=desc,
                    distance_km=dist,
                    map_link=link,
                    facilities=["Matting Wicket", "First Aid", "Drinking Water", "Pavilion"],
                    rules=["Report 45 minutes before scheduled start", "White clothing and white shoes mandatory"],
                    is_reserve=is_res,
                    display_order=order,
                )
            )
    await session.flush()

    # 4. Teams (142 seeded universities from scraped_fixtures_2026_27.json) & Standings
    scraped_json = json.loads((REPO_ROOT / "source" / "scraped_fixtures_2026_27.json").read_text(encoding="utf-8"))
    short_names = _parse_mock_shortnames()
    teams_by_name: dict[str, Team] = {}

    for item in scraped_json["teams"]:
        seed_no = int(item["seed"])
        t_name = item["name"].strip()
        pool_letter = item["pool"].replace("Pool", "").strip()
        team = await session.scalar(
            select(Team).where(Team.tournament_id == tournament.id, Team.seed_number == seed_no)
        )
        if not team:
            team = Team(
                tournament_id=tournament.id,
                seed_number=seed_no,
                name=t_name,
                short_name=short_names.get(t_name) or _derive_short_name(t_name),
                pool=pool_letter,
                state_name=_infer_state(t_name),
            )
            session.add(team)
            await session.flush()
        teams_by_name[t_name] = team
        # Also map curly-apostrophe variant if present in scheduleData.ts
        teams_by_name[t_name.replace("'", "’")] = team
        teams_by_name[t_name.replace("’", "'")] = team

        standing = await session.scalar(
            select(TeamStanding).where(
                TeamStanding.tournament_id == tournament.id,
                TeamStanding.team_id == team.id,
            )
        )
        if not standing:
            session.add(TeamStanding(tournament_id=tournament.id, team_id=team.id))

    await session.flush()

    # 5. Matches (Two-Pass DAG Seed of all 142 matches from scheduleData.ts)
    parsed_matches = _parse_schedule_ts()
    matches_by_num: dict[int, Match] = {}

    for row in parsed_matches:
        m_num = row["match_number"]
        dt = datetime.strptime(row["date_str"], "%d %b %Y").date()
        sess_code = "FN" if row["session_label"] == "Morning" else "AN"
        sched_time = time(8, 0) if sess_code == "FN" else time(13, 0)
        t1_obj = teams_by_name.get(row["team1"])
        t2_obj = teams_by_name.get(row["team2"])

        m_obj = await session.scalar(
            select(Match).where(Match.tournament_id == tournament.id, Match.match_number == m_num)
        )
        if not m_obj:
            m_obj = Match(
                tournament_id=tournament.id,
                match_number=m_num,
                stage=row["stage"],
                scheduled_date=dt,
                session=sess_code,
                scheduled_time=sched_time,
                overs_per_side=_overs_for_stage(row["stage"]),
                team1_id=t1_obj.id if t1_obj else None,
                team2_id=t2_obj.id if t2_obj else None,
                team1_placeholder=None if t1_obj else row["team1"],
                team2_placeholder=None if t2_obj else row["team2"],
                status="UPCOMING",
            )
            session.add(m_obj)
            await session.flush()
        matches_by_num[m_num] = m_obj

    # Pass 2: Wire source_match1_id / source_match2_id & WINNER/LOSER outcome
    ref_re = re.compile(r"(Winner|Loser)\s+of\s+Match\s+(\d+)", re.IGNORECASE)
    for row in parsed_matches:
        m_obj = matches_by_num[row["match_number"]]
        m1 = ref_re.search(row["team1"])
        if m1 and m_obj.source_match1_id is None:
            upstream = matches_by_num.get(int(m1.group(2)))
            if upstream:
                m_obj.source_match1_id = upstream.id
                m_obj.source_match1_outcome = m1.group(1).upper()
        m2 = ref_re.search(row["team2"])
        if m2 and m_obj.source_match2_id is None:
            upstream = matches_by_num.get(int(m2.group(2)))
            if upstream:
                m_obj.source_match2_id = upstream.id
                m_obj.source_match2_outcome = m2.group(1).upper()

    # 6. Accommodations
    if not await session.scalar(select(Accommodation.id).limit(1)):
        acc_rows = [
            ("Tanjore House", "Managers Accommodation", "VIP Guest Complex, KSRCT", "Adjacent to Principal's Bungalow", "12:00 PM", "12:00 PM", ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"], "Reception", "+91 98765 43214", "https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&q=80&w=800", None, None, "K.S. Rangasamy College of Technology, Tiruchengode", 1),
            ("Trichy House", "Players Accommodation", "K.S. Rangasamy College of Technology Campus", "Near Synthetic Track", "12:00 PM", "11:00 AM", ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"], "Warden", "+91 98765 43210", "https://images.unsplash.com/photo-1555854877-bab0e564b8d5?auto=format&fit=crop&q=80&w=800", Decimal("11.36004037"), Decimal("77.82953868"), None, 2),
            ("Madurai House", "Players Accommodation", "K.S. Rangasamy College of Technology Campus", "Near Main Pharmacy Block", "12:00 PM", "11:00 AM", ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"], "Warden", "+91 98765 43211", "https://images.unsplash.com/photo-1596276020587-8044fe049813?auto=format&fit=crop&q=80&w=800", Decimal("11.35998029"), Decimal("77.82956195"), None, 3),
            ("Nilgiri House", "Players Accommodation", "K.S. Rangasamy College of Technology Campus", "Opposite to MBA Block", "12:00 PM", "11:00 AM", ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"], "Warden", "+91 98765 43212", "https://images.unsplash.com/photo-1582719508461-905c673771fd?auto=format&fit=crop&q=80&w=800", Decimal("11.35963111"), Decimal("77.83079053"), None, 4),
            ("Teachers House", "Players Accommodation", "Staff Quarters, KSRCT Campus", "Behind Main Admin Block", "12:00 PM", "11:00 AM", ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"], "In-charge", "+91 98765 43213", "https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?auto=format&fit=crop&q=80&w=800", None, None, "K.S. Rangasamy College of Technology, Tiruchengode", 5),
        ]
        for idx, r in enumerate(acc_rows, 1):
            session.add(
                Accommodation(
                    name=r[0], accommodation_type=r[1], address=r[2], distance_info=r[3],
                    check_in_time=r[4], check_out_time=r[5], facilities=r[6],
                    contact_label=r[7], contact_phone=r[8], image_url=r[9],
                    latitude=r[10], longitude=r[11], map_query=r[12], display_order=idx,
                )
            )

    # 7. Food Spots (Official Meals + Nearby Places)
    if not await session.scalar(select(FoodSpot.id).limit(1)):
        food_rows = [
            ("OFFICIAL_MEAL", "Refreshment", "Official", "Tournament Ground", None, "Ground", "Free", None, None, 1),
            ("OFFICIAL_MEAL", "Breakfast", "Official", "South Indian", "7:00 AM - 9:00 AM", "Hostel Dining Hall", "₹100", None, None, 2),
            ("OFFICIAL_MEAL", "Lunch", "Official", "South Indian Meals", "12:30 PM - 2:00 PM", "Ground Canteen", "₹150", None, None, 3),
            ("OFFICIAL_MEAL", "Dinner", "Official", "South Indian", "7:00 PM - 9:00 PM", "Hostel Dining Hall", "₹100", None, None, 4),
            ("NEARBY_RESTAURANT", "Nutrice KSR", "Refreshments", "KSR Campus", None, "Check Map", None, Decimal("4.5"), "https://maps.app.goo.gl/4ScT6XyU9fEZGJgK6", 5),
            ("NEARBY_RESTAURANT", "MK LITTLE BITES", "Snacks", "Tiruchengode", None, "Check Map", None, Decimal("4.4"), "https://maps.app.goo.gl/GUPAre6U3rXyakNZ8", 6),
            ("NEARBY_RESTAURANT", "Tarts and Bites", "Bakery", "Near Venue", None, "Check Map", None, Decimal("4.3"), "https://www.google.com/maps/search/Tarts+Bites+Ksr+Kalvi+Nagar+Tiruchengode", 7),
            ("NEARBY_RESTAURANT", "Sri vinayaga bakes", "Bakery", "Near Venue", None, "Check Map", None, Decimal("4.3"), "https://www.google.com/maps/search/Sri+Vinayaga+Bakes+Ksr+Kalvi+Nagar+Tiruchengode", 8),
            ("NEARBY_RESTAURANT", "Day 2 Day", "Veg", "Near Venue", None, "Check Map", None, Decimal("4.5"), "https://www.google.com/maps/search/?api=1&query=Day+2+Day+Restaurant,+Erode+Main+Road,+Ksr+Kalvi+Nagar,+Tiruchengode", 9),
            ("NEARBY_RESTAURANT", "SVM GRAND CAFE", "Cafe", "Near Venue", None, "Check Map", None, Decimal("4.4"), "https://maps.app.goo.gl/wyq6PdC5jYXuQaZVA", 10),
        ]
        for r in food_rows:
            session.add(
                FoodSpot(
                    category=r[0], name=r[1], food_type=r[2], cuisine_or_area=r[3],
                    timing_info=r[4], venue_or_distance=r[5], cost_display=r[6],
                    rating=r[7], map_link=r[8], display_order=r[9],
                )
            )

    # 8. Transport Routes
    if not await session.scalar(select(TransportRoute.id).limit(1)):
        tr_rows = [
            ("STATION_PICKUP", "From Erode And Tiruchengode", "Necessary transportation arrangements are made available from Erode Railway Station, Erode Bus Stand and Tiruchengode Bus Stand.", "College Bus / Van", ["From 15.12.2026 Evening (Prior Request)"], 2000, "Mr. M.R. Sibi", "9994920190", "https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=800&auto=format&fit=crop", 1),
            ("OPTIONAL_PICKUP", "From Salem (Optional)", "If required, optional transportation arrangements may also be organized from Salem Railway Station and Salem Bus Stand on a payable basis, subject to availability.", "Van / Bus", ["On Prior Request"], None, "Mr. D. Dhanasekaran", "9698691234", "https://images.unsplash.com/photo-1570125909232-eb2bee7c5751?q=80&w=800&auto=format&fit=crop", 2),
            ("CAMPUS_SHUTTLE", "On-Campus & Match Ground Movements", "Transportation from the accommodation venue to the match ground is facilitated free of cost by the college, ensuring smooth and timely access.", "College Shuttle", ["07:00 AM", "08:00 AM", "12:00 PM", "04:30 PM"], 0, "Dr. Senthil Raja P", "9994920190", None, 3),
        ]
        for r in tr_rows:
            session.add(
                TransportRoute(
                    category=r[0], title=r[1], description=r[2], mode=r[3],
                    timings=r[4], fare_inr=r[5], contact_name=r[6],
                    contact_phone=r[7], image_url=r[8], display_order=r[9],
                )
            )

    # 9. Contacts (Organizing Committee, Support, Emergency, Ambulances, Hospitals)
    if not await session.scalar(select(Contact.id).limit(1)):
        contacts_rows = [
            ("ORGANIZING_COMMITTEE", "Dr. B. Balakumaran", "Organizing Secretary (Secretary, Anna University Sports Board)", "Anna University, Chennai", None, "94440 36313, 83001 69313", "ausb@annauniv.edu, secretaryausb@annauniv.edu", None, False, True, 1),
            ("ORGANIZING_COMMITTEE", "Dr. A. Karthik", "Accommodation Committee (Hostel Stay & Bedding)", "KSRCT", None, "97891 11450", None, None, False, False, 2),
            ("ORGANIZING_COMMITTEE", "Mr. P.R. Abhinav", "Accommodation Committee (Hostel Stay & Bedding)", "KSRCT", None, "95979 57721", None, None, False, False, 3),
            ("ORGANIZING_COMMITTEE", "Mr. K. Saravanan", "Accommodation Committee (Hostel Stay & Bedding)", "KSRCT", None, "98948 87631", None, None, False, False, 4),
            ("ORGANIZING_COMMITTEE", "Mr. M.R. Sibi", "Transport Committee (Pick-up from Railway Station/Bus Stand)", "KSRCT", None, "99949 20190", None, None, False, False, 5),
            ("ORGANIZING_COMMITTEE", "Mr. D. Dhanasekaran", "Transport Committee (Pick-up from Railway Station/Bus Stand)", "KSRCT", None, "96986 91234", None, None, False, False, 6),
            ("SUPPORT", "Dr. K. Anitha", "Medical Officer", "Campus Medical Center", None, "+91 98765 00010", None, None, True, False, 7),
            ("SUPPORT", "Campus Ambulance", "24/7 Emergency", "KSRCT Campus", None, "+91 98765 00011", None, None, True, False, 8),
            ("SUPPORT", "Campus Security", "Security Desk", "Main Gate Security", None, "+91 98765 00012", None, None, True, False, 9),
            ("SUPPORT", "Help Desk", "General Enquiries", "Registration Hall", None, "+91 98765 00013", None, None, True, False, 10),
            ("AMBULANCE", "KSR Ambulance", "Campus Emergency Ambulance", "KSRCT Campus", None, "+91 98765 00070", None, None, True, True, 11),
            ("AMBULANCE", "Local Ambulance", "Government Emergency Response", "Tiruchengode", None, "108", None, None, True, True, 12),
            ("HOSPITAL", "KSR Hospital", "Multi-Specialty Hospital", "Tiruchengodu", "2 km", "+91 98765 00030", None, "https://maps.app.goo.gl/UbX2dtHEHPKjLZx49", True, False, 13),
            ("HOSPITAL", "Tiruchengode Government Hospital", "Government Hospital", "Tiruchengode", "8.2 km", "+91 98765 00050", None, "https://www.google.com/maps/search/?api=1&query=9VGV%2BHP2%2C+SH+86%2C+Kamalar%2C+Tiruchengode%2C+Tamil+Nadu+637211", True, False, 14),
            ("HOSPITAL", "K.M.C.H Multi Speciality Hospital", "Multi-Specialty Hospital", "Erode", "15 km", "+91 97888 22223", None, "https://www.google.com/maps/search/?api=1&query=8PQ8%2BQC+Erode%2C+Tamil+Nadu", True, False, 15),
            ("HOSPITAL", "Soorya Multispecialty Hospital", "Multi-Specialty Hospital", "Tiruchengode", "3 km", "+91 4288 252 520", None, "https://www.google.com/maps/search/?api=1&query=9VHV%2BCC+Tiruchengode%2C+Tamil+Nadu", True, False, 16),
            ("HOSPITAL", "M.M. Hospital", "Hospital", "Namakkal", "12 km", "+91 96262 10000", None, "https://www.google.com/maps/search/?api=1&query=656H%2B33+Namakkal%2C+Tamil+Nadu", True, False, 17),
        ]
        for r in contacts_rows:
            session.add(
                Contact(
                    category=r[0], name=r[1], role_or_type=r[2], affiliation_or_location=r[3],
                    distance_info=r[4], phone=r[5], email=r[6], map_link=r[7],
                    available_24x7=r[8], is_highlighted=r[9], display_order=r[10],
                )
            )

    # 10. Rule Sections (8 AIU rule sections from Rules.tsx)
    if not await session.scalar(select(RuleSection.id).limit(1)):
        rules_rows = [
            ("general", "I. General Instructions - Registration & Reporting", "BookOpen", [
                "Reporting: Participation in the Managers' Meeting is required on 16.12.2026 (Wednesday) at 11:00 AM at Conference Hall - K.S. Rangasamy College of Technology, Tiruchengode.",
                "Inauguration: Presence is requested for the Inaugural Function on 16.12.2026 at 4:00 PM.",
                "University Flag: The University Flag is required to be brought by all participating universities for the Inaugural Function.",
                "Team Composition: Teams must be accompanied by a Manager and a Coach.",
                "Time Management: Teams are required to report to their respective sessions at least 45 minutes before the scheduled start time.",
            ]),
            ("logistics", "I. General Instructions - Accommodation & Logistics", "Home", [
                "Venue: Accommodation for men players and officials will be arranged in the respective hostels of K.S. Rangasamy College of Technology.",
                "Unfurnished Accommodation: Free of Cost.",
                "Bedding Charges: With Pillow, Bed and Bedsheet Rs. 200/- per head per day (Optional).",
                "Caution Deposit: A Caution Deposit of Rs. 5,000/- is to be collected from the Team Manager at check-in, which will be refunded at check-out minus any deductions for damages.",
                "Payment Mode: Payments are to be made via UPI or Cash to the local organizers.",
                "Security: Locks and keys are required to be brought by the teams.",
                "Check-in/Check-out: Accommodation will be provided one day prior to the match and must be vacated within 12 hours after the completion of the competition.",
                "Receipts: Duly signed receipts are to be issued for accommodation charges and caution deposits.",
            ]),
            ("transport", "I. General Instructions - Transportation", "Bus", [
                "Arrival: Pick-up arrangements from Erode Railway Station or Tiruchengode Bus Stand can be made upon prior request from the evening of 15.12.2026 onwards.",
                "Charges: A sum of Rs. 2,000/- will be collected for one-way transportation from the station/bus stand to the venue.",
                "Schedule: The travel schedule is requested to be informed well in advance to the Transport In-charge.",
                "Match Transport: Transportation from the accommodation venue to the match ground will be provided free of cost.",
            ]),
            ("food", "I. General Instructions - Food & Dining", "Coffee", [
                "Provision: Boarding arrangements have been made on a payment basis.",
                "Tokens: Food tokens are to be obtained in advance at the venue.",
                "Rates: Charges are fixed at Rs. 100/- for Breakfast, Rs. 150/- for Lunch, and Rs. 100/- for Dinner (Cash only).",
            ]),
            ("technical", "II. Rules & Regulations - Technical & Match Specifics", "Gavel", [
                "Authority: The tournament is to be conducted strictly in accordance with the rules and regulations of the Association of Indian Universities (AIU), New Delhi.",
                "Uniforms: Proper uniforms as prescribed by AIU (neat white clothing and white shoes) must be worn.",
                "Match Format (Up to Pre Quarter Finals): Matches are to be played as 20 Overs a side.",
                "Match Format (Quarter Finals): Matches are to be played as 30 Overs.",
                "Match Format (Semi-Finals & Final): Matches are to be played as 50 Overs.",
                "Pitch: Matches are to be played on matting wickets only.",
            ]),
            ("fees", "II. Rules & Regulations - Fees & Equipment", "BadgeIndianRupee", [
                "Officiating Fee: An officiating fee of Rs. 2,500/- per match (per team) is to be paid.",
                "Ball Charges: Ball charges of Rs. 1,000/- per match are to be collected as per AIU norms.",
                "Ball Type (Up to QF): SF Yorker 4-piece red color balls are to be used.",
                "Ball Type (Semis & Final): SG 4-piece red color balls are to be used.",
                "Collection: Balls must be collected from the organizers upon payment.",
            ]),
            ("documents", "II. Rules & Regulations - Documentation Requirements", "FileText", [
                "Eligibility Proforma: Four (4) copies of the Eligibility Proforma (AIU Portal Generated Eligibility Proforma), duly signed by competent authorities, are to be submitted by Team Managers.",
                "Player Documents: 1. University Identity Card, 2. +2/HSC/PUC Mark Statement, 3. Diploma/Degree Certificate (PG), 4. Current Semester Mark Sheet, 5. Aadhaar Card, 6. Bonafide Certificate, 7. ABC - DigiLocker ID, 8. NSRS ID, 9. AIU Number ID.",
            ]),
            ("conduct", "III. General Rules & Conduct", "Users", [
                "Punctuality: Teams failing to report on time will be scratched from the tournament by the officials.",
                "Administrative Authority: The decisions of the Organizing Committee are considered final and binding in all matters.",
                "Schedule Changes: The right to alter fixtures, prepone, postpone, or change the tournament schedule is reserved by the Organizing Secretary.",
                "AIU Subscription: Proof of payment of the AIU Annual Subscription Fee and Registration Fee for 2026-27 must be produced at registration.",
                "Weather: Matches may be reduced or curtailed due to rain or unforeseen circumstances at the discretion of the Match Officials.",
                "Protests: Technical protests may be submitted within 30 minutes of match completion with a Protest Fee of Rs. 2,000/- (refundable if upheld).",
            ]),
        ]
        for idx, (r_slug, r_title, r_icon, r_items) in enumerate(rules_rows, 1):
            session.add(
                RuleSection(slug=r_slug, title=r_title, icon_name=r_icon, items=r_items, display_order=idx)
            )

    # 11. Quick Links
    if not await session.scalar(select(QuickLink.id).limit(1)):
        ql_rows = [
            ("Match Schedule", "/schedule", "CalendarDays", "bg-blue-100 text-blue-600", "PRIMARY", 1),
            ("Results & Points", "/results", "Trophy", "bg-blue-100 text-blue-600", "PRIMARY", 2),
            ("Venue & Ground", "/venue", "MapPin", "bg-cyan-100 text-cyan-600", "PRIMARY", 3),
            ("Teams", "/teams", "Users", "bg-indigo-100 text-indigo-600", "PRIMARY", 4),
            ("Accommodation", "/accommodation", "Hotel", "bg-amber-100 text-amber-600", "PRIMARY", 5),
            ("Food & Dining", "/food", "Utensils", "bg-orange-100 text-orange-600", "PRIMARY", 6),
            ("Transport", "/transport", "Bus", "bg-yellow-100 text-yellow-600", "PRIMARY", 7),
            ("Contacts", "/contacts", "Phone", "bg-rose-100 text-rose-600", "PRIMARY", 8),
            ("Emergency", "/emergency", "AlertTriangle", "bg-red-100 text-red-600", "PRIMARY", 9),
            ("Rules & Guidelines", "/rules", "BookOpen", "bg-purple-100 text-purple-600", "PRIMARY", 10),
            ("Gallery", "/gallery", "Image", "bg-pink-100 text-pink-600", "PRIMARY", 11),
            ("Feedback", "/feedback", "MessageSquare", "bg-fuchsia-100 text-fuchsia-600", "PRIMARY", 12),
        ]
        for label, path, icon, colors, sec, order in ql_rows:
            session.add(
                QuickLink(
                    label=label, path=path, icon_name=icon,
                    color_classes=colors, section=sec, is_enabled=True, display_order=order,
                )
            )

    # 12. Tourist Places (9 places from Discover.tsx)
    if not await session.scalar(select(TouristPlace.id).limit(1)):
        places_rows = [
            ("Arulmigu Thiru Ardhanareeswarar Temple", "9VFX+36 Tiruchengode, Tamil Nadu", "Morning: 6:00 AM – 2:00 PM\nEvening: 3:00 PM – 7:00 PM", "Famous hilltop temple dedicated to Lord Shiva in his Ardhanareeswarar form. Known for unique architecture and spiritual significance.", "/ardhanareeswarar_temple.webp", "https://www.google.com/maps/search/?api=1&query=9VFX%2B36+Tiruchengode%2C+Tamil+Nadu", 1),
            ("Kodiveri Dam & Waterfalls", "F7FW+6HC Oddarpalayam, Tamil Nadu", "Daily: 8:00 AM – 6:00 PM", "Beautiful dam and waterfalls surrounded by lush greenery. A popular picnic spot with scenic views and flowing water.", "/kodiveri_dam.webp", "https://www.google.com/maps/search/?api=1&query=F7FW%2B6HC+Oddarpalayam%2C+Tamil+Nadu", 2),
            ("Yercaud", "Salem District, Tamil Nadu", "Always Open", "A popular hill station known for its pleasant climate and natural beauty, featuring attractions like Yercaud Lake, Lady's Seat, and botanical gardens.", "/yercaud.webp", "https://www.google.com/maps/search/?api=1&query=Yercaud+Tamil+Nadu", 3),
            ("Bhavani Kooduthurai", "Bhavani, Erode, Tamil Nadu", "Morning: 6:00 AM – 1:00 PM\nEvening: 4:00 PM – 8:00 PM", "The sacred confluence of Rivers Bhavani, Cauvery, and Amudha. A spiritually significant spot often called the Triveni Sangam of the South.", "/bhavani_kooduthurai.webp", "https://www.google.com/maps/search/?api=1&query=Bhavani+Kooduthurai", 4),
            ("Namakkal Anjaneyar Temple", "Namakkal, Tamil Nadu", "Morning: 6:30 AM – 1:00 PM\nEvening: 4:30 PM – 9:00 PM", "A renowned Digambara Anjaneyar temple featuring a colossal 18-foot tall Hanuman statue carved from a single stone, standing open to the sky.", "/namakkal_anjaneyar.jpg", "https://www.google.com/maps/search/?api=1&query=Namakkal+Anjaneyar+Temple", 5),
            ("VOC Park", "VOC Park & Zoo, Erode, Tamil Nadu, India", "Morning: 9:00 AM – 1:00 PM\nEvening: 3:00 PM – 6:30 PM\n(Closed on Tuesdays)", "A popular recreational park and zoo in Erode featuring diverse flora and fauna, perfect for family outings and nature enthusiasts.", "/voc_park.jpg", "https://www.google.com/maps/search/?api=1&query=VOC+Park+Zoo+Erode+Tamil+Nadu", 6),
            ("Vellode Bird Sanctuary", "Vadamugam Vellode, Tamil Nadu 638112", "Daily: 9:00 AM – 5:00 PM", "A serene bird sanctuary spread over 77 acres, home to diverse avian species. An ideal spot for bird watching and nature photography.", "/vellode_bird.webp", "https://www.google.com/maps/search/?api=1&query=Vellode+Bird+Sanctuary+Vadamugam+Tamil+Nadu", 7),
            ("Sathyamangalam Wildlife Sanctuary", "Nature preserve in Talamalai R.F., Tamil Nadu", "Daily: 6:00 AM – 6:00 PM", "A significant tiger reserve and wildlife sanctuary known for its rich biodiversity, housing elephants, tigers, leopards, and other wildlife in their natural habitat.", "/sathyamangalam.jpg", "https://www.google.com/maps/search/?api=1&query=Sathyamangalam+Wildlife+Sanctuary+Tamil+Nadu", 8),
            ("Bhavanisagar Dam", "Bhavanisagar, Erode, Tamil Nadu, India", "Daily: 8:30 AM – 5:30 PM", "One of the world's largest earthen dams constructed across the Bhavani River. The adjacent park and garden offer a scenic environment for visitors.", "/bhavanisagar_dam.webp", "https://www.google.com/maps/search/?api=1&query=Bhavanisagar+Dam+Erode+Tamil+Nadu", 9),
        ]
        for r in places_rows:
            session.add(
                TouristPlace(
                    name=r[0], location=r[1], timings=r[2], description=r[3],
                    image_url=r[4], map_link=r[5], display_order=r[6],
                )
            )

    # 13. Initial Announcements & Gallery Defaults
    if not await session.scalar(select(Announcement.id).limit(1)):
        session.add_all(
            [
                Announcement(
                    title="Welcome to KSRCT — South Zone Men's Cricket 2026-27",
                    message="K.S. Rangasamy College of Technology and Anna University Sports Board welcome all 142 participating universities! Managers' Meeting on 16.12.2026 at 11:00 AM (Conference Hall) & Inaugural Function at 4:00 PM.",
                    announcement_type="important",
                    is_pinned=True,
                    is_published=True,
                ),
                Announcement(
                    title="Daily Ground & Transport Update",
                    message="Matches commence 17.12.2026 across Forenoon (8:00 AM) and Afternoon (1:00 PM) sessions. Teams must report 45 minutes prior to match start.",
                    announcement_type="info",
                    is_pinned=False,
                    is_published=True,
                ),
            ]
        )

    if not await session.scalar(select(GalleryItem.id).limit(1)):
        session.add_all(
            [
                GalleryItem(category="opening", caption="Opening Ceremony & March Past", image_url="https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=800&q=80", thumbnail_url="https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=400&q=80", display_order=1),
                GalleryItem(category="matches", caption="Match Day Action", image_url="https://images.unsplash.com/photo-1624526267942-ab0ff8a3e972?w=800&q=80", thumbnail_url="https://images.unsplash.com/photo-1624526267942-ab0ff8a3e972?w=400&q=80", display_order=1),
                GalleryItem(category="awards", caption="Championship Trophy Presentation", image_url="https://images.unsplash.com/photo-1593341646782-e0b495cffd32?w=800&q=80", thumbnail_url="https://images.unsplash.com/photo-1593341646782-e0b495cffd32?w=400&q=80", display_order=1),
            ]
        )

    await session.commit()
    return {"teams": len(teams_by_name), "matches": len(matches_by_num)}


async def main() -> None:
    settings = get_settings()
    engine = build_engine(settings)
    factory = build_session_factory(engine)
    async with factory() as session:
        counts = await seed_all(session)
        print(f"Seeded tournament successfully: {counts}")
    await engine.dispose()


if __name__ == "__main__":
    asyncio.run(main())
