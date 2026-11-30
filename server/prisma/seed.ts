import pg from 'pg';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/index.js';
import argon2 from 'argon2';

const pool = new pg.Pool({
  connectionString: process.env.DATABASE_URL ?? 'postgresql://fieldops:fieldops_dev_password@db:5432/fieldops_db',
});
const adapter = new PrismaPg(pool);
const prisma = new PrismaClient({ adapter });

async function main() {
  console.log('🌱 Seeding FieldOps database...');

  // ── Organization ────────────────────────────────────────────────────────────
  const org = await prisma.organization.upsert({
    where: { code: 'fieldops-demo' },
    update: {},
    create: {
      code: 'fieldops-demo',
      name: 'FieldOps Ethiopia',
      timezone: 'Africa/Addis_Ababa',
      status: 'ACTIVE',
    },
  });
  console.log(`✅ Organization: ${org.name} (${org.code})`);

  // ── Branches ────────────────────────────────────────────────────────────────
  const branchData = [
    { code: 'BOLE', name: 'Bole Branch', address: 'Bole, Addis Ababa', lat: 8.9806, lng: 38.7578, radius: 150 },
    { code: 'MEXICO', name: 'Mexico Branch', address: 'Mexico Square, Addis Ababa', lat: 9.0107, lng: 38.7613, radius: 150 },
    { code: 'PIASSA', name: 'Piassa Branch', address: 'Piassa, Addis Ababa', lat: 9.0300, lng: 38.7600, radius: 150 },
  ];

  const branches: Record<string, string> = {};
  const policyVersionIds: Record<string, string> = {};

  for (const bd of branchData) {
    const branch = await prisma.branch.upsert({
      where: { organizationId_code: { organizationId: org.id, code: bd.code } },
      update: { name: bd.name, address: bd.address, isActive: true },
      create: {
        organizationId: org.id,
        code: bd.code,
        name: bd.name,
        address: bd.address,
        isActive: true,
      },
    });
    branches[bd.code] = branch.id;
    console.log(`✅ Branch: ${branch.name}`);

    // Branch policy version 1
    const existingPolicy = await prisma.branchPolicyVersion.findUnique({
      where: { branchId_version: { branchId: branch.id, version: 1 } },
    });

    let policy: { id: string };
    if (existingPolicy) {
      policy = existingPolicy;
    } else {
      policy = await prisma.branchPolicyVersion.create({
        data: {
          branchId: branch.id,
          version: 1,
          latitude: bd.lat,
          longitude: bd.lng,
          geofenceRadiusM: bd.radius,
          maxGpsAccuracyM: 50,
          effectiveFrom: new Date('2024-01-01T00:00:00Z'),
          effectiveUntil: null,
        },
      });
    }
    policyVersionIds[bd.code] = policy.id;
    console.log(`  ↳ Policy v1 for ${bd.name}`);
  }

  // ── Work Schedule ────────────────────────────────────────────────────────────
  let schedule = await prisma.workSchedule.findFirst({
    where: { organizationId: org.id, name: 'Standard Mon-Fri' },
  });
  if (!schedule) {
    schedule = await prisma.workSchedule.create({
      data: { organizationId: org.id, name: 'Standard Mon-Fri' },
    });
  }
  console.log(`✅ Work Schedule: ${schedule.name}`);

  // Work schedule version 1
  const existingVersion = await prisma.workScheduleVersion.findUnique({
    where: { scheduleId_version: { scheduleId: schedule.id, version: 1 } },
  });

  let scheduleVersion: { id: string };
  if (existingVersion) {
    scheduleVersion = existingVersion;
  } else {
    scheduleVersion = await prisma.workScheduleVersion.create({
      data: {
        scheduleId: schedule.id,
        version: 1,
        lateGraceMinutes: 15,
        earlyLeaveGraceMinutes: 10,
        effectiveFrom: new Date('2024-01-01T00:00:00Z'),
        effectiveUntil: null,
      },
    });
  }

  // Work schedule days (Mon=1 to Sun=7)
  const days = [
    { dayOfWeek: 1, startTime: '08:30', endTime: '17:30', isWorkingDay: true },
    { dayOfWeek: 2, startTime: '08:30', endTime: '17:30', isWorkingDay: true },
    { dayOfWeek: 3, startTime: '08:30', endTime: '17:30', isWorkingDay: true },
    { dayOfWeek: 4, startTime: '08:30', endTime: '17:30', isWorkingDay: true },
    { dayOfWeek: 5, startTime: '08:30', endTime: '17:30', isWorkingDay: true },
    { dayOfWeek: 6, startTime: '08:30', endTime: '12:00', isWorkingDay: false },
    { dayOfWeek: 7, startTime: '08:30', endTime: '12:00', isWorkingDay: false },
  ];

  for (const day of days) {
    await prisma.workScheduleDay.upsert({
      where: { scheduleVersionId_dayOfWeek: { scheduleVersionId: scheduleVersion.id, dayOfWeek: day.dayOfWeek } },
      update: { startTime: day.startTime, endTime: day.endTime, isWorkingDay: day.isWorkingDay },
      create: { scheduleVersionId: scheduleVersion.id, ...day },
    });
  }
  console.log(`  ↳ Schedule version 1 with Mon-Fri days`);

  // ── Employees ────────────────────────────────────────────────────────────────
  const password = await argon2.hash('Password123!', {
    type: argon2.argon2id,
    memoryCost: 19456,
    timeCost: 2,
    parallelism: 1,
  });

  const employeeData = [
    { number: 'EMP-001', name: 'Abebe Bikila', branchCode: 'BOLE' },
    { number: 'EMP-002', name: 'Tigist Haile', branchCode: 'MEXICO' },
    { number: 'EMP-003', name: 'Dawit Bekele', branchCode: 'PIASSA' },
  ];

  for (const ed of employeeData) {
    const employee = await prisma.employee.upsert({
      where: { organizationId_employeeNumber: { organizationId: org.id, employeeNumber: ed.number } },
      update: { fullName: ed.name, status: 'ACTIVE' },
      create: {
        organizationId: org.id,
        branchId: branches[ed.branchCode]!,
        workScheduleId: schedule.id,
        employeeNumber: ed.number,
        fullName: ed.name,
        passwordHash: password,
        status: 'ACTIVE',
      },
    });
    console.log(`✅ Employee: ${employee.fullName} (${employee.employeeNumber})`);
  }

  console.log('\n🎉 Seed complete!');
  console.log('   Login: organizationCode=fieldops-demo, employeeId=EMP-001, password=Password123!');
}

main()
  .catch((e) => {
    console.error('❌ Seed failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
    await pool.end();
  });
