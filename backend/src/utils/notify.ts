import { NotificationType } from '@prisma/client';
import prisma from '../config/prisma';
import { firebaseMessaging } from '../config/firebase';

interface NotifyPayload {
  userIds: string[];
  eventId?: string;
  title: string;
  body: string;
  type: NotificationType;
}

export const sendUserNotifications = async ({
  userIds,
  eventId,
  title,
  body,
  type,
}: NotifyPayload): Promise<void> => {
  if (!userIds.length) return;

  try {
    // 1. Bulk insert into PostgreSQL notifications table
    await prisma.notification.createMany({
      data: userIds.map((userId) => ({
        userId,
        eventId: eventId || null,
        title,
        body,
        type,
      })),
    });

    // 2. Fetch valid FCM tokens for push delivery
    const usersWithTokens = await prisma.user.findMany({
      where: {
        id: { in: userIds },
        fcmToken: { not: null },
        isActive: true,
      },
      select: { fcmToken: true },
    });

    const tokens = usersWithTokens
      .map((u) => u.fcmToken)
      .filter((t): t is string => Boolean(t));

    if (tokens.length > 0) {
      await firebaseMessaging.sendEachForMulticast({
        tokens,
        notification: { title, body },
        data: eventId ? { eventId, type } : { type },
      });
    }
  } catch (error) {
    console.error('Notification dispatch warning:', error);
  }
};