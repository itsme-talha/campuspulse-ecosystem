'use client';

import React, { createContext, useContext, useEffect, useState } from 'react';
import { onAuthStateChanged, signOut, User as FirebaseUser } from 'firebase/auth';
import { useRouter, usePathname } from 'next/navigation';
import { auth } from '@/lib/firebase';
import api from '@/lib/api';

interface AdminUser {
  id: string;
  fullName: string;
  email: string;
  role: 'ADMIN' | 'COORDINATOR' | 'STUDENT';
}

interface AuthContextType {
  admin: AdminUser | null;
  loading: boolean;
  logout: () => Promise<void>;
}

const AuthContext = createContext<AuthContextType>({
  admin: null,
  loading: true,
  logout: async () => {},
});

export const AuthProvider = ({ children }: { children: React.ReactNode }) => {
  const [admin, setAdmin] = useState<AdminUser | null>(null);
  const [loading, setLoading] = useState(true);
  const router = useRouter();
  const pathname = usePathname();

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, async (fbUser: FirebaseUser | null) => {
      if (!fbUser) {
        setAdmin(null);
        setLoading(false);
        if (pathname !== '/login') router.push('/login');
        return;
      }

      try {
        const token = await fbUser.getIdToken();
        const res = await api.post(
          '/auth/sync',
          {},
          { headers: { Authorization: `Bearer ${token}` } }
        );

        const dbUser: AdminUser = res.data.user;
        if (dbUser.role !== 'ADMIN') {
          await signOut(auth);
          setAdmin(null);
          alert('Access Denied: Super Admin privileges required.');
          router.push('/login');
          return;
        }

        setAdmin(dbUser);
        if (pathname === '/login') router.push('/dashboard');
      } catch {
        await signOut(auth);
        setAdmin(null);
        if (pathname !== '/login') router.push('/login');
      } finally {
        setLoading(false);
      }
    });

    return () => unsubscribe();
  }, [pathname, router]);

  const logout = async () => {
    await signOut(auth);
    setAdmin(null);
    router.push('/login');
  };

  return (
    <AuthContext.Provider value={{ admin, loading, logout }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAdminAuth = () => useContext(AuthContext);