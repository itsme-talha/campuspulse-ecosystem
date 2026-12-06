import { Request } from 'express';
import prisma from '../config/prisma';

export const logAdminAction = async (
  req: Request,
  action: string,
  entityType: string,
  entityId: string,
  metadata?: Record<string, any>
) => {
  try {
    if (!req.user) return;
    await prisma.auditLog.create({
      data: {
        actorId: req.user.id,
        action,
        entityType,
        entityId,
        metadata: metadata ?? {},
        ipAddress: req.ip || req.socket.remoteAddress || null,
      },
    });
  } catch (error) {
    console.error('Audit log write failed:', error);
  }
};