'use client';

import React, { useEffect, useState } from 'react';
import { Pin, Trash2, Calendar, MapPin, Users } from 'lucide-react';
import AdminShell from '@/components/AdminShell';
import api from '@/lib/api';

interface AdminEvent {
  id: string;
  title: string;
  category: string;
  venue: string;
  eventDate: string;
  rsvpCount: number;
  maxCapacity: number | null;
  isPinned: boolean;
  status: string;
  society: { name: string };
  department: { code: string } | null;
}

export default function GlobalEventsPage() {
  const [events, setEvents] = useState<AdminEvent[]>([]);
  const [loading, setLoading] = useState(true);

  const loadEvents = async () => {
    try {
      const res = await api.get('/admin/events');
      setEvents(res.data.events);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadEvents();
  }, []);

  const handleTogglePin = async (id: string) => {
    await api.patch(`/admin/events/${id}/pin`);
    await loadEvents();
  };

  const handleDelete = async (id: string, title: string) => {
    if (!confirm(`Permanently remove "${title}"?`)) return;
    await api.delete(`/admin/events/${id}`);
    await loadEvents();
  };

  return (
    <AdminShell
      title="Global Events & Notices"
      subtitle="Pin urgent university-wide announcements to the mobile top carousel or moderate posts"
    >
      <div className="card-3d p-6 overflow-x-auto">
        {loading ? (
          <p className="text-sm text-[#4f6367]">Loading campus events...</p>
        ) : events.length === 0 ? (
          <p className="text-sm text-[#4f6367] py-10 text-center">
            No events published yet. Coordinators will publish events from the mobile app.
          </p>
        ) : (
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b-2 border-[#b8d8d8] text-xs uppercase text-[#4f6367]">
                <th className="py-3 px-3">Event / Notice</th>
                <th className="py-3 px-3">Organizer & Dept</th>
                <th className="py-3 px-3">Schedule & Venue</th>
                <th className="py-3 px-3">RSVPs</th>
                <th className="py-3 px-3 text-right">Moderation</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#e2efef] text-sm">
              {events.map((ev) => (
                <tr key={ev.id} className="hover:bg-[#f4f9f9]">
                  <td className="py-3.5 px-3">
                    <div className="flex items-center gap-2">
                      {ev.isPinned && (
                        <span className="px-2 py-0.5 rounded bg-amber-100 text-amber-800 text-[10px] font-extrabold uppercase">
                          Pinned
                        </span>
                      )}
                      <span className="text-[11px] font-bold px-2 py-0.5 rounded bg-[#b8d8d8]/60 text-[#38484b]">
                        {ev.category}
                      </span>
                    </div>
                    <p className="font-bold text-[#263235] mt-1">{ev.title}</p>
                  </td>
                  <td className="py-3.5 px-3">
                    <p className="font-semibold text-xs text-[#38484b]">{ev.society.name}</p>
                    <p className="text-[11px] text-[#7a9e9f]">
                      {ev.department ? `${ev.department.code} Only` : 'All Departments'}
                    </p>
                  </td>
                  <td className="py-3.5 px-3 text-xs text-[#4f6367] space-y-0.5">
                    <p className="flex items-center gap-1">
                      <Calendar className="w-3.5 h-3.5 text-[#7a9e9f]" />
                      {new Date(ev.eventDate).toLocaleDateString()}
                    </p>
                    <p className="flex items-center gap-1">
                      <MapPin className="w-3.5 h-3.5 text-[#7a9e9f]" />
                      {ev.venue}
                    </p>
                  </td>
                  <td className="py-3.5 px-3 text-xs font-bold text-[#38484b]">
                    <span className="inline-flex items-center gap-1">
                      <Users className="w-3.5 h-3.5 text-[#7a9e9f]" />
                      {ev.rsvpCount} {ev.maxCapacity ? `/ ${ev.maxCapacity}` : ''}
                    </span>
                  </td>
                  <td className="py-3.5 px-3 text-right space-x-2">
                    <button
                      onClick={() => handleTogglePin(ev.id)}
                      className={`inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs font-semibold transition cursor-pointer ${
                        ev.isPinned
                          ? 'bg-amber-100 text-amber-900 hover:bg-amber-200'
                          : 'bg-[#eef5f5] text-[#38484b] hover:bg-[#b8d8d8]'
                      }`}
                    >
                      <Pin className="w-3.5 h-3.5" />
                      {ev.isPinned ? 'Unpin' : 'Pin Urgent'}
                    </button>
                    <button
                      onClick={() => handleDelete(ev.id, ev.title)}
                      className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-50 hover:bg-red-100 text-red-700 transition cursor-pointer"
                    >
                      <Trash2 className="w-3.5 h-3.5" />
                      Remove
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>
    </AdminShell>
  );
}