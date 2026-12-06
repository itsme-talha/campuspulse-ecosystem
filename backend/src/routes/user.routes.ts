import { Router, Request, Response } from 'express';
import { RsvpStatus } from '@prisma/client';
import prisma from '../config/prisma';
import { requireAuth } from '../middleware/auth.middleware';

const router = Router();
router.use(requireAuth);

// GET /api/users/me/rsvps
router.get('/me/rsvps', async (req: Request, res: Response): Promise<void> => {
  const rsvps = await prisma.rsvp.findMany({
    where: { userId: req.user!.id, status: { not: RsvpStatus.CANCELLED } },
    orderBy: { event: { eventDate: 'asc' } },
    include: {
      event: {
        include: {
          society: { select: { name: true, logoUrl: true } },
          department: { select: { code: true, name: true } },
        },
      },
    },
  });
  res.json({ success: true, rsvps });
});

// GET /api/users/me/bookmarks
router.get('/me/bookmarks', async (req: Request, res: Response): Promise<void> => {
  const bookmarks = await prisma.bookmark.findMany({
    where: { userId: req.user!.id },
    orderBy: { createdAt: 'desc' },
    include: {
      event: {
        include: {
          society: { select: { name: true, logoUrl: true } },
          department: { select: { code: true, name: true } },
        },
      },
    },
  });
  res.json({ success: true, bookmarks: bookmarks.map((b) => b.event) });
});

// GET /api/users/me/notifications
router.get('/me/notifications', async (req: Request, res: Response): Promise<void> => {
  const notifications = await prisma.notification.findMany({
    where: { userId: req.user!.id },
    take: 50,
    orderBy: { createdAt: 'desc' },
  });
  res.json({ success: true, notifications });
});

// PATCH /api/users/me/notifications/read-all
router.patch('/me/notifications/read-all', async (req: Request, res: Response): Promise<void> => {
  await prisma.notification.updateMany({
    where: { userId: req.user!.id, isRead: false },
    data: { isRead: true },
  });
  res.json({ success: true });
});

export default router;