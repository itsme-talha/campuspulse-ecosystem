import { Role } from '@prisma/client';
import prisma from '../config/prisma';
import { firebaseAuth } from '../config/firebase';

export class AdminService {
  static async provisionCoordinator(data: {
    full_name: string;
    email: string;
    password: string;
    society_id: string;
  }) {
    const society = await prisma.society.findUnique({ where: { id: data.society_id } });
    if (!society) throw { status: 404, message: 'Assigned society not found' };

    const fbUser = await firebaseAuth.createUser({
      email: data.email,
      password: data.password,
      displayName: data.full_name,
    });

    try {
      const coordinator = await prisma.user.create({
        data: {
          firebaseUid: fbUser.uid,
          fullName: data.full_name,
          email: data.email,
          role: Role.COORDINATOR,
          societyId: data.society_id,
          departmentId: society.departmentId,
          isActive: true,
        },
        include: { society: true },
      });

      return { coordinator, societyName: society.name };
    } catch (dbError) {
      await firebaseAuth.deleteUser(fbUser.uid);
      throw dbError;
    }
  }

  static async toggleUserSuspension(targetUserId: string) {
    const user = await prisma.user.findUnique({ where: { id: targetUserId } });
    if (!user || user.role === Role.ADMIN) {
      throw { status: 404, message: 'Target user not found or protected' };
    }

    const updated = await prisma.user.update({
      where: { id: targetUserId },
      data: { isActive: !user.isActive },
    });

    await firebaseAuth.updateUser(user.firebaseUid, { disabled: !updated.isActive });
    return updated;
  }
}