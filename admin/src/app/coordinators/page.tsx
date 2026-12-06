'use client';

import React, { useEffect, useState } from 'react';
import { ShieldCheck, UserPlus, Power, Mail, Building } from 'lucide-react';
import AdminShell from '@/components/AdminShell';
import api from '@/lib/api';

interface Coordinator {
  id: string;
  fullName: string;
  email: string;
  isActive: boolean;
  society: { id: string; name: string } | null;
  _count: { createdEvents: number };
}

interface Society {
  id: string;
  name: string;
  isActive: boolean;
}

export default function CoordinatorsPage() {
  const [coordinators, setCoordinators] = useState<Coordinator[]>([]);
  const [societies, setSocieties] = useState<Society[]>([]);
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [societyId, setSocietyId] = useState('');
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [saving, setSaving] = useState(false);
  const [serverError, setServerError] = useState('');
  const [successMsg, setSuccessMsg] = useState('');

  const loadData = async () => {
    const [coordRes, socRes] = await Promise.all([
      api.get('/admin/coordinators'),
      api.get('/admin/societies'),
    ]);
    setCoordinators(coordRes.data.coordinators);
    setSocieties(socRes.data.societies.filter((s: Society) => s.isActive));
  };

  useEffect(() => {
    loadData();
  }, []);

  const validate = (): boolean => {
    const e: Record<string, string> = {};
    if (fullName.trim().length < 3) {
      e.fullName = 'Full name must be at least 3 characters.';
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
      e.email = 'Enter a valid email address.';
    }
    if (password.length < 8 || !/(?=.*[A-Za-z])(?=.*\d)/.test(password)) {
      e.password = 'Password must be 8+ chars with at least 1 letter and 1 number.';
    }
    if (password !== confirmPassword) {
      e.confirmPassword = 'Passwords do not match.';
    }
    if (!societyId) {
      e.societyId = 'Please select an active society to assign.';
    }
    setErrors(e);
    return Object.keys(e).length === 0;
  };

  const handleProvision = async (e: React.FormEvent) => {
    e.preventDefault();
    setServerError('');
    setSuccessMsg('');

    if (!validate()) return;

    setSaving(true);
    try {
      await api.post('/admin/coordinators', {
        full_name: fullName.trim(),
        email: email.trim(),
        password,
        society_id: societyId,
      });
      setSuccessMsg(`Coordinator account provisioned for ${email.trim()}`);
      setFullName('');
      setEmail('');
      setPassword('');
      setConfirmPassword('');
      setSocietyId('');
      setErrors({});
      await loadData();
    } catch (err: any) {
      setServerError(err.response?.data?.message || 'Failed to create coordinator');
    } finally {
      setSaving(false);
    }
  };

  const handleToggleStatus = async (id: string) => {
    await api.patch(`/admin/users/${id}/status`);
    await loadData();
  };

  return (
    <AdminShell
      title="Coordinator Provisioning"
      subtitle="Create verified Society Coordinator credentials and manage account access"
    >
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="card-3d p-6 h-fit">
          <div className="flex items-center gap-2.5 mb-4">
            <div className="w-9 h-9 rounded-xl bg-[#7a9e9f] text-white flex items-center justify-center shadow">
              <ShieldCheck className="w-4 h-4" />
            </div>
            <h3 className="text-lg font-bold text-[#38484b]">Provision Coordinator</h3>
          </div>

          {serverError && (
            <div className="mb-3 p-3 rounded-xl bg-red-50 border border-red-200 text-red-700 text-xs">
              {serverError}
            </div>
          )}
          {successMsg && (
            <div className="mb-3 p-3 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-medium">
              {successMsg}
            </div>
          )}

          <form onSubmit={handleProvision} noValidate className="space-y-3.5">
            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Coordinator Full Name
              </label>
              <input
                type="text"
                value={fullName}
                onChange={(e) => setFullName(e.target.value)}
                placeholder="e.g., Ali Raza"
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              />
              {errors.fullName && <p className="text-xs text-red-600 mt-1">{errors.fullName}</p>}
            </div>

            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Official Email
              </label>
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="coordinator@campuspulse.com"
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              />
              {errors.email && <p className="text-xs text-red-600 mt-1">{errors.email}</p>}
            </div>

            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Temporary Password
              </label>
              <input
                type="password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Min 8 chars (e.g., Coord123)"
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              />
              {errors.password && <p className="text-xs text-red-600 mt-1">{errors.password}</p>}
            </div>

            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Confirm Password
              </label>
              <input
                type="password"
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                placeholder="Re-enter password"
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              />
              {errors.confirmPassword && (
                <p className="text-xs text-red-600 mt-1">{errors.confirmPassword}</p>
              )}
            </div>

            <div>
              <label className="block text-xs font-bold uppercase text-[#4f6367] mb-1">
                Assign Society
              </label>
              <select
                value={societyId}
                onChange={(e) => setSocietyId(e.target.value)}
                className="input-3d w-full px-3.5 py-2.5 text-sm"
              >
                <option value="">-- Select Active Society --</option>
                {societies.map((s) => (
                  <option key={s.id} value={s.id}>
                    {s.name}
                  </option>
                ))}
              </select>
              {errors.societyId && <p className="text-xs text-red-600 mt-1">{errors.societyId}</p>}
            </div>

            <button
              type="submit"
              disabled={saving}
              className="btn-3d w-full py-2.5 px-4 flex items-center justify-center gap-2 text-sm cursor-pointer"
            >
              <UserPlus className="w-4 h-4" />
              {saving ? 'Provisioning...' : 'Create Coordinator Account'}
            </button>
          </form>
        </div>

        <div className="card-3d p-6 lg:col-span-2 overflow-x-auto">
          <h3 className="text-lg font-bold text-[#38484b] mb-4">
            Active & Suspended Coordinators ({coordinators.length})
          </h3>

          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b-2 border-[#b8d8d8] text-xs uppercase text-[#4f6367]">
                <th className="py-3 px-3">Coordinator</th>
                <th className="py-3 px-3">Assigned Society</th>
                <th className="py-3 px-3">Events</th>
                <th className="py-3 px-3">Status</th>
                <th className="py-3 px-3 text-right">Governance</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#e2efef] text-sm">
              {coordinators.map((c) => (
                <tr key={c.id} className="hover:bg-[#f4f9f9]">
                  <td className="py-3.5 px-3">
                    <p className="font-bold text-[#263235]">{c.fullName}</p>
                    <p className="text-xs text-[#4f6367] flex items-center gap-1">
                      <Mail className="w-3 h-3" /> {c.email}
                    </p>
                  </td>
                  <td className="py-3.5 px-3">
                    <span className="inline-flex items-center gap-1.5 text-xs font-semibold text-[#38484b] bg-[#eef5f5] px-2.5 py-1 rounded-lg">
                      <Building className="w-3.5 h-3.5 text-[#7a9e9f]" />
                      {c.society?.name || 'Unassigned'}
                    </span>
                  </td>
                  <td className="py-3.5 px-3 text-xs font-bold text-[#4f6367]">
                    {c._count.createdEvents}
                  </td>
                  <td className="py-3.5 px-3">
                    <span
                      className={`px-2.5 py-1 rounded-full text-xs font-bold ${
                        c.isActive
                          ? 'bg-[#b8d8d8]/60 text-[#38484b]'
                          : 'bg-red-100 text-red-700'
                      }`}
                    >
                      {c.isActive ? 'Active' : 'Suspended'}
                    </span>
                  </td>
                  <td className="py-3.5 px-3 text-right">
                    <button
                      onClick={() => handleToggleStatus(c.id)}
                      className={`inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs font-semibold transition cursor-pointer ${
                        c.isActive
                          ? 'bg-red-50 hover:bg-red-100 text-red-700'
                          : 'bg-emerald-50 hover:bg-emerald-100 text-emerald-700'
                      }`}
                    >
                      <Power className="w-3.5 h-3.5" />
                      {c.isActive ? 'Suspend' : 'Restore'}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </AdminShell>
  );
}