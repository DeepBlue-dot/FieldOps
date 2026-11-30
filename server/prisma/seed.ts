import pg from 'pg';
import { PrismaPg } from '@prisma/adapter-pg';
import {
  AttendanceOutcome,
  AttendanceSessionStatus,
  EventType,
  PrismaClient,
} from '../src/generated/prisma/index.js';
import argon2 from 'argon2';

const pool = new pg.Pool({
  connectionString: process.env.DATABASE_URL ?? 'postgresql://fieldops:fieldops_dev_password@db:5432/fieldops_db',
});
const adapter = new PrismaPg(pool);
const prisma = new PrismaClient({ adapter });

/** Format a Date as YYYY-MM-DD in Africa/Addis_Ababa (UTC+3). */
function formatAddisDate(date: Date): string {
  const addisMs = date.getTime() + 3 * 60 * 60 * 1000;
  return new Date(addisMs).toISOString().slice(0, 10);
}

/** Build a UTC Date from a YYYY-MM-DD Addis Ababa date and HH:mm local time. */
function addisDateTime(workDate: string, hhmm: string): Date {
  return new Date(`${workDate}T${hhmm}:00+03:00`);
}

/** Deterministic UUID v4-shaped string for idempotent seeded clientEventIds. */
function seedUuid(empIndex: number, dayIndex: number, eventIndex: number): string {
  const e = empIndex.toString().padStart(2, '0');
  const d = dayIndex.toString().padStart(2, '0');
  const v = eventIndex.toString().padStart(4, '0');
  return `11111111-1111-4111-81${e}-000000${d}${v}`;
}

interface DayTemplate {
  clockIn: string;
  breakStart: string;
  breakEnd: string;
  clockOut: string;
  includeRejectedAttempt?: boolean;
  uncertainBreak?: boolean;
}

const DAY_TEMPLATES: DayTemplate[] = [
  { clockIn: '08:24', breakStart: '12:15', breakEnd: '13:02', clockOut: '17:36' },
  { clockIn: '08:29', breakStart: '12:30', breakEnd: '13:15', clockOut: '17:31', uncertainBreak: true },
  { clockIn: '09:04', breakStart: '12:40', breakEnd: '13:20', clockOut: '17:48' }, // Late arrival
  { clockIn: '08:18', breakStart: '12:10', breakEnd: '12:55', clockOut: '17:33', includeRejectedAttempt: true },
  { clockIn: '08:27', breakStart: '12:20', breakEnd: '13:10', clockOut: '16:50' }, // Slightly early leave
  { clockIn: '08:21', breakStart: '12:05', breakEnd: '12:50', clockOut: '17:40' },
  { clockIn: '08:33', breakStart: '12:25', breakEnd: '13:12', clockOut: '17:32' },
  { clockIn: '08:52', breakStart: '12:35', breakEnd: '13:20', clockOut: '17:55' }, // Late arrival
  { clockIn: '08:19', breakStart: '12:15', breakEnd: '13:00', clockOut: '17:35' },
  { clockIn: '08:26', breakStart: '12:20', breakEnd: '13:05', clockOut: '17:30' },
];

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
    { code: 'BOLE', name: 'Bole Branch', address: 'Bole, Addis Ababa', lat: 8.996638, lng: 38.785732, radius: 150 },
    { code: 'MEXICO', name: 'Mexico Branch', address: 'Mexico Square, Addis Ababa', lat: 9.0107, lng: 38.7613, radius: 150 },
    { code: 'PIASSA', name: 'Piassa Branch', address: 'Piassa, Addis Ababa', lat: 9.0300, lng: 38.7600, radius: 150 },
  ];

  const branches: Record<string, string> = {};
  const branchCoords: Record<string, { lat: number; lng: number }> = {};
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
    branchCoords[bd.code] = { lat: bd.lat, lng: bd.lng };
    console.log(`✅ Branch: ${branch.name}`);

    const policy = await prisma.branchPolicyVersion.upsert({
      where: { branchId_version: { branchId: branch.id, version: 1 } },
      update: {
        latitude: bd.lat,
        longitude: bd.lng,
        geofenceRadiusM: bd.radius,
      },
      create: {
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
    { number: 'EMP-001', name: 'Abebe Bikila', branchCode: 'BOLE', historyDays: 10 },
    { number: 'EMP-002', name: 'Tigist Haile', branchCode: 'MEXICO', historyDays: 5 },
    { number: 'EMP-003', name: 'Dawit Bekele', branchCode: 'PIASSA', historyDays: 5 },
  ];

  // Collect the last 10 working days strictly before today (Addis Ababa time)
  const workingDates: string[] = [];
  const cursor = new Date();
  for (let offset = 1; workingDates.length < 10 && offset <= 21; offset++) {
    const candidate = new Date(cursor.getTime() - offset * 24 * 60 * 60 * 1000);
    const addisDay = new Date(candidate.getTime() + 3 * 60 * 60 * 1000).getUTCDay(); // 0=Sun, 6=Sat
    if (addisDay !== 0 && addisDay !== 6) {
      workingDates.push(formatAddisDate(candidate));
    }
  }

  for (let empIdx = 0; empIdx < employeeData.length; empIdx++) {
    const ed = employeeData[empIdx]!;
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

    // Dedicated seed device so seeded sequences never collide with real phone devices
    const seedInstallationId = `00000000-0000-4000-8000-00000000010${empIdx + 1}`;
    const seedDevice = await prisma.employeeDevice.upsert({
      where: {
        employeeId_installationId: {
          employeeId: employee.id,
          installationId: seedInstallationId,
        },
      },
      update: { appVersion: '1.0.0-seed' },
      create: {
        employeeId: employee.id,
        installationId: seedInstallationId,
        platform: 'ANDROID',
        appVersion: '1.0.0-seed',
        lastSequence: BigInt(0),
      },
    });

    const branchId = branches[ed.branchCode]!;
    const policyVersionId = policyVersionIds[ed.branchCode]!;
    const coords = branchCoords[ed.branchCode]!;
    let seq = Number(seedDevice.lastSequence);
    let createdEvents = 0;

    for (let dayIdx = 0; dayIdx < ed.historyDays && dayIdx < workingDates.length; dayIdx++) {
      const workDate = workingDates[dayIdx]!;
      const tpl = DAY_TEMPLATES[dayIdx % DAY_TEMPLATES.length]!;
      const clockInAt = addisDateTime(workDate, tpl.clockIn);
      const clockOutAt = addisDateTime(workDate, tpl.clockOut);

      const session = await prisma.attendanceSession.upsert({
        where: { employeeId_workDate: { employeeId: employee.id, workDate } },
        update: {},
        create: {
          organizationId: org.id,
          employeeId: employee.id,
          branchId,
          workDate,
          deviceId: seedDevice.id,
          status: AttendanceSessionStatus.COMPLETED,
          clockInAt,
          clockOutAt,
        },
      });

      const eventsToSeed: Array<{
        type: EventType;
        time: string;
        outcome: AttendanceOutcome;
        geofenceOutcome: string;
        accuracyM: number;
        latOffset: number;
        lngOffset: number;
        reasonCode?: string;
        verificationStatus: string;
      }> = [];

      if (tpl.includeRejectedAttempt) {
        // Simulated out-of-range punch 4 minutes before successful clock-in
        const [h, m] = tpl.clockIn.split(':').map(Number);
        const totalMin = (h ?? 8) * 60 + (m ?? 20) - 4;
        const earlyTime = `${Math.floor(totalMin / 60).toString().padStart(2, '0')}:${(totalMin % 60).toString().padStart(2, '0')}`;
        eventsToSeed.push({
          type: EventType.CLOCK_IN,
          time: earlyTime,
          outcome: AttendanceOutcome.REJECTED,
          geofenceOutcome: 'REJECT',
          accuracyM: 14.5,
          latOffset: 0.0032,
          lngOffset: 0.0021,
          reasonCode: 'OUTSIDE_GEOFENCE',
          verificationStatus: 'REJECTED_OUTSIDE_GEOFENCE',
        });
      }

      eventsToSeed.push(
        {
          type: EventType.CLOCK_IN,
          time: tpl.clockIn,
          outcome: AttendanceOutcome.ACCEPTED,
          geofenceOutcome: 'ACCEPT',
          accuracyM: 11.4,
          latOffset: 0.00004,
          lngOffset: -0.00003,
          verificationStatus: 'VERIFIED',
        },
        {
          type: EventType.BREAK_START,
          time: tpl.breakStart,
          outcome: tpl.uncertainBreak
            ? AttendanceOutcome.LOCATION_UNCERTAIN
            : AttendanceOutcome.ACCEPTED,
          geofenceOutcome: tpl.uncertainBreak ? 'UNCERTAIN' : 'ACCEPT',
          accuracyM: tpl.uncertainBreak ? 64.0 : 15.2,
          latOffset: tpl.uncertainBreak ? 0.0009 : 0.00006,
          lngOffset: 0.00004,
          verificationStatus: tpl.uncertainBreak ? 'UNCERTAIN_LOCATION' : 'VERIFIED',
        },
        {
          type: EventType.BREAK_END,
          time: tpl.breakEnd,
          outcome: AttendanceOutcome.ACCEPTED,
          geofenceOutcome: 'ACCEPT',
          accuracyM: 13.8,
          latOffset: -0.00005,
          lngOffset: 0.00002,
          verificationStatus: 'VERIFIED',
        },
        {
          type: EventType.CLOCK_OUT,
          time: tpl.clockOut,
          outcome: AttendanceOutcome.ACCEPTED,
          geofenceOutcome: 'ACCEPT',
          accuracyM: 10.6,
          latOffset: 0.00002,
          lngOffset: 0.00005,
          verificationStatus: 'VERIFIED',
        },
      );

      for (let evIdx = 0; evIdx < eventsToSeed.length; evIdx++) {
        const ev = eventsToSeed[evIdx]!;
        const clientEventId = seedUuid(empIdx + 1, dayIdx + 1, evIdx + 1);
        const existing = await prisma.attendanceEvent.findUnique({
          where: { deviceId_clientEventId: { deviceId: seedDevice.id, clientEventId } },
        });
        if (existing) continue;

        seq += 1;
        const occurredAt = addisDateTime(workDate, ev.time);
        await prisma.attendanceEvent.create({
          data: {
            employeeId: employee.id,
            branchId,
            sessionId: session.id,
            deviceId: seedDevice.id,
            clientEventId,
            deviceSequence: BigInt(seq),
            eventType: ev.type,
            occurredAt,
            latitude: coords.lat + ev.latOffset,
            longitude: coords.lng + ev.lngOffset,
            accuracyM: ev.accuracyM,
            locationTimestamp: occurredAt,
            platform: 'ANDROID',
            mockLocationStatus: 'NONE',
            geofenceOutcome: ev.geofenceOutcome,
            verificationStatus: ev.verificationStatus,
            branchPolicyVersionId: policyVersionId,
            scheduleVersionId: scheduleVersion.id,
            outcome: ev.outcome,
            reasonCode: ev.reasonCode ?? null,
          },
        });
        createdEvents += 1;
      }
    }

    if (createdEvents > 0) {
      await prisma.employeeDevice.update({
        where: { id: seedDevice.id },
        data: { lastSequence: BigInt(seq) },
      });
    }
    console.log(`  ↳ Seeded ${ed.historyDays} working days (${createdEvents} new events) for ${ed.number}`);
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
