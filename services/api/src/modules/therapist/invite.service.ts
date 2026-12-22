import { randomBytes, createHash } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { CONFIG } from '../../config/config';
import type { AppConfig } from '../../config/config';
import { PrismaService } from '../../common/prisma.service';
import { ApiError } from '../../common/errors';
import { connectionTransition, InvalidConnectionTransition } from './connections/state';
import { ConnectionState } from '../../common/enums';
import type { AuthenticatedUser } from '../auth/auth.types';

@Injectable()
export class InviteService {
  constructor(
    private readonly prisma: PrismaService,
    @Inject(CONFIG) private readonly config: AppConfig,
  ) {}

  private transitionOrThrow(
    current: ConnectionState,
    event: Parameters<typeof connectionTransition>[1],
  ): ConnectionState {
    try {
      return connectionTransition(current, event);
    } catch (error) {
      if (error instanceof InvalidConnectionTransition) {
        throw new ApiError('CONFLICT', error.message);
      }
      throw error;
    }
  }

  async createInvite(patient: AuthenticatedUser, therapistEmail: string, patientFirstName: string) {
    const email = therapistEmail.trim().toLowerCase();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      throw new ApiError('VALIDATION_FAILED', 'therapistEmail must be an email');
    }
    const active = await this.prisma.connection.findFirst({
      where: { patientId: patient.id, state: 'active' },
    });
    if (active) {
      throw new ApiError('CONFLICT', 'An active therapist connection already exists');
    }
    const token = randomBytes(32).toString('hex');
    const tokenHash = createHash('sha256').update(token).digest('hex');
    const expiresAt = new Date(Date.now() + this.config.inviteTtlHours * 60 * 60 * 1000);
    const invite = await this.prisma.invite.create({
      data: {
        patientId: patient.id,
        therapistEmail: email,
        tokenHash,
        patientFirstName,
        expiresAt,
        status: 'pending',
      },
    });
    return { id: invite.id, status: invite.status, token, expiresAt };
  }

  async connectByCode(patient: AuthenticatedUser, code: string) {
    const trimmed = code.trim().toUpperCase();
    const compact = trimmed.replace(/[^0-9A-F]/g, '');
    const formatted =
      compact.length === 16 ? (compact.match(/.{4}/g)!.join('-')) : trimmed;
    const profile = await this.prisma.therapistProfile.findUnique({
      where: { connectionCode: formatted },
    });
    if (!profile) {
      throw new ApiError('NOT_FOUND', 'Invalid connection code');
    }
    const active = await this.prisma.connection.findFirst({
      where: { patientId: patient.id, state: 'active' },
    });
    if (active) {
      throw new ApiError('CONFLICT', 'An active therapist connection already exists');
    }
    const pending = await this.prisma.connection.findFirst({
      where: {
        patientId: patient.id,
        therapistId: profile.userId,
        state: { in: [ConnectionState.pending_therapist, ConnectionState.awaiting_patient_confirmation] },
      },
    });
    if (pending) return this.connectionView(pending);
    const connection = await this.prisma.connection.create({
      data: {
        patientId: patient.id,
        therapistId: profile.userId,
        state: ConnectionState.pending_therapist,
      },
    });
    const next = this.transitionOrThrow(ConnectionState.pending_therapist, 'therapist_accepts');
    const updated = await this.prisma.connection.update({
      where: { id: connection.id },
      data: { state: next },
    });
    return this.connectionView(updated);
  }

  async acceptInvite(token: string, therapist: AuthenticatedUser) {
    const tokenHash = createHash('sha256').update(token).digest('hex');
    const invite = await this.prisma.invite.findUnique({ where: { tokenHash } });
    if (!invite || invite.status !== 'pending' || invite.expiresAt < new Date()) {
      throw new ApiError('CONFLICT', 'Invite is invalid or expired');
    }
    if (invite.therapistEmail.toLowerCase() !== ((await this.emailOf(therapist.id)) ?? '').toLowerCase()) {
      throw new ApiError('FORBIDDEN', 'Invite is for a different therapist');
    }
    await this.prisma.invite.update({
      where: { id: invite.id },
      data: { status: 'accepted', therapistUserId: therapist.id },
    });
    const connection = await this.prisma.connection.create({
      data: {
        patientId: invite.patientId,
        therapistId: therapist.id,
        state: ConnectionState.pending_therapist,
      },
    });
    const next = this.transitionOrThrow(ConnectionState.pending_therapist, 'therapist_accepts');
    const updated = await this.prisma.connection.update({
      where: { id: connection.id },
      data: { state: next },
    });
    return this.connectionView(updated);
  }

  private async emailOf(userId: string): Promise<string | null> {
    const u = await this.prisma.user.findUnique({ where: { id: userId } });
    return u?.email ?? null;
  }

  private connectionView(
    conn: {
      id: string;
      state: string;
      createdAt: Date;
      confirmedAt: Date | null;
    },
    therapistDisplayName: string | null = null,
  ) {
    return {
      id: conn.id,
      state: conn.state,
      therapistDisplayName,
      createdAt: conn.createdAt,
      confirmedAt: conn.confirmedAt,
    };
  }

  async activeConnections(patient: AuthenticatedUser) {
    const rows = await this.prisma.connection.findMany({
      where: { patientId: patient.id, state: ConnectionState.active },
      orderBy: { createdAt: 'asc' },
    });
    return rows.map((row) => this.connectionView(row));
  }

  async pendingConnections(patient: AuthenticatedUser) {
    const rows = await this.prisma.connection.findMany({
      where: {
        patientId: patient.id,
        state: {
          in: [ConnectionState.pending_therapist, ConnectionState.awaiting_patient_confirmation],
        },
      },
      orderBy: { createdAt: 'asc' },
    });
    const views = [] as ReturnType<InviteService['connectionView']>[];
    for (const row of rows) {
      const invite = await this.prisma.invite.findFirst({
        where: { patientId: patient.id, therapistUserId: row.therapistId },
        orderBy: { updatedAt: 'desc' },
        select: { therapistEmail: true },
      });
      views.push(this.connectionView(row, invite?.therapistEmail ?? null));
    }
    return views;
  }

  async patientConfirm(patient: AuthenticatedUser, connectionId: string) {
    const conn = await this.prisma.connection.findFirst({
      where: { id: connectionId, patientId: patient.id },
    });
    if (!conn) throw new ApiError('NOT_FOUND', 'Connection not found');
    const next = this.transitionOrThrow(conn.state as ConnectionState, 'patient_confirms');
    const updated = await this.prisma.connection.update({
      where: { id: connectionId },
      data: { state: next, confirmedAt: new Date() },
    });
    return this.connectionView(updated);
  }

  async patientDecline(patient: AuthenticatedUser, connectionId: string) {
    const conn = await this.prisma.connection.findFirst({
      where: { id: connectionId, patientId: patient.id },
    });
    if (!conn) throw new ApiError('NOT_FOUND', 'Connection not found');
    const next = this.transitionOrThrow(conn.state as ConnectionState, 'patient_declines');
    await this.prisma.connection.update({
      where: { id: connectionId },
      data: { state: next, endedAt: new Date() },
    });
    return null;
  }

  async patientFlagWrong(patient: AuthenticatedUser, connectionId: string) {
    const conn = await this.prisma.connection.findFirst({
      where: { id: connectionId, patientId: patient.id },
    });
    if (!conn) throw new ApiError('NOT_FOUND', 'Connection not found');
    const next = this.transitionOrThrow(conn.state as ConnectionState, 'patient_flags_wrong');
    await this.prisma.connection.update({
      where: { id: connectionId },
      data: { state: next, wrongConnectionFlag: true },
    });
    return null;
  }

  async patientEnd(patient: AuthenticatedUser, connectionId: string) {
    const conn = await this.prisma.connection.findFirst({
      where: { id: connectionId, patientId: patient.id },
    });
    if (!conn) throw new ApiError('NOT_FOUND', 'Connection not found');
    const next = this.transitionOrThrow(conn.state as ConnectionState, 'patient_ends');
    await this.prisma.connection.update({
      where: { id: connectionId },
      data: { state: next, endedAt: new Date() },
    });
    return null;
  }

  async endActiveConnection(patient: AuthenticatedUser) {
    const conn = await this.prisma.connection.findFirst({
      where: { patientId: patient.id, state: ConnectionState.active },
    });
    if (!conn) throw new ApiError('NOT_FOUND', 'No active connection');
    const next = this.transitionOrThrow(conn.state as ConnectionState, 'patient_ends');
    await this.prisma.connection.update({
      where: { id: conn.id },
      data: { state: next, endedAt: new Date() },
    });
    return null;
  }

  async listPatients(therapist: AuthenticatedUser) {
    const conns = await this.prisma.connection.findMany({
      where: { therapistId: therapist.id, state: ConnectionState.active },
    });
    return conns.map((c) => ({ patientId: c.patientId, connectionId: c.id, state: c.state }));
  }

  async hasActiveConnection(therapistId: string, patientId: string): Promise<boolean> {
    const c = await this.prisma.connection.findFirst({
      where: { therapistId, patientId, state: ConnectionState.active },
    });
    return !!c;
  }
}
