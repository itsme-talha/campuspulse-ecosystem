import { Request, Response } from 'express';
import { EventCategory, EventStatus, NotificationType, RsvpStatus } from '@prisma/client';
import prisma from '../config/prisma';
import { RsvpService } from '../services/rsvp.service';
import { sendUserNotifications } from '../utils/notify';
import {
  answerQuestionSchema,
  askQuestionSchema,
  checkInSchema,
  createEventSchema,
  eventUpdateBroadcastSchema,
  updateEventSchema,
} from '../validators/schemas';

export class EventController {
  static async listEvents(req: Request, res: Response): Promise<void> {
    try {
      const departmentId = req.query.department_id as string | undefined;
      const societyId = req.query.society_id as string | undefined;
      const category = req.query.category as EventCategory | undefined;
      const search = req.query.search as string | undefined;
      const pinnedOnly = req.query.pinned === 'true';
      const page = Math.max(1, parseInt((req.query.page as string) || '1', 10));
      const limit = 15;

      const whereClause: any = {
        status: { not: EventStatus.CANCELLED },
        ...(pinnedOnly ? { isPinned: true } : {}),
        ...(societyId ? { societyId } : {}),
        ...(category && Object.values(EventCategory).includes(category) ? { category } : {}),
        ...(departmentId ? { OR: [{ departmentId }, { departmentId: null }] } : {}),
        ...(search
          ? {
              OR: [
                { title: { contains: search, mode: 'insensitive' } },
                { description: { contains: search, mode: 'insensitive' } },
                { venue: { contains: search, mode: 'insensitive' } },
              ],
            }
          : {}),
      };

      const [events, total] = await Promise.all([
        prisma.event.findMany({
          where: whereClause,
          skip: (page - 1) * limit,
          take: limit,
          orderBy: [{ isPinned: 'desc' }, { eventDate: 'asc' }],
          include: {
            society: { select: { id: true, name: true, logoUrl: true } },
            department: { select: { id: true, code: true, name: true } },
            rsvps: {
              where: { userId: req.user!.id },
              select: { status: true, ticketCode: true, waitlistPosition: true },
            },
            bookmarks: { where: { userId: req.user!.id }, select: { id: true } },
          },
        }),
        prisma.event.count({ where: whereClause }),
      ]);

      const formatted = events.map(({ rsvps, bookmarks, ...ev }) => ({
        ...ev,
        userRsvp: rsvps[0] || null,
        isBookmarked: bookmarks.length > 0,
      }));

      res.json({
        success: true,
        events: formatted,
        pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
      });
    } catch {
      res.status(500).json({ success: false, message: 'Failed to load events feed' });
    }
  }

  static async getCoordinatorEvents(req: Request, res: Response): Promise<void> {
    if (!req.user!.societyId) {
      res.status(400).json({ success: false, message: 'No society assigned to coordinator' });
      return;
    }

    const events = await prisma.event.findMany({
      where: { societyId: req.user!.societyId },
      orderBy: { createdAt: 'desc' },
      include: {
        department: { select: { code: true, name: true } },
        _count: { select: { rsvps: { where: { status: RsvpStatus.ATTENDED } } } },
      },
    });
    res.json({ success: true, events });
  }

  static async getEventById(req: Request, res: Response): Promise<void> {
    try {
      const id = req.params.id as string;
      const event = await prisma.event.findUnique({
        where: { id },
        include: {
          society: true,
          department: true,
          creator: { select: { id: true, fullName: true } },
          updates: {
            orderBy: { createdAt: 'desc' },
            include: { author: { select: { fullName: true } } },
          },
          questions: {
            orderBy: { createdAt: 'desc' },
            include: {
              asker: { select: { fullName: true, rollNumber: true } },
              answerer: { select: { fullName: true } },
            },
          },
          rsvps: { where: { userId: req.user!.id } },
          bookmarks: { where: { userId: req.user!.id } },
        },
      });

      if (!event) {
        res.status(404).json({ success: false, message: 'Event not found' });
        return;
      }

      const { rsvps, bookmarks, ...rest } = event;
      res.json({
        success: true,
        event: { ...rest, userRsvp: rsvps[0] || null, isBookmarked: bookmarks.length > 0 },
      });
    } catch {
      res.status(500).json({ success: false, message: 'Failed to load event details' });
    }
  }

  static async createEvent(req: Request, res: Response): Promise<void> {
    try {
      if (!req.user!.societyId) {
        res.status(403).json({ success: false, message: 'Coordinator has no assigned society' });
        return;
      }

      const parsed = createEventSchema.safeParse(req.body);
      if (!parsed.success) {
        res.status(400).json({ success: false, errors: parsed.error.flatten() });
        return;
      }

      const d = parsed.data;
      const event = await prisma.event.create({
        data: {
          societyId: req.user!.societyId,
          departmentId: d.department_id || null,
          createdBy: req.user!.id,
          title: d.title,
          description: d.description,
          category: d.category,
          venue: d.venue,
          eventDate: new Date(d.event_date),
          endDate: new Date(d.end_date),
          rsvpDeadline: new Date(d.rsvp_deadline),
          maxCapacity: d.max_capacity || null,
          bannerUrl: d.banner_url || null,
        },
        include: { society: true, department: true },
      });

      res.status(201).json({ success: true, event });
    } catch {
      res.status(500).json({ success: false, message: 'Failed to create event' });
    }
  }

  static async updateEvent(req: Request, res: Response): Promise<void> {
    try {
      const id = req.params.id as string;
      const existing = await prisma.event.findUnique({ where: { id } });

      if (!existing) {
        res.status(404).json({ success: false, message: 'Event not found' });
        return;
      }
      if (existing.societyId !== req.user!.societyId) {
        res.status(403).json({ success: false, message: 'Forbidden: Not your society event' });
        return;
      }

      const parsed = updateEventSchema.safeParse(req.body);
      if (!parsed.success) {
        res.status(400).json({ success: false, errors: parsed.error.flatten() });
        return;
      }

      const updated = await prisma.event.update({
        where: { id },
        data: {
          title: parsed.data.title,
          description: parsed.data.description,
          venue: parsed.data.venue,
          status: parsed.data.status,
          maxCapacity: parsed.data.max_capacity,
          bannerUrl: parsed.data.banner_url,
        },
      });
      res.json({ success: true, event: updated });
    } catch {
      res.status(500).json({ success: false, message: 'Failed to update event' });
    }
  }

  static async deleteEvent(req: Request, res: Response): Promise<void> {
    try {
      const id = req.params.id as string;
      const existing = await prisma.event.findUnique({ where: { id } });

      if (!existing) {
        res.status(404).json({ success: false, message: 'Event not found' });
        return;
      }
      if (existing.societyId !== req.user!.societyId) {
        res.status(403).json({ success: false, message: 'Forbidden: Not your society event' });
        return;
      }
      if (existing.rsvpCount > 0) {
        res.status(400).json({
          success: false,
          message: 'Cannot delete event with active RSVPs. Mark status as CANCELLED instead.',
        });
        return;
      }

      await prisma.event.delete({ where: { id } });
      res.json({ success: true, message: 'Event deleted successfully' });
    } catch {
      res.status(500).json({ success: false, message: 'Failed to delete event' });
    }
  }

  static async rsvp(req: Request, res: Response): Promise<void> {
    try {
      const rsvp = await RsvpService.registerForEvent(req.user!.id, req.params.id as string);
      res.status(201).json({ success: true, rsvp });
    } catch (err: any) {
      res.status(err.status || 500).json({ success: false, message: err.message || 'RSVP failed' });
    }
  }

  static async cancelRsvp(req: Request, res: Response): Promise<void> {
    try {
      await RsvpService.cancelRsvpAndPromote(req.user!.id, req.params.id as string);
      res.json({ success: true, message: 'RSVP cancelled successfully' });
    } catch (err: any) {
      res.status(err.status || 500).json({ success: false, message: err.message || 'Cancel failed' });
    }
  }

  static async getAttendees(req: Request, res: Response): Promise<void> {
    const eventId = req.params.id as string;
    const event = await prisma.event.findUnique({ where: { id: eventId } });
    if (!event || event.societyId !== req.user!.societyId) {
      res.status(403).json({ success: false, message: 'Forbidden' });
      return;
    }

    const attendees = await prisma.rsvp.findMany({
      where: { eventId, status: { not: RsvpStatus.CANCELLED } },
      orderBy: { createdAt: 'asc' },
      include: {
        user: {
          select: {
            id: true,
            fullName: true,
            email: true,
            rollNumber: true,
            semester: true,
            department: { select: { code: true, name: true } },
          },
        },
      },
    });
    res.json({ success: true, attendees });
  }

  static async checkIn(req: Request, res: Response): Promise<void> {
    try {
      const parsed = checkInSchema.safeParse(req.body);
      if (!parsed.success) {
        res.status(400).json({ success: false, message: 'ticket_code is required' });
        return;
      }

      const updated = await RsvpService.verifyAndCheckIn(
        req.user!.societyId,
        req.params.id as string,
        parsed.data.ticket_code
      );
      res.json({
        success: true,
        message: 'Check-in verified!',
        student: updated.user,
        checkedInAt: updated.checkedInAt,
      });
    } catch (err: any) {
      res.status(err.status || 500).json({
        success: false,
        message: err.message || 'Check-in failed',
        ...(err.student ? { student: err.student } : {}),
      });
    }
  }

  static async toggleBookmark(req: Request, res: Response): Promise<void> {
    const eventId = req.params.id as string;
    const userId = req.user!.id;

    const existing = await prisma.bookmark.findUnique({
      where: { userId_eventId: { userId, eventId } },
    });

    if (existing) {
      await prisma.bookmark.delete({ where: { id: existing.id } });
      res.json({ success: true, bookmarked: false });
    } else {
      await prisma.bookmark.create({ data: { userId, eventId } });
      res.json({ success: true, bookmarked: true });
    }
  }

  static async postBroadcastUpdate(req: Request, res: Response): Promise<void> {
    const parsed = eventUpdateBroadcastSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ success: false, errors: parsed.error.flatten() });
      return;
    }

    const eventId = req.params.id as string;
    const event = await prisma.event.findUnique({ where: { id: eventId } });
    if (!event || event.societyId !== req.user!.societyId) {
      res.status(403).json({ success: false, message: 'Forbidden' });
      return;
    }

    const update = await prisma.eventUpdate.create({
      data: { eventId, postedBy: req.user!.id, ...parsed.data },
    });

    const rsvps = await prisma.rsvp.findMany({
      where: { eventId, status: { in: [RsvpStatus.GOING, RsvpStatus.WAITLISTED] } },
      select: { userId: true },
    });

    await sendUserNotifications({
      userIds: rsvps.map((r) => r.userId),
      eventId,
      title: `Update: ${event.title}`,
      body: `${parsed.data.title} — ${parsed.data.message}`,
      type: NotificationType.EVENT_UPDATE,
    });

    res.status(201).json({ success: true, update });
  }

  static async askQuestion(req: Request, res: Response): Promise<void> {
    const parsed = askQuestionSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ success: false, errors: parsed.error.flatten() });
      return;
    }

    const created = await prisma.eventQuestion.create({
      data: {
        eventId: req.params.id as string,
        askedBy: req.user!.id,
        question: parsed.data.question.trim(),
      },
      include: { asker: { select: { fullName: true, rollNumber: true } } },
    });
    res.status(201).json({ success: true, question: created });
  }

  static async answerQuestion(req: Request, res: Response): Promise<void> {
    const parsed = answerQuestionSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ success: false, errors: parsed.error.flatten() });
      return;
    }

    const eventId = req.params.id as string;
    const event = await prisma.event.findUnique({ where: { id: eventId } });
    if (!event || event.societyId !== req.user!.societyId) {
      res.status(403).json({ success: false, message: 'Forbidden' });
      return;
    }

    const updated = await prisma.eventQuestion.update({
      where: { id: req.params.qid as string },
      data: {
        answer: parsed.data.answer.trim(),
        answeredBy: req.user!.id,
        answeredAt: new Date(),
      },
    });
    res.json({ success: true, question: updated });
  }
}