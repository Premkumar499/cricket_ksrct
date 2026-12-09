// k6 Load & Spike Test Suite for SZIU Cricket 2026-27 FastAPI Backend
// Run: k6 run backend/tests/performance/load_test.js -e BASE_URL=http://localhost:8000
import http from "k6/http";
import { check, sleep } from "k6";

const BASE_URL = __ENV.BASE_URL || "http://localhost:8000";

export const options = {
  scenarios: {
    matchday_readers: {
      executor: "ramping-vus",
      startVUs: 5,
      stages: [
        { duration: "30s", target: 100 },
        { duration: "1m", target: 500 },
        { duration: "30s", target: 1000 },
        { duration: "20s", target: 0 },
      ],
    },
  },
  thresholds: {
    http_req_failed: ["rate<0.001"],       // < 0.1% error rate
    http_req_duration: ["p(95)<120", "p(99)<250"], // P95 < 120ms, P99 < 250ms
  },
};

export default function () {
  const endpoints = [
    "/api/v1/tournament/current",
    "/api/v1/matches",
    "/api/v1/standings",
    "/api/v1/teams",
    "/api/v1/venues",
    "/api/v1/announcements",
  ];

  const path = endpoints[Math.floor(Math.random() * endpoints.length)];
  const res = http.get(`${BASE_URL}${path}`);

  check(res, {
    "status is 200 or 304": (r) => r.status === 200 || r.status === 304,
    "has correlation X-Request-ID": (r) => Boolean(r.headers["X-Request-Id"] || r.headers["x-request-id"]),
  });

  // Conditional ETag revalidation check
  const etag = res.headers["ETag"] || res.headers["etag"];
  if (etag) {
    const condRes = http.get(`${BASE_URL}${path}`, {
      headers: { "If-None-Match": etag },
    });
    check(condRes, {
      "ETag revalidation returns 304": (r) => r.status === 304,
    });
  }

  sleep(Math.random() * 1.5 + 0.5);
}
