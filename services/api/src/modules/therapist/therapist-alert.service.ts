import { Injectable } from '@nestjs/common';
import { ApiError } from '../../common/errors';
import { CrisisRepository } from '../crisis/crisis.repository';
import type { AuthenticatedUser } from '../auth/auth.types';
import { InviteService } from './invite.service';
import { SessionRepository } from '../auth/session.repository';
import { TherapistService } from './therapist.service';

type DetailedAlert = NonNullable<Awaited<ReturnType<CrisisRepository['findAlertDetailed']>>>;

@Injectable()
export class TherapistAlertService {
  constructor(
    private readonly crisisRepo: CrisisRepository,
    private readonly invites: InviteService,
    private readonly sessions: SessionRepository,
    private readonly therapist: TherapistService,
  ) {}

  private async requireFreshSession(user: AuthenticatedUser): Promise<void> {
    await this.therapist.requirePatientAccess(user.id);
    const found = await this.sessions.findActiveWithUser(user.sessionId);
    const started = found?.session?.createdAt ?? user.createdAt;
    const ageMs = Date.now() - started.getTime();
    if (ageMs > 4 * 60 * 60 * 1000) {
      throw new ApiError('REAUTH_REQUIRED', 'Re-authentication required');
    }
  }

  private view(alert: DetailedAlert) {
    const checklist =
      alert.checklist !== null &&
      typeof alert.checklist === 'object' &&
      !Array.isArray(alert.checklist)
        ? (alert.checklist as Record<string, boolean>)
        : {};
    return {
      id: alert.id,
      patientId: alert.userId,
      state: alert.state,
      tier: alert.event.tier,
      escalatedExternal: alert.escalatedExternal,
      createdAt: alert.createdAt,
      elapsedSeconds: Math.max(0, Math.floor((Date.now() - alert.createdAt.getTime()) / 1000)),
      reviewedAt: alert.reviewedAt,
      undoDeadline: alert.undoDeadline,
      checklist,
      history: alert.events.map((event) => ({
        fromState: event.fromState,
        toState: event.toState,
        actor: event.actor,
        at: event.at,
      })),
    };
  }

  async listAlerts(user: AuthenticatedUser) {
    await this.requireFreshSession(user);
    const patients = await this.invites.listPatients(user);
    const alerts = await this.crisisRepo.listOpenAlertsForUsersDetailed(
      patients.map((p) => p.patientId),
    );
    return alerts.map((alert) => this.view(alert));
  }

  async getAlert(user: AuthenticatedUser, alertId: string) {
    await this.requireFreshSession(user);
    const alert = await this.crisisRepo.findAlertDetailed(alertId);
    if (!alert) throw new ApiError('NOT_FOUND', 'Alert not found');
    const ok = await this.invites.hasActiveConnection(user.id, alert.userId);
    if (!ok) throw new ApiError('NOT_FOUND', 'Alert not found');
    return this.view(alert);
  }

  async review(user: AuthenticatedUser, alertId: string) {
    await this.requireFreshSession(user);
    await this.getAlert(user, alertId);
    const reviewedAt = new Date();
    const undoDeadline = new Date(reviewedAt.getTime() + 60_000);
    await this.crisisRepo.transitionAlert(alertId, 'acknowledge', 'therapist', 'reviewed');
    await this.crisisRepo.setAlertReviewWindow(alertId, reviewedAt, undoDeadline);
    const updated = await this.crisisRepo.findAlertDetailed(alertId);
    return this.view(updated!);
  }

  async undoReview(user: AuthenticatedUser, alertId: string) {
    await this.requireFreshSession(user);
    const alert = await this.getAlert(user, alertId);
    if (alert.undoDeadline && new Date() > alert.undoDeadline) {
      throw new ApiError('UNDO_WINDOW_CLOSED', 'Undo window closed');
    }
    await this.crisisRepo.transitionAlert(alertId, 'undo_acknowledge', 'therapist', 'undo');
    const updated = await this.crisisRepo.findAlertDetailed(alertId);
    return this.view(updated!);
  }

  async resolve(user: AuthenticatedUser, alertId: string, checklist: Record<string, boolean>) {
    await this.requireFreshSession(user);
    await this.getAlert(user, alertId);
    const allChecked =
      Object.values(checklist).every(Boolean) && Object.keys(checklist).length >= 3;
    if (!allChecked) throw new ApiError('VALIDATION_FAILED', 'All checklist items required');
    await this.crisisRepo.transitionAlert(alertId, 'resolve', 'therapist', 'resolved');
    await this.crisisRepo.completeResolve(alertId, checklist);
    const updated = await this.crisisRepo.findAlertDetailed(alertId);
    return this.view(updated!);
  }
}
