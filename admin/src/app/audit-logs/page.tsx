'use client';

import React, { useEffect, useState } from 'react';
import { ScrollText } from 'lucide-react';
import AdminShell from '@/components/AdminShell';
import api from '@/lib/api';

interface AuditEntry {
  id: string;
  action: string;
  entityType: string;
  entityId: string;
  metadata: any;
  ipAddress: string | null;
  createdAt: string;
  actor: { fullName: string; email: string };
}

export default function AuditLogsPage() {
  const [logs, setLogs] = useState<AuditEntry[]>([]);

  useEffect(() => {
    api.get('/admin/audit-logs').then((res) => setLogs(res.data.logs));
  }, []);

  return (
    <AdminShell
      title="Immutable Governance Audit Trail"
      subtitle="Complete security log of all administrative actions across CampusPulse"
    >
      <div className="card-3d p-6 overflow-x-auto">
        <div className="flex items-center gap-2 mb-4 text-[#38484b]">
          <ScrollText className="w-5 h-5 text-[#7a9e9f]" />
          <h3 className="font-bold text-lg">System Audit Events ({logs.length})</h3>
        </div>

        <table className="w-full text-left border-collapse">
          <thead>
            <tr className="border-b-2 border-[#b8d8d8] text-xs uppercase text-[#4f6367]">
              <th className="py-3 px-3">Timestamp</th>
              <th className="py-3 px-3">Action</th>
              <th className="py-3 px-3">Entity</th>
              <th className="py-3 px-3">Actor</th>
              <th className="py-3 px-3">Metadata</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[#e2efef] text-xs">
            {logs.map((log) => (
              <tr key={log.id} className="hover:bg-[#f4f9f9]">
                <td className="py-3 px-3 text-[#4f6367] whitespace-nowrap">
                  {new Date(log.createdAt).toLocaleString()}
                </td>
                <td className="py-3 px-3">
                  <span className="px-2.5 py-1 rounded bg-[#4f6367] text-white font-bold">
                    {log.action}
                  </span>
                </td>
                <td className="py-3 px-3 font-semibold text-[#38484b]">{log.entityType}</td>
                <td className="py-3 px-3">{log.actor.fullName}</td>
                <td className="py-3 px-3 font-mono text-[11px] text-[#4f6367]">
                  {JSON.stringify(log.metadata)}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </AdminShell>
  );
}