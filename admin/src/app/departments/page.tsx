'use client';

import React, { useEffect, useState } from 'react';
import { Plus, Power, Building2 } from 'lucide-react';
import AdminShell from '@/components/AdminShell';
import api from '@/lib/api';

interface Department {
  id: string;
  code: string;
  name: string;
  isActive: boolean;
  _count: { users: number; societies: number; events: number };
}

export default function DepartmentsPage() {
  const [departments, setDepartments] = useState<Department[]>([]);
  const [code, setCode] = useState('');
  const [name, setName] = useState('');
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  const fetchDepartments = async () => {
    try {
      const res = await api.get('/admin/departments');
      setDepartments(res.data.departments);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchDepartments();
  }, []);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setSaving(true);
    try {
      await api.post('/admin/departments', { code, name });
      setCode('');
      setName('');
      await fetchDepartments();
    } catch (err: any) {
      setError(err.response?.data?.message || 'Failed to add department');
    } finally {
      setSaving(false);
    }
  };

  const handleToggle = async (id: string) => {
    await api.patch(`/admin/departments/${id}/toggle`);
    await fetchDepartments();
  };

  return (
    <AdminShell
      title="Academic Departments"
      subtitle="Manage university faculties and department tags for student onboarding & filtering"
    >
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Left 3D Form Card */}
        <div className="card-3d p-6 h-fit">
          <div className="flex items-center gap-2.5 mb-4">
            <div className="w-9 h-9 rounded-xl bg-[#7a9e9f] text-white flex items-center justify-center shadow">
              <Building2 className="w-4 h-4" />
            </div>
            <h3 className="text-lg font-bold text-[#38484b]">Add Department</h3>
          </div>

          {error && (
            <div className="mb-3 p-3 rounded-xl bg-red-50 border border-red-200 text-red-700 text-xs">
              {error}
            </div>
          )}

          <form onSubmit={handleCreate} className="space-y-4">
            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Department Code
              </label>
              <input
                type="text"
                required
                maxLength={10}
                value={code}
                onChange={(e) => setCode(e.target.value.toUpperCase())}
                placeholder="e.g., AI or PHY"
                className="input-3d w-full px-3.5 py-2.5 text-sm uppercase"
              />
            </div>

            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Full Department Name
              </label>
              <input
                type="text"
                required
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="e.g., Artificial Intelligence"
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              />
            </div>

            <button
              type="submit"
              disabled={saving}
              className="btn-3d w-full py-2.5 px-4 flex items-center justify-center gap-2 text-sm cursor-pointer"
            >
              <Plus className="w-4 h-4" />
              {saving ? 'Adding...' : 'Register Department'}
            </button>
          </form>
        </div>

        {/* Right 3D Table */}
        <div className="card-3d p-6 lg:col-span-2 overflow-x-auto">
          <h3 className="text-lg font-bold text-[#38484b] mb-4">
            Registered Departments ({departments.length})
          </h3>

          {loading ? (
            <p className="text-sm text-[#4f6367]">Loading departments...</p>
          ) : (
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="border-b-2 border-[#b8d8d8] text-xs uppercase text-[#4f6367]">
                  <th className="py-3 px-3">Code</th>
                  <th className="py-3 px-3">Department Name</th>
                  <th className="py-3 px-3">Stats</th>
                  <th className="py-3 px-3">Status</th>
                  <th className="py-3 px-3 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#e2efef] text-sm">
                {departments.map((d) => (
                  <tr key={d.id} className="hover:bg-[#f4f9f9]">
                    <td className="py-3.5 px-3 font-extrabold text-[#38484b]">{d.code}</td>
                    <td className="py-3.5 px-3 font-medium">{d.name}</td>
                    <td className="py-3.5 px-3 text-xs text-[#4f6367]">
  {d._count.users} Students • {d._count.societies} Societies
</td>
                    <td className="py-3.5 px-3">
                      <span
                        className={`px-2.5 py-1 rounded-full text-xs font-bold ${
                          d.isActive
                            ? 'bg-[#b8d8d8]/60 text-[#38484b]'
                            : 'bg-red-100 text-red-700'
                        }`}
                      >
                        {d.isActive ? 'Active' : 'Archived'}
                      </span>
                    </td>
                    <td className="py-3.5 px-3 text-right">
                      <button
                        onClick={() => handleToggle(d.id)}
                        className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold bg-[#eef5f5] hover:bg-[#b8d8d8] text-[#38484b] transition cursor-pointer"
                      >
                        <Power className="w-3.5 h-3.5" />
                        {d.isActive ? 'Archive' : 'Activate'}
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      </div>
    </AdminShell>
  );
}