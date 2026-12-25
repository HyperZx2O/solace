import { Inject, Injectable, type OnModuleDestroy, type OnModuleInit } from '@nestjs/common';
import { Worker } from 'bullmq';
import { RedisService } from '../../common/redis.service';
import { CrisisRepository } from './crisis.repository';
import { isEscalationStopped } from './alert-state';
import { AlertState, SafetyFlagReason } from '../../common/enums';
import { ESCALATION_QUEUE, type EscalationJobData } from './escalation.queue';
import { CONFIG } from '../../config/config';
import { LOGGER } from '../../common/logger.module';
import type { Logger } from '../../common/logger';
import type { AppConfig } from '../../config/config';
import { FcmPushSender, SendGridEmailSender, WebhookSmsSender } from '../notifications/notification-sender';

export interface EscalationDispatchDeps {
  repo: CrisisRepository;
  push: FcmPushSender;
  email: SendGridEmailSender;
  sms: WebhookSmsSender;
  config: AppConfig;
  logger: { info: (o: object, m?: string) => void; warn: (o: object, m?: string) => void; error: (o: object, m?: string) => void };
}

/**
 * Fire one escalation step: notify the active therapist (push to every
 * registered device + email), and at t6h SMS the organisation neutrally
 * (OD-13: no clinical detail). SMS failure (or no organisation number
 * configured) writes a safety_team flag on the patient. Push/email failures
 * are logged only — the next step retries by construction.
 */
export async function dispatchEscalation(deps: EscalationDispatchDeps, job: EscalationJobData): Promise<void> {
  const { repo, push, email, sms, config, logger } = deps;
  const therapist = await repo.findActiveTherapist(job.userId);
  if (therapist) {
    for (const token of await repo.therapistDeviceTokens(therapist.id)) {
      await push
        .send({
          token,
          title: 'Solace',
          body: 'A patient needs your attention. Open Solace for details.',
          alertId: job.alertId,
          step: job.step,
        })
        .catch((err) => logger.warn({ err: (err as Error).message, alertId: job.alertId }, 'push failed'));
    }
    if (therapist.email) {
      await email
        .send({
          to: therapist.email,
          subject: 'Solace: a patient needs your attention',
          text: 'A patient has an open crisis alert. Open Solace for details.',
        })
        .catch((err) => logger.warn({ err: (err as Error).message, alertId: job.alertId }, 'email failed'));
    }
  }
  if (job.step === 't6h') {
    if (config.organisationSmsNumber) {
      await sms
        .send({
          to: config.organisationSmsNumber,
          body: `[Solace] A user needs support. Callback: ${config.organisationSmsNumber}`,
        })
        .catch(async (err) => {
          logger.error({ err: (err as Error).message, alertId: job.alertId }, 'organisation SMS failed');
          await repo.createSafetyFlag(job.userId, SafetyFlagReason.sms_delivery_failed);
        });
    } else {
      await repo.createSafetyFlag(job.userId, SafetyFlagReason.sms_delivery_failed);
    }
  }
}

@Injectable()
export class EscalationProcessor implements OnModuleInit, OnModuleDestroy {
  private worker: Worker<EscalationJobData> | null = null;

  constructor(
    private readonly redisService: RedisService,
    private readonly repo: CrisisRepository,
    private readonly push: FcmPushSender,
    private readonly email: SendGridEmailSender,
    private readonly sms: WebhookSmsSender,
    @Inject(CONFIG) private readonly config: AppConfig,
    @Inject(LOGGER) private readonly logger: Logger,
  ) {}

  onModuleInit(): void {
    this.worker = new Worker<EscalationJobData>(
      ESCALATION_QUEUE,
      async (job) => {
        const alert = await this.repo.findAlert(job.data.alertId);
        if (!alert) return;
        if (isEscalationStopped(alert.state as AlertState)) return;
        await dispatchEscalation(
          { repo: this.repo, push: this.push, email: this.email, sms: this.sms, config: this.config, logger: this.logger },
          job.data,
        );
        if (job.data.step === 't6h') {
          await this.repo.markEscalatedExternal(alert.id);
          await this.repo
            .transitionAlert(alert.id, 'close', 'system', 'auto_escalated_external')
            .catch(() => undefined);
        }
        this.logger.info({ alertId: alert.id, step: job.data.step }, 'escalation step fired');
      },
      { connection: this.redisService.client },
    );
    this.worker.on('failed', (job, err) => {
      this.logger.error({ jobId: job?.id, err: err.message }, 'escalation job failed');
    });
  }

  async onModuleDestroy(): Promise<void> {
    if (this.worker) await this.worker.close();
  }
}
