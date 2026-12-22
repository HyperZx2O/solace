import type { PrismaService } from '../../src/common/prisma.service';
import { JobsService } from '../../src/modules/jobs/jobs.service';

function service(prisma: Partial<Record<string, unknown>>) {
  return new JobsService(
    prisma as unknown as PrismaService,
    { status: async () => ({ level: 'level1' }) } as never,
    { purge: async () => ({ crisisDeleted: 0, accessLogDeleted: 0 }) } as never,
    { retryQueuedScans: async () => 4 } as never,
  );
}

describe('maintenance jobs', () => {
  it('checks expired therapist licences', async () => {
    let args: unknown;
    const result = await service({
      therapistProfile: {
        updateMany: async (input: unknown) => {
          args = input;
          return { count: 2 };
        },
      },
    }).licenceCheck();
    expect(result).toBe(2);
    expect(args).toMatchObject({
      data: { verificationStatus: 'suspended' },
    });
  });

  it('delegates queued journal scan retries to the journal service', async () => {
    await expect(service({}).aiQueueRetry()).resolves.toBe(4);
  });

  it('counts inactive patients without reading clinical content', async () => {
    let args: unknown;
    const result = await service({
      user: {
        count: async (input: unknown) => {
          args = input;
          return 3;
        },
      },
    }).inactivityCheck();
    expect(result).toBe(3);
    expect(args).toMatchObject({ where: { role: 'patient', status: 'active' } });
  });
});
