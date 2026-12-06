import { PrismaClient, Role } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seeding CampusPulse database...');

  // 1. Seed Academic Departments
  const departments = [
    { code: 'CS', name: 'Computer Science' },
    { code: 'SE', name: 'Software Engineering' },
    { code: 'EE', name: 'Electrical Engineering' },
    { code: 'BBA', name: 'Business Administration' },
    { code: 'MATH', name: 'Mathematics' },
  ];

  for (const dept of departments) {
    await prisma.department.upsert({
      where: { code: dept.code },
      update: {},
      create: dept,
    });
  }
  console.log('✅ Departments seeded.');

  // 2. Seed Super Admin Account (Replace UID with your Firebase Console User UID)
  const adminFirebaseUid = 'W77ZqavBlXQr4skaWa9niC4jKot2';
  const adminEmail = 'admin@campuspulse.com';

  await prisma.user.upsert({
    where: { email: adminEmail },
    update: { role: Role.ADMIN, isActive: true },
    create: {
      firebaseUid: adminFirebaseUid,
      fullName: 'Muhammad Talha (Super Admin)',
      email: adminEmail,
      role: Role.ADMIN,
      isActive: true,
    },
  });

  console.log('✅ Super Admin seeded successfully.');
}

main()
  .catch((e) => {
    console.error('❌ Seed error:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });