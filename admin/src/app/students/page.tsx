'use client';

import React, { useEffect, useState } from 'react';
import { Search, Power } from 'lucide-react';
import AdminShell from '@/components/AdminShell';
import api from '@/lib/api';

interface Student {
  id: string;
  fullName: string;
  email: string;
  rollNumber: string | null;
  semester: number | null;
  isActive: boolean;
  department: { code: string; name: string } | null;
  _count: { rsvps: number };
}

export default function StudentsDirectoryPage() {
  const [students, setStudents] = useState<Student[]>([]);
  const [search, setSearch] = useState('');

  const loadStudents = async (q = '') => {
    const res = await api.get(`/admin/students?search=${encodeURIComponent(q)}`);
    setStudents(res.data.students);
  };

  useEffect(() => {
    loadStudents();
  }, []);

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    loadStudents(search);
  };

  const handleToggle = async (id: string) => {
    await api.patch(`/admin/users/${id}/status`);
    await loadStudents(search);
  };

  return (
    <AdminShell
      title="Students Directory"
      subtitle="Search registered university students and manage platform access"
      action={
        <form onSubmit={handleSearch} className="flex items-center gap-2">
          <div className="relative">
            <Search className="w-4 h-4 text-[#7a9e9f] absolute left-3 top-2.5" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Name, Roll No, Email..."
              className="input-3d pl-9 pr-3 py-2 text-xs w-56"
            />
          </div>
          <button type="submit" className="btn-3d px-4 py-2 text-xs cursor-pointer">
            Search
          </button>
        </form>
      }
    >
      <div className="card-3d p-6 overflow-x-auto">
        <table className="w-full text-left border-collapse">
          <thead>
            <tr className="border-b-2 border-[#b8d8d8] text-xs uppercase text-[#4f6367]">
              <th className="py-3 px-3">Student</th>
              <th className="py-3 px-3">Roll Number</th>
              <th className="py-3 px-3">Department & Sem</th>
              <th className="py-3 px-3">RSVPs</th>
              <th className="py-3 px-3">Status</th>
              <th className="py-3 px-3 text-right">Action</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[#e2efef] text-sm">
            {students.map((s) => (
              <tr key={s.id} className="hover:bg-[#f4f9f9]">
                <td className="py-3.5 px-3">
                  <p className="font-bold text-[#263235]">{s.fullName}</p>
                  <p className="text-xs text-[#4f6367]">{s.email}</p>
                </td>
                <td className="py-3.5 px-3 font-mono text-xs font-semibold text-[#38484b]">
                  {s.rollNumber || '—'}
                </td>
                <td className="py-3.5 px-3 text-xs text-[#4f6367]">
                  {s.department ? `${s.department.code} (Sem ${s.semester || '-'})` : 'Not Set'}
                </td>
                <td className="py-3.5 px-3 text-xs font-bold">{s._count.rsvps}</td>
                <td className="py-3.5 px-3">
                  <span
                    className={`px-2.5 py-1 rounded-full text-xs font-bold ${
                      s.isActive
                        ? 'bg-[#b8d8d8]/60 text-[#38484b]'
                        : 'bg-red-100 text-red-700'
                    }`}
                  >
                    {s.isActive ? 'Active' : 'Suspended'}
                  </span>
                </td>
                <td className="py-3.5 px-3 text-right">
                  <button
                    onClick={() => handleToggle(s.id)}
                    className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs font-semibold bg-[#eef5f5] hover:bg-[#b8d8d8] text-[#38484b] transition cursor-pointer"
                  >
                    <Power className="w-3.5 h-3.5" />
                    {s.isActive ? 'Suspend' : 'Restore'}
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </AdminShell>
  );
}