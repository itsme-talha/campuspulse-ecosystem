'use client';

import React from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  LayoutDashboard,
  Building2,
  Users,
  ShieldCheck,
  CalendarRange,
  GraduationCap,
  ScrollText,
  LogOut,
  Sparkles,
} from 'lucide-react';
import { useAdminAuth } from '@/context/AuthContext';

const navItems = [
  { href: '/dashboard', label: 'Executive Overview', icon: LayoutDashboard },
  { href: '/departments', label: 'Departments', icon: Building2 },
  { href: '/societies', label: 'Societies Registry', icon: Sparkles },
  { href: '/coordinators', label: 'Coordinators', icon: ShieldCheck },
  { href: '/events', label: 'Global Events', icon: CalendarRange },
  { href: '/students', label: 'Students Directory', icon: GraduationCap },
  { href: '/audit-logs', label: 'Audit Trail', icon: ScrollText },
];

export default function AdminShell({
  title,
  subtitle,
  action,
  children,
}: {
  title: string;
  subtitle?: string;
  action?: React.ReactNode;
  children: React.ReactNode;
}) {
  const pathname = usePathname();
  const { admin, loading, logout } = useAdminAuth();

  if (loading || !admin) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="card-3d px-8 py-6 flex items-center gap-3 text-[#4f6367] font-semibold">
          <div className="w-5 h-5 border-2 border-[#7a9e9f] border-t-transparent rounded-full animate-spin" />
          Verifying Super Admin Session...
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen flex p-4 gap-5">
      {/* 3D Floating Slate Sidebar */}
      <aside
        className="w-72 shrink-0 rounded-2xl p-5 flex flex-col justify-between text-white"
        style={{
          background: 'linear-gradient(165deg, #4f6367 0%, #38484b 100%)',
          boxShadow: '0 20px 40px -10px rgba(56, 72, 75, 0.45), inset 0 1px 1px rgba(255,255,255,0.2)',
        }}
      >
        <div>
          {/* Brand Header */}
          <div className="flex items-center gap-3 px-2 pb-6 border-b border-white/15">
            <div
              className="w-11 h-11 rounded-xl flex items-center justify-center font-extrabold text-lg text-[#38484b]"
              style={{
                background: 'linear-gradient(145deg, #d4ecec 0%, #b8d8d8 100%)',
                boxShadow: '0 6px 14px rgba(0,0,0,0.25), inset 0 1px 1px #fff',
              }}
            >
              CP
            </div>
            <div>
              <h1 className="font-bold text-lg tracking-tight leading-tight">CampusPulse</h1>
              <span className="text-[11px] uppercase tracking-widest text-[#b8d8d8] font-semibold">
                Super Admin Console
              </span>
            </div>
          </div>

          {/* Navigation Links */}
          <nav className="mt-6 space-y-1.5">
            {navItems.map((item) => {
              const Icon = item.icon;
              const active = pathname === item.href;
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  className={`flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-medium transition-all ${
                    active
                      ? 'bg-[#7a9e9f] text-white shadow-lg shadow-black/20 border-t border-white/30'
                      : 'text-[#d8e9e9] hover:bg-white/10 hover:text-white'
                  }`}
                >
                  <Icon className="w-4 h-4 shrink-0" />
                  {item.label}
                </Link>
              );
            })}
          </nav>
        </div>

        {/* Bottom Admin Profile & Logout */}
        <div className="pt-4 border-t border-white/15">
          <div className="px-3 py-2.5 rounded-xl bg-black/15 mb-3">
            <p className="text-xs font-semibold text-white truncate">{admin.fullName}</p>
            <p className="text-[11px] text-[#b8d8d8] truncate">{admin.email}</p>
          </div>
          <button
            onClick={logout}
            className="w-full flex items-center justify-center gap-2 py-2.5 px-3 rounded-xl bg-white/10 hover:bg-red-500/80 text-white text-sm font-medium transition cursor-pointer"
          >
            <LogOut className="w-4 h-4" />
            Sign Out
          </button>
        </div>
      </aside>

      {/* Main Content Area */}
      <main className="flex-1 flex flex-col gap-5 overflow-x-hidden">
        {/* Top 3D Header Bar */}
        <header className="card-3d px-7 py-5 flex flex-wrap items-center justify-between gap-4">
          <div>
            <h2 className="text-2xl font-bold text-[#38484b] tracking-tight">{title}</h2>
            {subtitle && <p className="text-sm text-[#4f6367]/80 mt-0.5">{subtitle}</p>}
          </div>
          {action && <div>{action}</div>}
        </header>

        {/* Page Body */}
        <div className="flex-1">{children}</div>
      </main>
    </div>
  );
}