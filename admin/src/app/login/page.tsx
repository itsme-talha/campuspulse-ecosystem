'use client';

import React, { useState } from 'react';
import { signInWithEmailAndPassword } from 'firebase/auth';
import { Lock, Mail, ShieldAlert, ArrowRight } from 'lucide-react';
import { auth } from '@/lib/firebase';

export default function AdminLoginPage() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [fieldErrors, setFieldErrors] = useState<{ email?: string; password?: string }>({});
  const [serverError, setServerError] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const validateForm = (): boolean => {
    const errors: { email?: string; password?: string } = {};
    const cleanEmail = email.trim().toLowerCase();

    if (!cleanEmail) {
      errors.email = 'Admin email is required.';
    } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(cleanEmail)) {
      errors.email = 'Please enter a valid email address.';
    } else if (!cleanEmail.endsWith('@campuspulse.com')) {
      errors.email = 'Only official @campuspulse.com admin emails are permitted.';
    }

    if (!password) {
      errors.password = 'Password is required.';
    } else if (password.length < 6) {
      errors.password = 'Password must be at least 6 characters long.';
    }

    setFieldErrors(errors);
    return Object.keys(errors).length === 0;
  };

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setServerError('');

    // Block Firebase/Server request if client-side validation fails
    if (!validateForm()) return;

    setSubmitting(true);
    try {
      await signInWithEmailAndPassword(auth, email.trim(), password);
    } catch (err: any) {
      if (err.code === 'auth/invalid-credential' || err.code === 'auth/wrong-password') {
        setServerError('Invalid email or password. Please verify your credentials.');
      } else {
        setServerError(err.message || 'Authentication failed.');
      }
      setSubmitting(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center p-6">
      <div className="card-3d w-full max-w-md p-8">
        <div className="flex flex-col items-center text-center mb-7">
          <div
            className="w-16 h-16 rounded-2xl flex items-center justify-center text-white font-extrabold text-2xl mb-4"
            style={{
              background: 'linear-gradient(145deg, #7a9e9f 0%, #4f6367 100%)',
              boxShadow:
                '0 14px 26px -6px rgba(79, 99, 103, 0.45), inset 0 1px 2px rgba(255,255,255,0.4)',
            }}
          >
            CP
          </div>
          <h1 className="text-2xl font-extrabold text-[#38484b]">CampusPulse Admin</h1>
          <p className="text-sm text-[#4f6367] mt-1">
            Restricted Governance Console • Super Admin Access Only
          </p>
        </div>

        {serverError && (
          <div className="mb-5 p-3.5 rounded-xl bg-red-50 border border-red-200 text-red-700 text-xs flex items-center gap-2">
            <ShieldAlert className="w-4 h-4 shrink-0" />
            <span>{serverError}</span>
          </div>
        )}

        <form onSubmit={handleLogin} noValidate className="space-y-4">
          <div>
            <label className="block text-xs font-bold uppercase tracking-wider text-[#4f6367] mb-1.5">
              Admin Email
            </label>
            <div className="relative">
              <Mail className="w-4 h-4 text-[#7a9e9f] absolute left-3.5 top-3.5" />
              <input
                type="email"
                value={email}
                onChange={(e) => {
                  setEmail(e.target.value);
                  if (fieldErrors.email) setFieldErrors({ ...fieldErrors, email: undefined });
                }}
                placeholder="admin@campuspulse.com"
                className={`input-3d w-full pl-10 pr-4 py-2.5 text-sm text-[#263235] ${
                  fieldErrors.email ? '!border-red-400 !bg-red-50/40' : ''
                }`}
              />
            </div>
            {fieldErrors.email && (
              <p className="text-xs text-red-600 font-medium mt-1">{fieldErrors.email}</p>
            )}
          </div>

          <div>
            <label className="block text-xs font-bold uppercase tracking-wider text-[#4f6367] mb-1.5">
              Password
            </label>
            <div className="relative">
              <Lock className="w-4 h-4 text-[#7a9e9f] absolute left-3.5 top-3.5" />
              <input
                type="password"
                value={password}
                onChange={(e) => {
                  setPassword(e.target.value);
                  if (fieldErrors.password) setFieldErrors({ ...fieldErrors, password: undefined });
                }}
                placeholder="••••••••"
                className={`input-3d w-full pl-10 pr-4 py-2.5 text-sm text-[#263235] ${
                  fieldErrors.password ? '!border-red-400 !bg-red-50/40' : ''
                }`}
              />
            </div>
            {fieldErrors.password && (
              <p className="text-xs text-red-600 font-medium mt-1">{fieldErrors.password}</p>
            )}
          </div>

          <button
            type="submit"
            disabled={submitting}
            className="btn-3d w-full py-3 px-4 flex items-center justify-center gap-2 text-sm mt-2 cursor-pointer disabled:opacity-60"
          >
            {submitting ? 'Authenticating...' : 'Enter Governance Console'}
            <ArrowRight className="w-4 h-4" />
          </button>
        </form>
      </div>
    </div>
  );
}