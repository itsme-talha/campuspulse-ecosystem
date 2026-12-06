import { Router, Request, Response } from 'express';
import prisma from '../config/prisma';
import { requireAuth } from '../middleware/auth.middleware';

const router = Router();
router.use(requireAuth);

// GET /api/societies
router.get('/', async (req: Request, res: Response): Promise<void> => {
  const departmentId = req.query.department_id as string | undefined;
  const search = req.query.search as string | undefined;

  const societies = await prisma.society.findMany({
    where: {
      isActive: true,
      ...(departmentId ? { departmentId } : {}),
      ...(search
        ? {
            OR: [
              { name: { contains: search, mode: 'insensitive' } },
              { description: { contains: search, mode: 'insensitive' } },
            ],
          }
        : {}),
    },
    orderBy: { name: 'asc' },
    include: {
      department: { select: { code: true, name: true } },
      _count: { select: { events: true, coordinators: true } },
    },
  });

  res.json({ success: true, societies });
});

// GET /api/societies/:id
router.get('/:id', async (req: Request, res: Response): Promise<void> => {
  const id = req.params.id as string;
  const society = await prisma.society.findUnique({
    where: { id },
    include: {
      department: true,
      coordinators: {
        where: { isActive: true },
        select: { id: true, fullName: true, email: true, avatarUrl: true },
      },
      events: {
        orderBy: { eventDate: 'desc' },
        include: { department: { select: { code: true, name: true } } },
      },
    },
  });

  if (!society) {
    res.status(404).json({ success: false, message: 'Society not found' });
    return;
  }

  res.json({ success: true, society });
});

export default router;