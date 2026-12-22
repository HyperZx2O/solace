import { Injectable, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { Queue, Worker } from 'bullmq';
import { RedisService } from '../../common/redis.service';
import { JobsService } from './jobs.service';

export const MAINTENANCE_QUEUE = 'maintenance';

type MaintenanceJob =
  'restrictionTick' | 'inactivityCheck' | 'licenceCheck' | 'aiQueueRetry' | 'retentionPurge';

/** Repeatable maintenance jobs, backed by Redis. Safe to restart. */
@Injectable()
export class MaintenanceScheduler implements OnModuleInit, OnModuleDestroy {
  private queue?: Queue<MaintenanceJob>;
  private worker?: Worker<MaintenanceJob>;

  constructor(
    private readonly redis: RedisService,
    private readonly jobs: JobsService,
  ) {}

  async onModuleInit(): Promise<void> {
    const connection = this.redis.client;
    this.queue = new Queue<MaintenanceJob>(MAINTENANCE_QUEUE, { connection });
    const schedules: Array<[MaintenanceJob, string]> = [
      ['restrictionTick', '0 * * * *'],
      ['inactivityCheck', '30 8 * * *'],
      ['licenceCheck', '0 3 * * *'],
      ['aiQueueRetry', '*/15 * * * *'],
      ['retentionPurge', '0 2 * * *'],
    ];
    for (const [name, pattern] of schedules) {
      await this.queue.add(name, name, {
        jobId: name,
        repeat: { pattern },
        removeOnComplete: true,
      });
    }
    this.worker = new Worker<MaintenanceJob>(
      MAINTENANCE_QUEUE,
      async (job) => {
        switch (job.data) {
          case 'restrictionTick':
            return this.jobs.restrictionTick();
          case 'inactivityCheck':
            return this.jobs.inactivityCheck();
          case 'licenceCheck':
            return this.jobs.licenceCheck();
          case 'aiQueueRetry':
            return this.jobs.aiQueueRetry();
          case 'retentionPurge':
            return this.jobs.retentionPurge();
        }
      },
      { connection },
    );
  }

  async onModuleDestroy(): Promise<void> {
    await this.worker?.close();
    await this.queue?.close();
  }
}
