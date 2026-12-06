'use client';

import React, { useEffect, useState } from 'react';
import { Plus, Sparkles, Power, Users, Calendar } from 'lucide-react';
import AdminShell from '@/components/AdminShell';
import api from '@/lib/api';

interface Society {
  id: string;
  name: string;
  description: string;
  logoUrl: string | null;
  isActive: boolean;
  department: { code: string; name: string } | null;
  _count: { coordinators: number; events: number };
}

interface Department {
  id: string;
  code: string;
  name: string;
}

export default function SocietiesPage() {
  const [societies, setSocieties] = useState<Society[]>([]);
  const [departments, setDepartments] = useState<Department[]>([]);
  const [name, setName] = useState('');
  const [description, setDescription] = useState('');
  const [departmentId, setDepartmentId] = useState('');
  const [logoUrl, setLogoUrl] = useState('');
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  const loadData = async () => {
    const [socRes, deptRes] = await Promise.all([
      api.get('/admin/societies'),
      api.get('/admin/departments'),
    ]);
    setSocieties(socRes.data.societies);
    setDepartments(deptRes.data.departments);
  };

  useEffect(() => {
    loadData();
  }, []);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setSaving(true);
    try {
      await api.post('/admin/societies', {
        name,
        description,
        department_id: departmentId || null,
        logo_url: logoUrl.trim() || null,
      });
      setName('');
      setDescription('');
      setDepartmentId('');
      setLogoUrl('');
      await loadData();
    } catch (err: any) {
      setError(err.response?.data?.message || 'Failed to register society');
    } finally {
      setSaving(false);
    }
  };

  const handleToggle = async (id: string) => {
    await api.patch(`/admin/societies/${id}/toggle`);
    await loadData();
  };

  return (
    <AdminShell
      title="Societies Registry"
      subtitle="Register official university student societies and link them to academic departments"
    >
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Create Society 3D Card */}
        <div className="card-3d p-6 h-fit">
          <div className="flex items-center gap-2.5 mb-4">
            <div className="w-9 h-9 rounded-xl bg-[#4f6367] text-white flex items-center justify-center shadow">
              <Sparkles className="w-4 h-4" />
            </div>
            <h3 className="text-lg font-bold text-[#38484b]">Register Society</h3>
          </div>

          {error && (
            <div className="mb-3 p-3 rounded-xl bg-red-50 border border-red-200 text-red-700 text-xs">
              {error}
            </div>
          )}

          <form onSubmit={handleCreate} className="space-y-3.5">
            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Society Name
              </label>
              <input
                type="text"
                required
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="e.g., ACM Student Chapter"
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              />
            </div>

            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Parent Department (Optional)
              </label>
              <select
                value={departmentId}
                onChange={(e) => setDepartmentId(e.target.value)}
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              >
                <option value="">University-Wide (All Departments)</option>
                {departments.map((d) => (
                  <option key={d.id} value={d.id}>
                    {d.code} — {d.name}
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Logo URL (Optional)
              </label>
              <input
                type="url"
                value={logoUrl}
                onChange={(e) => setLogoUrl(e.target.value)}
                placeholder="https://..."
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              />
            </div>

            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Mission / Description
              </label>
              <textarea
                required
                rows={3}
                value={description}
                onChange={(e) => setDescription(e.target.value)}
                placeholder="Brief summary of society focus and activities..."
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              />
            </div>

            <button
              type="submit"
              disabled={saving}
              className="btn-3d w-full py-2.5 px-4 flex items-center justify-center gap-2 text-sm cursor-pointer"
            >
              <Plus className="w-4 h-4" />
              {saving ? 'Creating...' : 'Create Society'}
            </button>
          </form>
        </div>

        {/* Societies 3D Cards Grid */}
        <div className="lg:col-span-2 grid grid-cols-1 md:grid-cols-2 gap-4 h-fit">
          {societies.map((soc) => (
            <div key={soc.id} className="card-3d card-3d-hover p-5 flex flex-col justify-between">
              <div>
                <div className="flex items-start justify-between gap-3 mb-3">
                  <div className="flex items-center gap-3">
                    <div className="w-11 h-11 rounded-xl bg-[#b8d8d8] text-[#38484b] font-extrabold flex items-center justify-center shrink-0 shadow-inner">
                      {soc.name.slice(0, 2).toUpperCase()}
                    </div>
                    <div>
                      <h4 className="font-bold text-[#263235] leading-snug">{soc.name}</h4>
                      <span className="text-[11px] font-semibold text-[#7a9e9f]">
                        {soc.department ? `${soc.department.code} Department` : 'University-Wide'}
                      </span>
                    </div>
                  </div>
                  <span
                    className={`px-2.5 py-0.5 rounded-full text-[11px] font-bold ${
                      soc.isActive
                        ? 'bg-[#b8d8d8]/60 text-[#38484b]'
                        : 'bg-red-100 text-red-700'
                    }`}
                  >
                    {soc.isActive ? 'Active' : 'Inactive'}
                  </span>
                </div>

                <p className="text-xs text-[#4f6367] line-clamp-2 mb-4">{soc.description}</p>
              </div>

              <div className="pt-3 border-t border-[#e2efef] flex items-center justify-between text-xs text-[#4f6367]">
                <div className="flex items-center gap-3">
                  <span className="flex items-center gap-1 font-medium">
                    <Users className="w-3.5 h-3.5 text-[#7a9e9f]" />
                    {soc._count.coordinators} Coords
                  </span>
                  <span className="flex items-center gap-1 font-medium">
                    <Calendar className="w-3.5 h-3.5 text-[#7a9e9f]" />
                    {soc._count.events} Events
                  </span>
                </div>

                <button
                  onClick={() => handleToggle(soc.id)}
                  className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-[#eef5f5] hover:bg-[#b8d8d8] text-[#38484b] font-semibold transition cursor-pointer"
                >
                  <Power className="w-3 h-3" />
                  {soc.isActive ? 'Disable' : 'Enable'}
                </button>
              </div>
            </div>
          ))}
        </div>
      </div>
    </AdminShell>
  );
}