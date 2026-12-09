import {
  apiRequest,
  getCachedAuthUser,
  setAuthTokens,
  type ApiUser,
} from "@/lib/apiClient";

export function isAdminAuthConfigured(): boolean {
  return true;
}

export function isAdminAuthenticated(): boolean {
  return getCachedAuthUser() !== null;
}

export async function loginStaff(
  email: string,
  password: string
): Promise<{ ok: boolean; user?: ApiUser; error?: string }> {
  try {
    const res = await apiRequest<{
      access_token: string;
      refresh_token: string;
      user: ApiUser;
    }>("/auth/login", {
      method: "POST",
      body: { email, password },
      skipAuthRefresh: true,
    });
    setAuthTokens(res.access_token, res.refresh_token, res.user);
    return { ok: true, user: res.user };
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : undefined;
    return {
      ok: false,
      error: message || "Invalid email or password",
    };
  }
}

export async function clearAdminSession(): Promise<void> {
  try {
    await apiRequest("/auth/logout", { method: "POST", skipAuthRefresh: true });
  } catch {
    // Ignore network failures on logout
  } finally {
    setAuthTokens(null, null, null);
  }
}
