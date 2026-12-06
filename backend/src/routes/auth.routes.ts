import { Router, Request, Response } from 'express';
import { z } from 'zod';
import { Role } from '@prisma/client';
import prisma from '../config/prisma';
import { verifyFirebaseToken } from '../middleware/auth.middleware';

const router = Router();

const syncSchema = z.object({
  full_name: z.string().min(2).optional(),
  roll_number: z.string().min(3).optional(),
  department_id: z.string().uuid().optional().nullable(),
  semester: z.number().int().min(1).max(12).optional().nullable(),
  fcm_token: z.string().optional().nullable(),
});

// POST /api/auth/sync
router.post('/sync', verifyFirebaseToken, async (req: Request, res: Response): Promise<void> => {
  try {
    const parsed = syncSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ success: false, errors: parsed.error.flatten() });
      return;
    }

    const { uid, email, name, picture } = req.firebaseUser!;
    if (!email) {
      res.status(400).json({ success: false, message: 'Firebase account must have an email' });
      return;
    }

    const data = parsed.data;

    // Look up by firebaseUid OR email (links pre-seeded ADMIN / COORDINATOR accounts automatically)
    let user = await prisma.user.findFirst({
      where: {
        OR: [{ firebaseUid: uid }, { email }],
      },
      include: { department: true, society: true },
    });

    if (user) {
      if (!user.isActive) {
        res.status(403).json({ success: false, message: 'Your account has been suspended.' });
        return;
      }

      user = await prisma.user.update({
        where: { id: user.id },
        data: {
          firebaseUid: uid,
          fullName: data.full_name ?? user.fullName,
          rollNumber: data.roll_number ?? user.rollNumber,
          departmentId: data.department_id !== undefined ? data.department_id : user.departmentId,
          semester: data.semester !== undefined ? data.semester : user.semester,
          fcmToken: data.fcm_token !== undefined ? data.fcm_token : user.fcmToken,
          avatarUrl: picture ?? user.avatarUrl,
        },
        include: { department: true, society: true },
      });

      res.status(200).json({ success: true, isNewUser: false, user });
      return;
    }

    // New self-registered user -> Strictly assigned STUDENT role
    const newStudent = await prisma.user.create({
      data: {
        firebaseUid: uid,
        email,
        fullName: data.full_name || name || email.split('@')[0],
        rollNumber: data.roll_number || null,
        departmentId: data.department_id || null,
        semester: data.semester || null,
        fcmToken: data.fcm_token || null,
        avatarUrl: picture || null,
        role: Role.STUDENT,
      },
      include: { department: true, society: true },
    });

    res.status(201).json({ success: true, isNewUser: true, user: newStudent });
  } catch (error) {
    console.error('Auth Sync Error:', error);
    res.status(500).json({ success: false, message: 'Internal server error during auth sync' });
  }
});

// GET /api/auth/departments (Public for onboarding dropdown)
router.get('/departments', async (_req: Request, res: Response): Promise<void> => {
  const departments = await prisma.department.findMany({
    where: { isActive: true },
    orderBy: { code: 'asc' },
  });
  res.json({ success: true, departments });
});

export default router;