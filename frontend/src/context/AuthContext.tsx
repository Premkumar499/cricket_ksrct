import React, { createContext, useContext, useEffect, useState } from "react";
import {
  getCachedAuthUser,
  subscribeAuthChanges,
  trySilentRefresh,
  type ApiUser,
} from "@/lib/apiClient";
import { clearAdminSession, loginStaff } from "@/lib/adminAuth";

interface AuthContextValue {
  user: ApiUser | null;
  isAuthenticated: boolean;
  isInitializing: boolean;
  login: (email: string, password: string) => Promise<{ ok: boolean; error?: string }>;
  logout: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<ApiUser | null>(() => getCachedAuthUser());
  const [isInitializing, setIsInitializing] = useState(true);

  useEffect(() => {
    const unsubscribe = subscribeAuthChanges((nextUser) => {
      setUser(nextUser);
    });

    let active = true;
    trySilentRefresh().finally(() => {
      if (active) setIsInitializing(false);
    });

    return () => {
      active = false;
      unsubscribe();
    };
  }, []);

  const login = async (email: string, password: string) => {
    const res = await loginStaff(email, password);
    return { ok: res.ok, error: res.error };
  };

  const logout = async () => {
    await clearAdminSession();
  };

  return (
    <AuthContext.Provider
      value={{
        user,
        isAuthenticated: Boolean(user),
        isInitializing,
        login,
        logout,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error("useAuth must be used within an AuthProvider");
  }
  return ctx;
}
