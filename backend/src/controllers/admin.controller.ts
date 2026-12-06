import { Request, Response } from 'express';
import { Role } from '@prisma/client';
import prisma from '../config/prisma';
import { AdminService } from '../services/admin.service';
import { logAdminAction } from '../utils/audit';
import {
  createCoordinatorSchema,
  createDepartmentSchema,
  createSocietySchema,
} from '../validators/schemas';

export class AdminController {
  static async getStats(_req: Request, res: Response): Promise<void> {
    try {
      const [
        totalStudents,
        activeSocieties,
        totalCoordinators,
        totalEvents,
        totalRsvps,
        attendedRsvps,
        eventsByDept,
        recentLogs,
      ] = await Promise.all([
        prisma.user.count({ where: { role: Role.STUDENT } }),
        prisma.society.count({ where: { isActive: true } }),
        prisma.user.count({ where: { role: Role.COORDINATOR } }),
        prisma.event.count(),
        prisma.rsvp.count({ where: { status: { in: ['GOING', 'ATTENDED'] } } }),
        prisma.rsvp.count({ where: { status: 'ATTENDED' } }),
        prisma.department.findMany({
          select: { code: true, name: true, _count: { select: { events: true, users: true } } },
        }),
        prisma.auditLog.findMany({
          take: 10,
          orderBy: { createdAt: 'desc' },
          include: { actor: { select: { fullName: true, email: true } } },
        }),
      ]);

      const turnoutRate = totalRsvps > 0 ? Math.round((attendedRsvps / totalRsvps) * 100) : 0;

      res.json({
        success: true,
        stats: { totalStudents, activeSocieties, totalCoordinators, totalEvents, totalRsvps, turnoutRate },
        eventsByDept,
        recentLogs,
      });
    } catch {
      res.status(500).json({ success: false, message: 'Failed to load dashboard stats' });
    }
  }

  static async getDepartments(_req: Request, res: Response): Promise<void> {
    const departments = await prisma.department.findMany({
      orderBy: { code: 'asc' },
      include: { _count: { select: { users: true, societies: true, events: true } } },
    });
    res.json({ success: true, departments });
  }

  static async createDepartment(req: Request, res: Response): Promise<void> {
    try {
      const parsed = createDepartmentSchema.safeParse(req.body);
      if (!parsed.success) {
        res.status(400).json({ success: false, errors: parsed.error.flatten() });
        return;
      }

      const dept = await prisma.department.create({ data: parsed.data });
      await logAdminAction(req, 'CREATE_DEPARTMENT', 'DEPARTMENT', dept.id, parsed.data);
      res.status(201).json({ success: true, department: dept });
    } catch (error: any) {
      if (error.code === 'P2002') {
        res.status(409).json({ success: false, message: 'Department code already exists' });
        return;
      }
      res.status(500).json({ success: false, message: 'Failed to create department' });
    }
  }

  static async toggleDepartment(req: Request, res: Response): Promise<void> {
    const id = req.params.id as string;
    const existing = await prisma.department.findUnique({ where: { id } });
    if (!existing) {
      res.status(404).json({ success: false, message: 'Department not found' });
      return;
    }

    const updated = await prisma.department.update({
      where: { id },
      data: { isActive: !existing.isActive },
    });
    await logAdminAction(req, 'TOGGLE_DEPARTMENT', 'DEPARTMENT', id, { isActive: updated.isActive });
    res.json({ success: true, department: updated });
  }

  static async getSocieties(_req: Request, res: Response): Promise<void> {
    const societies = await prisma.society.findMany({
      orderBy: { createdAt: 'desc' },
      include: { department: true, _count: { select: { coordinators: true, events: true } } },
    });
    res.json({ success: true, societies });
  }

  static async createSociety(req: Request, res: Response): Promise<void> {
    try {
      const parsed = createSocietySchema.safeParse(req.body);
      if (!parsed.success) {
        res.status(400).json({ success: false, errors: parsed.error.flatten() });
        return;
      }

      const slug = parsed.data.name
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, '-')
        .replace(/(^-|-$)/g, '');

      const society = await prisma.society.create({
        data: {
          name: parsed.data.name,
          slug,
          description: parsed.data.description,
          departmentId: parsed.data.department_id || null,
          logoUrl: parsed.data.logo_url || null,
        },
        include: { department: true },
      });

      await logAdminAction(req, 'CREATE_SOCIETY', 'SOCIETY', society.id, { name: society.name });
      res.status(201).json({ success: true, society });
    } catch (error: any) {
      if (error.code === 'P2002') {
        res.status(409).json({ success: false, message: 'Society with this name already exists' });
        return;
      }
      res.status(500).json({ success: false, message: 'Failed to create society' });
    }
  }

  static async toggleSociety(req: Request, res: Response): Promise<void> {
    const id = req.params.id as string;
    const existing = await prisma.society.findUnique({ where: { id } });
    if (!existing) {
      res.status(404).json({ success: false, message: 'Society not found' });
      return;
    }

    const updated = await prisma.society.update({
      where: { id },
      data: { isActive: !existing.isActive },
    });
    await logAdminAction(req, 'TOGGLE_SOCIETY', 'SOCIETY', id, { isActive: updated.isActive });
    res.json({ success: true, society: updated });
  }

  static async getCoordinators(_req: Request, res: Response): Promise<void> {
    const coordinators = await prisma.user.findMany({
      where: { role: Role.COORDINATOR },
      orderBy: { createdAt: 'desc' },
      include: { society: true, _count: { select: { createdEvents: true } } },
    });
    res.json({ success: true, coordinators });
  }

  static async createCoordinator(req: Request, res: Response): Promise<void> {
    try {
      const parsed = createCoordinatorSchema.safeParse(req.body);
      if (!parsed.success) {
        res.status(400).json({ success: false, errors: parsed.error.flatten() });
        return;
      }

      const { coordinator, societyName } = await AdminService.provisionCoordinator(parsed.data);
      await logAdminAction(req, 'CREATE_COORDINATOR', 'USER', coordinator.id, {
        email: parsed.data.email,
        societyName,
      });

      res.status(201).json({ success: true, coordinator });
    } catch (error: any) {
      if (error.code === 'auth/email-already-exists') {
        res.status(409).json({ success: false, message: 'Email already registered in Firebase' });
        return;
      }
      res.status(error.status || 500).json({
        success: false,
        message: error.message || 'Failed to provision coordinator account',
      });
    }
  }

  static async getStudents(req: Request, res: Response): Promise<void> {
    const search = (req.query.search as string) || '';
    const students = await prisma.user.findMany({
      where: {
        role: Role.STUDENT,
        ...(search
          ? {
              OR: [
                { fullName: { contains: search, mode: 'insensitive' } },
                { email: { contains: search, mode: 'insensitive' } },
                { rollNumber: { contains: search, mode: 'insensitive' } },
              ],
            }
          : {}),
      },
      orderBy: { createdAt: 'desc' },
      include: { department: true, _count: { select: { rsvps: true } } },
    });
    res.json({ success: true, students });
  }

  static async toggleUserStatus(req: Request, res: Response): Promise<void> {
    try {
      const id = req.params.id as string;
      const updated = await AdminService.toggleUserSuspension(id);
      await logAdminAction(req, updated.isActive ? 'ACTIVATE_USER' : 'SUSPEND_USER', 'USER', id, {
        email: updated.email,
        role: updated.role,
      });
      res.json({ success: true, user: updated });
    } catch (err: any) {
      res.status(err.status || 500).json({ success: false, message: err.message || 'Action failed' });
    }
  }

  static async getAllEvents(_req: Request, res: Response): Promise<void> {
    const events = await prisma.event.findMany({
      orderBy: [{ isPinned: 'desc' }, { createdAt: 'desc' }],
      include: {
        society: { select: { name: true, logoUrl: true } },
        department: { select: { code: true, name: true } },
        creator: { select: { fullName: true } },
      },
    });
    res.json({ success: true, events });
  }

  static async toggleEventPin(req: Request, res: Response): Promise<void> {
    const id = req.params.id as string;
    const event = await prisma.event.findUnique({ where: { id } });
    if (!event) {
      res.status(404).json({ success: false, message: 'Event not found' });
      return;
    }

    const updated = await prisma.event.update({
      where: { id },
      data: { isPinned: !event.isPinned },
    });
    await logAdminAction(req, updated.isPinned ? 'PIN_EVENT' : 'UNPIN_EVENT', 'EVENT', id, {
      title: event.title,
    });
    res.json({ success: true, event: updated });
  }

  static async deleteEvent(req: Request, res: Response): Promise<void> {
    const id = req.params.id as string;
    const event = await prisma.event.findUnique({ where: { id } });
    if (!event) {
      res.status(404).json({ success: false, message: 'Event not found' });
      return;
    }

    await prisma.event.delete({ where: { id } });
    await logAdminAction(req, 'DELETE_EVENT', 'EVENT', id, { title: event.title });
    res.json({ success: true, message: 'Event deleted by Super Admin' });
  }

  static async getAuditLogs(_req: Request, res: Response): Promise<void> {
    const logs = await prisma.auditLog.findMany({
      take: 100,
      orderBy: { createdAt: 'desc' },
      include: { actor: { select: { fullName: true, email: true } } },
    });
    res.json({ success: true, logs });
  }
}