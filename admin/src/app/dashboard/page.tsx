'use client';

import React, { useEffect, useState } from 'react';
import {
  GraduationCap,
  Sparkles,
  CalendarRange,
  TrendingUp,
  ShieldCheck,
  Clock,
} from 'lucide-react';
import AdminShell from '@/components/AdminShell';
import api from '@/lib/api';

interface DashboardData {
  stats: {
    totalStudents: number;
    activeSocieties: number;
    totalCoordinators: number;
    totalEvents: number;
    totalRsvps: number;
    turnoutRate: number;
  };
  eventsByDept: Array<{
    code: string;
    name: string;
    _count: { events: number; users: number };
  }>;
  recentLogs: Array<{
    id: string;
    action: string;
    entityType: string;
    createdAt: string;
    actor: { fullName: string };
  }>;
}

export default function DashboardPage() {
  const [data, setData] = useState<DashboardData | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api
      .get('/admin/stats')
      .then((res) => setData(res.data))
      .catch((err) => console.error('Stats error:', err))
      .finally(() => setLoading(false));
  }, []);

  const kpis = data
    ? [
        {
          label: 'Registered Students',
          value: data.stats.totalStudents,
          icon: GraduationCap,
          accent: '#7a9e9f',
        },
        {
          label: 'Active Societies',
          value: data.stats.activeSocieties,
          icon: Sparkles,
          accent: '#4f6367',
        },
        {
          label: 'Verified Coordinators',
          value: data.stats.totalCoordinators,
          icon: ShieldCheck,
          accent: '#638889',
        },
        {
          label: 'Published Events',
          value: data.stats.totalEvents,
          icon: CalendarRange,
          accent: '#4f6367',
        },
        {
          label: 'Turnout Rate',
          value: `${data.stats.turnoutRate}%`,
          icon: TrendingUp,
          accent: '#7a9e9f',
        },
      ]
    : [];

  const maxDeptEvents = Math.max(
    1,
    ...(data?.eventsByDept.map((d) => d._count.events) || [1])
  );

  return (
    <AdminShell
      title="Executive Overview"
      subtitle="Real-time campus engagement, society governance, and attendance telemetry"
    >
      {loading || !data ? (
        <div className="card-3d p-10 text-center text-[#4f6367] font-medium">
          Loading campus telemetry...
        </div>
      ) : (
        <div className="space-y-6">
          {/* Top 5 Tactile 3D KPI Cards */}
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
            {kpis.map((item) => {
              const Icon = item.icon;
              return (
                <div key={item.label} className="card-3d card-3d-hover p-5">
                  <div className="flex items-center justify-between mb-3">
                    <span className="text-xs font-bold uppercase tracking-wider text-[#4f6367]/80">
                      {item.label}
                    </span>
                    <div
                      className="w-9 h-9 rounded-xl flex items-center justify-center text-white shadow-md"
                      style={{ backgroundColor: item.accent }}
                    >
                      <Icon className="w-4 h-4" />
                    </div>
                  </div>
                  <p className="text-3xl font-extrabold text-[#263235]">{item.value}</p>
                </div>
              );
            })}
          </div>

          {/* Middle 2-Column Analytics + Recent Audit Trail */}
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            {/* Department Activity Chart (2 Cols) */}
            <div className="card-3d p-6 lg:col-span-2">
              <h3 className="text-lg font-bold text-[#38484b] mb-1">
                Departmental Event & Student Distribution
              </h3>
              <p className="text-xs text-[#4f6367] mb-6">
                Comparison of total events hosted vs. registered students per academic department
              </p>

              <div className="space-y-4">
                {data.eventsByDept.map((dept) => {
                  const pct = Math.round((dept._count.events / maxDeptEvents) * 100);
                  return (
                    <div key={dept.code} className="space-y-1.5">
                      <div className="flex justify-between text-xs font-semibold text-[#38484b]">
                        <span>
                          <span className="px-2 py-0.5 rounded bg-[#b8d8d8]/60 text-[#38484b] mr-2">
                            {dept.code}
                          </span>
                          {dept.name}
                        </span>
                        <span className="text-[#4f6367]">
                          {dept._count.events} Events • {dept._count.users} Students
                        </span>
                      </div>
                      <div className="w-full h-3 rounded-full bg-[#e3efef] overflow-hidden shadow-inner">
                        <div
                          className="h-full rounded-full transition-all duration-500"
                          style={{
                            width: `${Math.max(pct, 6)}%`,
                            background: 'linear-gradient(90deg, #7a9e9f 0%, #4f6367 100%)',
                          }}
                        />
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>

            {/* Recent Governance Audit Trail (1 Col) */}
            <div className="card-3d p-6">
              <h3 className="text-lg font-bold text-[#38484b] mb-1">Recent Audit Trail</h3>
              <p className="text-xs text-[#4f6367] mb-4">Latest Super Admin actions</p>

              {data.recentLogs.length === 0 ? (
                <p className="text-xs text-[#4f6367]/70 py-8 text-center">
                  No governance logs recorded yet.
                </p>
              ) : (
                <div className="space-y-3">
                  {data.recentLogs.map((log) => (
                    <div
                      key={log.id}
                      className="p-3 rounded-xl bg-[#f4f9f9] border border-[#b8d8d8]/70 flex items-start justify-between gap-2"
                    >
                      <div>
                        <span className="text-[11px] font-bold px-2 py-0.5 rounded bg-[#4f6367] text-white">
                          {log.action}
                        </span>
                        <p className="text-xs text-[#38484b] font-medium mt-1">
                          by {log.actor.fullName}
                        </p>
                      </div>
                      <span className="text-[10px] text-[#4f6367] flex items-center gap-1 shrink-0">
                        <Clock className="w-3 h-3" />
                        {new Date(log.createdAt).toLocaleDateString()}
                      </span>
                    </div>
                  ))}
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </AdminShell>
  );
}