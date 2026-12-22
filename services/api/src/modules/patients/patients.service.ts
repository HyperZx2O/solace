import { Injectable } from '@nestjs/common';
import { ApiError } from '../../common/errors';
import { PrismaService } from '../../common/prisma.service';
import { AiService, WEEKLY_SUMMARY_DISCLAIMER } from '../ai/ai.service';
import { AccessLogService } from '../therapist/access-log.service';
import { TherapistService } from '../therapist/therapist.service';
import { groupPatient, type PriorityGroup } from './grouping';

const DAY_MS = 24 * 60 * 60 * 1000;
const SUMMARY_FRESH_MS = 7 * DAY_MS;

export interface PatientCardView {
  id: string;
  patientId: string;
  displayName: string;
  group: PriorityGroup;
  lastCheckInAt: Date | null;
  openAlert: boolean;
}

function startOfUtcDay(date: Date): Date {
  const result = new Date(date);
  result.setUTCHours(0, 0, 0, 0);
  return result;
}

function utcDateKey(date: Date): string {
  return date.toISOString().slice(0, 10);
}

@Injectable()
export class PatientsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly ai: AiService,
    private readonly therapist: TherapistService,
    private readonly accessLog: AccessLogService,
  ) {}

  private async connectionFor(therapistId: string, patientId: string) {
    const connection = await this.prisma.connection.findFirst({
      where: { therapistId, patientId, state: 'active' },
      include: { patient: true },
    });
    if (!connection) throw new ApiError('NOT_FOUND', 'Patient not found');
    return connection;
  }

  private async displayNames(therapistId: string, patientIds: string[]) {
    if (patientIds.length === 0) return new Map<string, string>();
    const invites = await this.prisma.invite.findMany({
      where: {
        therapistUserId: therapistId,
        patientId: { in: patientIds },
        status: 'accepted',
      },
      orderBy: { updatedAt: 'desc' },
      select: { patientId: true, patientFirstName: true },
    });
    const names = new Map<string, string>();
    for (const invite of invites) {
      if (!names.has(invite.patientId)) names.set(invite.patientId, invite.patientFirstName);
    }
    return names;
  }

  private async journalSentimentFor(patientId: string, privacy: string): Promise<string | null> {
    // Personal journal is never visible to a therapist and progress_only exposes
    // only the metadata sentiment summary, never raw entries (spec 6.6, OD-4).
    if (privacy === 'hidden_from_therapist') return null;
    const scan = await this.prisma.aiScan.findFirst({
      where: { entry: { userId: patientId, kind: 'recovery' } },
      orderBy: { analysisAt: 'desc' },
      select: { sentimentSignal: true },
    });
    return scan?.sentimentSignal ?? null;
  }

  private async signalsFor(patientIds: string[]) {
    const now = new Date();
    const since72h = new Date(now.getTime() - 72 * DAY_MS);
    const since3d = new Date(now.getTime() - 3 * DAY_MS);
    const since7d = new Date(now.getTime() - 7 * DAY_MS);
    const today = startOfUtcDay(now);

    const [alerts, events, flags, checkIns, lastCheckIns, assignments] = await Promise.all([
      this.prisma.crisisAlert.findMany({
        where: { userId: { in: patientIds }, state: { notIn: ['resolved', 'closed'] } },
        select: { userId: true },
      }),
      this.prisma.crisisEvent.findMany({
        where: {
          userId: { in: patientIds },
          tier: { in: ['tier2', 'tier3'] },
          createdAt: { gte: since72h },
        },
        select: { userId: true },
      }),
      this.prisma.safetyTeamFlag.findMany({
        where: {
          userId: { in: patientIds },
          reason: 'possible_concern',
          resolvedAt: null,
        },
        select: { userId: true },
      }),
      this.prisma.checkIn.findMany({
        where: { userId: { in: patientIds }, createdAt: { gte: since7d } },
        orderBy: { createdAt: 'desc' },
        select: { userId: true, mood: true, createdAt: true },
      }),
      this.prisma.checkIn.groupBy({
        by: ['userId'],
        where: { userId: { in: patientIds } },
        _max: { createdAt: true },
      }),
      this.prisma.taskAssignment.findMany({
        where: { userId: { in: patientIds }, assignedFor: { gte: new Date(today.getTime() - 7 * DAY_MS) } },
        select: { userId: true, assignedFor: true, completedAt: true },
      }),
    ]);

    const alertUsers = new Set(alerts.map((row) => row.userId));
    const recentEventUsers = new Set(events.map((row) => row.userId));
    const flagUsers = new Set(flags.map((row) => row.userId));
    const lastCheckIn = new Map(
      lastCheckIns.map((row) => [row.userId, row._max.createdAt ?? null] as const),
    );

    return new Map(
      patientIds.map((patientId) => {
        const mine = checkIns.filter((row) => row.userId === patientId);
        const latestByDay = new Map<string, number>();
        for (const row of mine) {
          const key = utcDateKey(row.createdAt);
          if (!latestByDay.has(key)) latestByDay.set(key, row.mood);
        }
        const days = [...latestByDay.entries()].slice(0, 3);
        let threeLowDays = days.length === 3 && days.every(([, mood]) => mood <= 4);
        if (threeLowDays) {
          const timestamps = days.map(([key]) => Date.parse(`${key}T00:00:00.000Z`));
          threeLowDays =
            timestamps[0] - timestamps[1] === DAY_MS &&
            timestamps[1] - timestamps[2] === DAY_MS;
        }
        const myAssignments = assignments.filter((row) => row.userId === patientId);
        const skippedPastDays = myAssignments.filter(
          (row) => row.assignedFor < today && row.completedAt === null,
        ).length;
        const checkedInLast3Days = mine.some((row) => row.createdAt >= since3d);
        return [
          patientId,
          {
            hasOpenCrisisAlert: alertUsers.has(patientId),
            tier2Or3InLast72h: recentEventUsers.has(patientId),
            possibleConcernUnreviewed: flagUsers.has(patientId),
            threeConsecutiveLowMoodDays: threeLowDays,
            threeSkippedTasksIn7Days: skippedPastDays >= 3,
            checkedInLast3Days,
            noCheckIn3Days: !checkedInLast3Days,
            lastCheckInAt: lastCheckIn.get(patientId) ?? null,
          },
        ] as const;
      }),
    );
  }

  async list(therapistId: string) {
    await this.therapist.requirePatientAccess(therapistId);
    const connections = await this.prisma.connection.findMany({
      where: { therapistId, state: 'active' },
      orderBy: { createdAt: 'asc' },
    });
    const patientIds = connections.map((connection) => connection.patientId);
    const [names, signals] = await Promise.all([
      this.displayNames(therapistId, patientIds),
      this.signalsFor(patientIds),
    ]);
    const grouped: Record<PriorityGroup, PatientCardView[]> = {
      needs_attention: [],
      check_in_when_you_can: [],
      progressing_well: [],
      no_recent_activity: [],
    };
    for (const connection of connections) {
      const signal = signals.get(connection.patientId)!;
      const group = groupPatient(signal);
      grouped[group].push({
        id: connection.id,
        patientId: connection.patientId,
        displayName: names.get(connection.patientId) ?? 'Patient',
        group,
        lastCheckInAt: signal.lastCheckInAt,
        openAlert: signal.hasOpenCrisisAlert,
      });
    }
    return {
      needsAttention: grouped.needs_attention,
      checkInWhenYouCan: grouped.check_in_when_you_can,
      progressingWell: grouped.progressing_well,
      noRecentActivity: grouped.no_recent_activity,
    };
  }

  async detail(therapistId: string, patientId: string) {
    await this.therapist.requirePatientAccess(therapistId);
    const connection = await this.connectionFor(therapistId, patientId);
    const now = new Date();
    const since30d = new Date(now.getTime() - 30 * DAY_MS);
    const [checkIns, assignments, names, journalSentiment] = await Promise.all([
      this.prisma.checkIn.findMany({
        where: { userId: patientId, createdAt: { gte: since30d } },
        orderBy: { createdAt: 'asc' },
        select: { createdAt: true, mood: true },
      }),
      this.prisma.taskAssignment.findMany({
        where: { userId: patientId, assignedFor: { gte: new Date(startOfUtcDay(now).getTime() - 6 * DAY_MS) } },
        select: { completedAt: true },
      }),
      this.displayNames(therapistId, [patientId]),
      this.journalSentimentFor(patientId, connection.patient.journalPrivacy),
    ]);
    const completed = assignments.filter((row) => row.completedAt !== null).length;
    await this.accessLog.log(patientId, therapistId, 'patient_detail');
    return {
      patientId,
      displayName: names.get(patientId) ?? 'Patient',
      connectedSince: connection.confirmedAt ?? connection.createdAt,
      moodSeries: checkIns.map((row) => ({
        date: utcDateKey(row.createdAt),
        mood: row.mood,
      })),
      taskCompletionRate: assignments.length === 0 ? 0 : completed / assignments.length,
      journalSentiment,
    };
  }

  async summary(therapistId: string, patientId: string) {
    await this.therapist.requirePatientAccess(therapistId);
    const connection = await this.connectionFor(therapistId, patientId);
    const existing = await this.prisma.weeklySummary.findUnique({
      where: { patientId_therapistId: { patientId, therapistId } },
    });
    if (existing && Date.now() - existing.generatedAt.getTime() < SUMMARY_FRESH_MS) {
      await this.accessLog.log(patientId, therapistId, 'patient_summary');
      return summaryView(existing);
    }

    const now = new Date();
    const since7d = new Date(now.getTime() - 7 * DAY_MS);
    const [checkIns, assignments, openAlerts, flags, journalSentiment] = await Promise.all([
      this.prisma.checkIn.findMany({
        where: { userId: patientId, createdAt: { gte: since7d } },
        select: { mood: true },
      }),
      this.prisma.taskAssignment.findMany({
        where: { userId: patientId, assignedFor: { gte: since7d } },
        select: { completedAt: true },
      }),
      this.prisma.crisisAlert.findMany({
        where: { userId: patientId, state: { notIn: ['resolved', 'closed'] } },
        select: { id: true },
      }),
      this.prisma.safetyTeamFlag.findMany({
        where: { userId: patientId, reason: 'possible_concern', resolvedAt: null },
        select: { id: true },
      }),
      this.journalSentimentFor(patientId, connection.patient.journalPrivacy),
    ]);
    const completed = assignments.filter((row) => row.completedAt !== null).length;
    const generated = await this.ai.weeklySummary({
      checkInCount: checkIns.length,
      averageMood:
        checkIns.length === 0
          ? null
          : checkIns.reduce((sum, row) => sum + row.mood, 0) / checkIns.length,
      taskAssigned: assignments.length,
      taskCompleted: completed,
      taskCompletionRate: assignments.length === 0 ? 0 : completed / assignments.length,
      journalSentiment,
      openAlert: openAlerts.length > 0,
      possibleConcern: flags.length > 0,
    });
    // Regenerating deletes the previous version: exactly one summary per pair.
    const saved = await this.prisma.$transaction(async (tx) => {
      await tx.weeklySummary.deleteMany({ where: { patientId, therapistId } });
      return tx.weeklySummary.create({
        data: {
          patientId,
          therapistId,
          body: generated.body,
          disclaimer: WEEKLY_SUMMARY_DISCLAIMER,
          generatedAt: generated.generatedAt,
        },
      });
    });
    await this.accessLog.log(patientId, therapistId, 'patient_summary');
    return summaryView(saved);
  }
}

function summaryView(row: {
  patientId: string;
  body: string;
  disclaimer: string;
  generatedAt: Date;
}) {
  return {
    patientId: row.patientId,
    body: row.body,
    disclaimer: row.disclaimer,
    generatedAt: row.generatedAt,
  };
}
