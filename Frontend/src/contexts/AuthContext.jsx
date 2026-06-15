import { createContext, useContext, useMemo, useState } from 'react';

const TOKEN_KEY = 'nutripulse_token';
const ROLES_KEY  = 'nutripulse_roles';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [token, setToken] = useState(() => localStorage.getItem(TOKEN_KEY));
  const [roles, setRoles] = useState(() => {
    try {
      return JSON.parse(localStorage.getItem(ROLES_KEY) ?? '[]');
    } catch {
      return [];
    }
  });

  /** Call with the token AND the roles array returned by the API. */
  const login = (newToken, newRoles = []) => {
    localStorage.setItem(TOKEN_KEY, newToken);
    localStorage.setItem(ROLES_KEY, JSON.stringify(newRoles));
    setToken(newToken);
    setRoles(newRoles);
  };

  const logout = () => {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(ROLES_KEY);
    setToken(null);
    setRoles([]);
  };

  const value = useMemo(
    () => ({
      token,
      isAuthenticated: !!token,
      isAdmin: roles.includes('Admin'),
      login,
      logout,
    }),
    [token, roles],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export const useAuth = () => useContext(AuthContext);
