import type { PrismaService } from '../../src/common/prisma.service';
import type { AiService } from '../../src/modules/ai/ai.service';
import { TasksService } from '../../src/modules/tasks/tasks.service';

function stubPrisma(overrides: Record<string, unknown> = {}): PrismaService {
  return {
    taskAssignment: {
      findUnique: async () => null,
      update: async () => ({}),
      ...(overrides.taskAssignment as object),
    },
    taskLibraryItem: {
      findMany: async () => [],
      ...(overrides.taskLibraryItem as object),
    },
    stageState: {
      findUnique: async () => ({ stage: 'stage1' }),
      ...(overrides.stageState as object),
    },
    checkIn: {
      count: async () => 0,
      ...(overrides.checkIn as object),
    },
    ...(overrides as object),
  } as unknown as PrismaService;
}

const fakeAi = {
  chooseTask: async (input: { candidates: Array<{ taskKey: string }> }) => ({
    taskKey: input.candidates[0]?.taskKey ?? 'walk',
    reason: 'Chosen for today.',
    provider: 'mock',
  }),
} as unknown as AiService;

const USER = 'user-1';
const TODAY_ASSIGNMENT = {
  id: 'a1',
  userId: USER,
  taskKey: 'walk',
  assignedFor: new Date(),
  completedAt: null,
  helpRating: null,
  swapReason: null,
  rationale: 'Existing reason.',
  createdAt: new Date(),
  updatedAt: new Date(),
};

describe('tasks.swap (R-SWAP-1)', () => {
  it('swaps to an alternative approved task once per day', async () => {
    let updated: { taskKey: string; swapReason: string; rationale: string } | undefined;
    const prisma = stubPrisma({
      taskAssignment: {
        findUnique: async () => TODAY_ASSIGNMENT,
        update: async (args: {
          data: { taskKey: string; swapReason: string; rationale: string };
        }) => {
          updated = args.data;
          return {
            ...TODAY_ASSIGNMENT,
            ...args.data,
          };
        },
      },
      taskLibraryItem: {
        findMany: async () => [
          { key: 'walk', category: 'movement' },
          { key: 'stretch', category: 'movement' },
        ],
      },
    });
    const result = await new TasksService(prisma, fakeAi).swap(USER);
    expect(result).toMatchObject({
      taskKey: 'stretch',
      swapReason: 'requested',
      rationale: 'Chosen for today.',
    });
    expect(updated).toEqual({
      taskKey: 'stretch',
      swapReason: 'requested',
      rationale: 'Chosen for today.',
    });
  });

  it('rejects a second swap on the same day', async () => {
    const prisma = stubPrisma({
      taskAssignment: {
        findUnique: async () => ({ ...TODAY_ASSIGNMENT, swapReason: 'requested' }),
      },
    });
    await expect(new TasksService(prisma, fakeAi).swap(USER)).rejects.toMatchObject({
      code: 'CONFLICT',
    });
  });

  it('requires a task and an alternative', async () => {
    await expect(new TasksService(stubPrisma(), fakeAi).swap(USER)).rejects.toMatchObject({
      code: 'NOT_FOUND',
    });
    const prisma = stubPrisma({
      taskAssignment: { findUnique: async () => TODAY_ASSIGNMENT },
      taskLibraryItem: { findMany: async () => [{ key: 'walk', category: 'movement' }] },
    });
    await expect(new TasksService(prisma, fakeAi).swap(USER)).rejects.toMatchObject({
      code: 'NOT_FOUND',
    });
  });

  it('selects only approved tasks in the patient stage and stores a rationale', async () => {
    let where: unknown;
    let created: unknown;
    const prisma = stubPrisma({
      stageState: { findUnique: async () => ({ stage: 'stage2' }) },
      taskLibraryItem: {
        findMany: async (args: { where: unknown }) => {
          where = args.where;
          return [{ key: 'walk', category: 'movement' }];
        },
      },
      taskAssignment: {
        findUnique: async () => null,
        create: async (args: { data: unknown }) => {
          created = args.data;
          return { ...TODAY_ASSIGNMENT, ...(args.data as object) };
        },
      },
    });
    const result = await new TasksService(prisma, fakeAi).today(USER);
    expect(where).toEqual({ status: 'approved', stage: 'stage2' });
    expect(created).toMatchObject({ taskKey: 'walk', rationale: 'Chosen for today.' });
    expect(result.task).toMatchObject({ taskKey: 'walk', rationale: 'Chosen for today.' });
  });
});
