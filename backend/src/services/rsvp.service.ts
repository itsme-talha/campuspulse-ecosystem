import crypto from 'crypto';
import { EventStatus, NotificationType, RsvpStatus } from '@prisma/client';
import prisma from '../config/prisma';
import { sendUserNotifications } from '../utils/notify';

export class RsvpService {
  static async registerForEvent(userId: string, eventId: string) {
    return prisma.$transaction(async (tx) => {
      const event = await tx.event.findUnique({ where: { id: eventId } });
      if (!event) throw { status: 404, message: 'Event not found' };
      if (event.status !== EventStatus.UPCOMING) {
        throw { status: 400, message: 'Event registration is closed' };
      }
      if (new Date() > event.rsvpDeadline) {
        throw { status: 400, message: 'RSVP deadline has passed' };
      }

      const existingRsvp = await tx.rsvp.findUnique({
        where: { userId_eventId: { userId, eventId } },
      });
      if (existingRsvp && existingRsvp.status !== RsvpStatus.CANCELLED) {
        throw { status: 409, message: 'You have already registered for this event' };
      }

      const isFull = event.maxCapacity !== null && event.rsvpCount >= event.maxCapacity;
      const ticketCode = `CP-${crypto.randomBytes(4).toString('hex').toUpperCase()}`;

      let waitlistPosition: number | null = null;
      let assignedStatus: RsvpStatus = RsvpStatus.GOING;

      if (isFull) {
        assignedStatus = RsvpStatus.WAITLISTED;
        const waitlistCount = await tx.rsvp.count({
          where: { eventId, status: RsvpStatus.WAITLISTED },
        });
        waitlistPosition = waitlistCount + 1;
      } else {
        await tx.event.update({
          where: { id: eventId },
          data: { rsvpCount: { increment: 1 } },
        });
      }

      return existingRsvp
        ? tx.rsvp.update({
            where: { id: existingRsvp.id },
            data: { status: assignedStatus, ticketCode, waitlistPosition },
          })
        : tx.rsvp.create({
            data: { userId, eventId, ticketCode, status: assignedStatus, waitlistPosition },
          });
    });
  }

  static async cancelRsvpAndPromote(userId: string, eventId: string) {
    let promotedUserId: string | null = null;
    let eventTitle = '';

    await prisma.$transaction(async (tx) => {
      const rsvp = await tx.rsvp.findUnique({
        where: { userId_eventId: { userId, eventId } },
        include: { event: true },
      });

      if (!rsvp || rsvp.status === RsvpStatus.CANCELLED) {
        throw { status: 404, message: 'No active RSVP found' };
      }
      if (rsvp.status === RsvpStatus.ATTENDED) {
        throw { status: 400, message: 'Cannot cancel an already attended event' };
      }

      eventTitle = rsvp.event.title;
      const wasConfirmed = rsvp.status === RsvpStatus.GOING;

      await tx.rsvp.update({
        where: { id: rsvp.id },
        data: { status: RsvpStatus.CANCELLED, waitlistPosition: null },
      });

      if (wasConfirmed) {
        const nextInLine = await tx.rsvp.findFirst({
          where: { eventId, status: RsvpStatus.WAITLISTED },
          orderBy: { createdAt: 'asc' },
        });

        if (nextInLine) {
          await tx.rsvp.update({
            where: { id: nextInLine.id },
            data: { status: RsvpStatus.GOING, waitlistPosition: null },
          });
          promotedUserId = nextInLine.userId;
        } else {
          await tx.event.update({
            where: { id: eventId },
            data: { rsvpCount: { decrement: 1 } },
          });
        }
      }
    });

    if (promotedUserId) {
      await sendUserNotifications({
        userIds: [promotedUserId],
        eventId,
        title: 'Seat Confirmed!',
        body: `A seat opened up for "${eventTitle}" and you have been promoted from the waitlist!`,
        type: NotificationType.WAITLIST_PROMOTED,
      });
    }
  }

  static async verifyAndCheckIn(coordinatorSocietyId: string | null, eventId: string, ticketCode: string) {
    const event = await prisma.event.findUnique({ where: { id: eventId } });
    if (!event || event.societyId !== coordinatorSocietyId) {
      throw { status: 403, message: 'Forbidden: Not your society event' };
    }

    const rsvp = await prisma.rsvp.findUnique({
      where: { ticketCode },
      include: { user: { select: { fullName: true, rollNumber: true, email: true } } },
    });

    if (!rsvp || rsvp.eventId !== eventId) {
      throw { status: 404, message: 'Invalid ticket for this event' };
    }
    if (rsvp.status === RsvpStatus.ATTENDED) {
      throw {
        status: 409,
        message: `Already checked in at ${rsvp.checkedInAt?.toLocaleTimeString()}`,
        student: rsvp.user,
      };
    }
    if (rsvp.status !== RsvpStatus.GOING) {
      throw { status: 400, message: `Ticket status is ${rsvp.status} (not confirmed)` };
    }

    return prisma.rsvp.update({
      where: { id: rsvp.id },
      data: { status: RsvpStatus.ATTENDED, checkedInAt: new Date() },
      include: { user: { select: { fullName: true, rollNumber: true, email: true } } },
    });
  }
}