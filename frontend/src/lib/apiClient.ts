export const API_BASE_URL = (import.meta.env.VITE_API_BASE_URL || "/api/v1").replace(/\/$/, "");
export const MEDIA_BASE_URL = (import.meta.env.VITE_MEDIA_BASE_URL || "").replace(/\/$/, "");

export function resolveMediaUrl(url?: string | null): string {
  if (!url) return "";
  if (url.startsWith("http://") || url.startsWith("https://") || url.startsWith("data:")) {
    return url;
  }
  if (url.startsWith("/media/") && MEDIA_BASE_URL) {
    return `${MEDIA_BASE_URL}${url}`;
  }
  return url;
}

export interface ApiUser {
  id: string;
  email: string;
  full_name: string;
  role: "SUPER_ADMIN" | "TOURNAMENT_ADMIN" | "SCORER";
  assigned_venue_id: string | null;
  is_active: boolean;
}

export class ApiError extends Error {
  status: number;
  code: string;
  requestId?: string;
  details?: unknown;

  constructor(status: number, code: string, message: string, requestId?: string, details?: unknown) {
    super(message);
    this.name = "ApiError";
    this.status = status;
    this.code = code;
    this.requestId = requestId;
    this.details = details;
  }
}

let inMemoryAccessToken: string | null = null;
let inMemoryRefreshToken: string | null = null;
let refreshPromise: Promise<string | null> | null = null;
const authSubscribers = new Set<(user: ApiUser | null) => void>();
let currentUserCache: ApiUser | null = null;

export function getAccessToken(): string | null {
  return inMemoryAccessToken;
}

export function getCachedAuthUser(): ApiUser | null {
  return currentUserCache;
}

export function setAuthTokens(
  accessToken: string | null,
  refreshToken: string | null,
  user: ApiUser | null
): void {
  inMemoryAccessToken = accessToken;
  inMemoryRefreshToken = refreshToken;
  currentUserCache = user;
  authSubscribers.forEach((cb) => cb(user));
}

export function subscribeAuthChanges(cb: (user: ApiUser | null) => void): () => void {
  authSubscribers.add(cb);
  return () => authSubscribers.delete(cb);
}

async function performSingleFlightRefresh(): Promise<string | null> {
  if (refreshPromise) return refreshPromise;

  refreshPromise = (async () => {
    try {
      const resp = await fetch(`${API_BASE_URL}/auth/refresh`, {
        method: "POST",
        credentials: "include",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(
          inMemoryRefreshToken ? { refresh_token: inMemoryRefreshToken } : {}
        ),
      });
      if (!resp.ok) {
        setAuthTokens(null, null, null);
        return null;
      }
      const json = await resp.json();
      const payload = json && "data" in json ? json.data : json;
      if (payload?.access_token) {
        setAuthTokens(payload.access_token, payload.refresh_token ?? null, payload.user ?? null);
        return payload.access_token as string;
      }
      setAuthTokens(null, null, null);
      return null;
    } catch {
      return null;
    } finally {
      refreshPromise = null;
    }
  })();

  return refreshPromise;
}

export async function trySilentRefresh(): Promise<ApiUser | null> {
  const token = await performSingleFlightRefresh();
  return token ? currentUserCache : null;
}

export interface RequestOptions {
  method?: "GET" | "POST" | "PATCH" | "DELETE";
  body?: unknown;
  formData?: FormData;
  signal?: AbortSignal;
  idempotencyKey?: string;
  timeoutMs?: number;
  skipAuthRefresh?: boolean;
}

export async function apiRequest<T>(path: string, options: RequestOptions = {}): Promise<T> {
  const method = options.method || "GET";
  const timeoutMs = options.timeoutMs ?? (options.formData ? 30_000 : 10_000);
  const timeoutController = new AbortController();
  const timer = setTimeout(
    () => timeoutController.abort(new DOMException("Request timed out", "TimeoutError")),
    timeoutMs
  );

  const onExternalAbort = () =>
    timeoutController.abort(
      options.signal?.reason ?? new DOMException("Request was cancelled", "AbortError")
    );
  if (options.signal?.aborted) {
    onExternalAbort();
  } else {
    options.signal?.addEventListener("abort", onExternalAbort);
  }

  const executeFetch = async (token: string | null): Promise<Response> => {
    const headers: Record<string, string> = {};
    if (token) {
      headers["Authorization"] = `Bearer ${token}`;
    }
    if (!options.formData && options.body !== undefined) {
      headers["Content-Type"] = "application/json";
    }
    if (method === "POST") {
      headers["Idempotency-Key"] =
        options.idempotencyKey ||
        (typeof crypto !== "undefined" && "randomUUID" in crypto
          ? crypto.randomUUID()
          : `idemp-${Date.now()}-${Math.random().toString(36).slice(2)}`);
    }

    return fetch(`${API_BASE_URL}${path}`, {
      method,
      credentials: "include",
      headers,
      body: options.formData
        ? options.formData
        : options.body !== undefined
        ? JSON.stringify(options.body)
        : undefined,
      signal: timeoutController.signal,
    });
  };

  try {
    let resp = await executeFetch(inMemoryAccessToken);

    if (resp.status === 401 && !options.skipAuthRefresh && !path.startsWith("/auth/")) {
      const refreshedToken = await performSingleFlightRefresh();
      if (refreshedToken) {
        resp = await executeFetch(refreshedToken);
      }
    }

    if (resp.status === 204) {
      return undefined as T;
    }

    const isJson = (resp.headers.get("content-type") || "").includes("application/json");
    const json = isJson ? await resp.json() : null;

    if (!resp.ok) {
      const errObj = json?.error;
      throw new ApiError(
        resp.status,
        errObj?.code || `HTTP_${resp.status}`,
        errObj?.message || `Request failed with status ${resp.status}`,
        errObj?.request_id,
        errObj?.details
      );
    }

    return (json && "data" in json ? json.data : json) as T;
  } finally {
    clearTimeout(timer);
    options.signal?.removeEventListener("abort", onExternalAbort);
  }
}
