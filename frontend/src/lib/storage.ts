/**
 * Safely reads and parses a JSON value from localStorage.
 * Falls back cleanly if storage is unavailable or contains corrupt JSON.
 */
export function safeGetJSON<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(key);
    if (raw === null) return fallback;
    return JSON.parse(raw) as T;
  } catch {
    return fallback;
  }
}

/**
 * Safely serializes and writes a JSON value to localStorage.
 * Handles QuotaExceededError and restricted-storage environments without crashing.
 */
export function safeSetJSON(key: string, value: unknown): boolean {
  try {
    localStorage.setItem(key, JSON.stringify(value));
    return true;
  } catch {
    return false;
  }
}
