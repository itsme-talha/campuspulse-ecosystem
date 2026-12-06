import { Request, Response, NextFunction } from 'express';
import { Role, User } from '@prisma/client';
import { firebaseAuth } from '../config/firebase';
import prisma from '../config/prisma';

// Extend Express Request to attach authenticated Postgres user & decoded Firebase token
declare global {
  namespace Express {
    interface Request {
      user?: User;
      firebaseUser?: {
        uid: string;
        email?: string;
        name?: string;
        picture?: string;
      };
    }
  }
}

/**
 * Verifies Firebase ID token only (used during /api/auth/sync before Postgres user exists)
 */
export const verifyFirebaseToken = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      res.status(401).json({ success: false, message: 'Unauthorized: Missing Bearer token' });
      return;
    }

    const token = authHeader.split(' ')[1];
    const decoded = await firebaseAuth.verifyIdToken(token);

    req.firebaseUser = {
      uid: decoded.uid,
      email: decoded.email,
      name: decoded.name,
      picture: decoded.picture,
    };

    next();
  } catch (error) {
    res.status(401).json({ success: false, message: 'Unauthorized: Invalid or expired token' });
  }
};

/**
 * Verifies Firebase token AND loads active user from PostgreSQL
 */
export const requireAuth = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  await verifyFirebaseToken(req, res, async () => {
    try {
      if (!req.firebaseUser) return;

      const user = await prisma.user.findUnique({
        where: { firebaseUid: req.firebaseUser.uid },
      });

      if (!user) {
        res.status(404).json({
          success: false,
          message: 'User profile not synced. Call POST /api/auth/sync first.',
        });
        return;
      }

      if (!user.isActive) {
        res.status(403).json({
          success: false,
          message: 'Account suspended. Contact Super Admin.',
        });
        return;
      }

      req.user = user;
      next();
    } catch (error) {
      res.status(500).json({ success: false, message: 'Authentication lookup failed' });
    }
  });
};

/**
 * Role-Based Access Control (RBAC) Guard
 */
export const requireRole = (...allowedRoles: Role[]) => {
  return (req: Request, res: Response, next: NextFunction): void => {
    if (!req.user || !allowedRoles.includes(req.user.role)) {
      res.status(403).json({
        success: false,
        message: `Forbidden: Requires role [${allowedRoles.join(', ')}]`,
      });
      return;
    }
    next();
  };
};