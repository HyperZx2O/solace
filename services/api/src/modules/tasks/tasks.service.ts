import { Injectable } from '@nestjs/common';
import { ApiError } from '../../common/errors';
import { PrismaService } from '../../common/prisma.service';
import { Stage } from '../../common/enums';
import { AiService } from '../ai/ai.service';

@Injectable()
export class TasksService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly ai: AiService,
  ) {}

  private async currentStage(userId: string): Promise<Stage> {
    const state = await this.prisma.stageState.findUnique({ where: { userId } });
    return ((state?.stage as Stage | undefined) ?? Stage.stage1) as Stage;
  }

  private async eligibleCandidates(userId: string) {
    const stage = await this.currentStage(userId);
    const items = await this.prisma.taskLibraryItem.findMany({
      where: { status: 'approved', stage },
      orderBy: { key: 'asc' },
    });
    return { stage, items };
  }

  async today(userId: string) {
    const assignedFor = startOfDay(new Date());
    let assignment = await this.prisma.taskAssignment.findUnique({
      where: { userId_assignedFor: { userId, assignedFor } },
    });
    if (!assignment) {
      const { stage, items } = await this.eligibleCandidates(userId);
      if (items.length === 0) throw new ApiError('NOT_FOUND', 'No approved tasks available');
      const picked = await this.ai.chooseTask({
        stage,
        candidates: items.map((item) => ({
          taskKey: item.key,
          title: item.key,
          category: item.category,
        })),
      });
      assignment = await this.prisma.taskAssignment.create({
        data: {
          userId,
          taskKey: picked.taskKey,
          assignedFor,
          rationale: picked.reason,
        },
      });
    }
    const checkInDone =
      (await this.prisma.checkIn.count({
        where: { userId, createdAt: { gte: assignedFor } },
      })) > 0;
    return {
      task: toTaskView(assignment),
      canSwap: !assignment.swapReason,
      checkInDone,
      reflectionAvailable: Boolean(assignment.completedAt),
    };
  }

  async history(userId: string) {
    const assignments = await this.prisma.taskAssignment.findMany({
      where: { userId },
      orderBy: { assignedFor: 'desc' },
      take: 30,
    });
    return assignments.map(toTaskView);
  }

  async complete(userId: string, taskId: string) {
    const item = await this.prisma.taskAssignment.findFirst({
      where: { id: taskId, userId },
    });
    if (!item) throw new ApiError('NOT_FOUND', 'Task not found');
    if (item.completedAt) return toTaskView(item);
    const updated = await this.prisma.taskAssignment.update({
      where: { id: item.id },
      data: { completedAt: new Date() },
    });
    return toTaskView(updated);
  }

  async swap(userId: string) {
    const assignedFor = startOfDay(new Date());
    const assignment = await this.prisma.taskAssignment.findUnique({
      where: { userId_assignedFor: { userId, assignedFor } },
    });
    if (!assignment) {
      throw new ApiError('NOT_FOUND', 'No task assigned today');
    }
    if (assignment.swapReason) {
      throw new ApiError('CONFLICT', 'Only one task swap per day');
    }
    const stage = await this.currentStage(userId);
    const items = await this.prisma.taskLibraryItem.findMany({
      where: { status: 'approved', stage },
      orderBy: { key: 'asc' },
    });
    const alternatives = items.filter((item) => item.key !== assignment.taskKey);
    if (alternatives.length === 0) {
      throw new ApiError('NOT_FOUND', 'No alternative task available');
    }
    const picked = await this.ai.chooseTask({
      stage,
      candidates: alternatives.map((item) => ({
        taskKey: item.key,
        title: item.key,
        category: item.category,
      })),
    });
    const updated = await this.prisma.taskAssignment.update({
      where: { id: assignment.id },
      data: {
        taskKey: picked.taskKey,
        swapReason: 'requested',
        rationale: picked.reason,
      },
    });
    return toTaskView(updated);
  }

  async feedback(userId: string, taskId: string, helpRating: number) {
    const assignment = await this.prisma.taskAssignment.findFirst({
      where: { id: taskId, userId },
    });
    if (!assignment) throw new ApiError('NOT_FOUND', 'Task not found');
    await this.prisma.taskAssignment.update({
      where: { id: assignment.id },
      data: { helpRating },
    });
    return null;
  }

  async why(userId: string, taskId: string) {
    const assignment = await this.prisma.taskAssignment.findFirst({
      where: { id: taskId, userId },
    });
    if (!assignment) throw new ApiError('NOT_FOUND', 'Task not found');
    return {
      taskKey: assignment.taskKey,
      reason: assignment.rationale ?? 'A safe starting point from today’s available tasks.',
    };
  }
}

function startOfDay(date: Date): Date {
  const copy = new Date(date);
  copy.setHours(0, 0, 0, 0);
  return copy;
}

function toTaskView(assignment: {
  id: string;
  taskKey: string;
  assignedFor: Date;
  completedAt: Date | null;
  swapReason: string | null;
  rationale?: string | null;
}) {
  return {
    id: assignment.id,
    taskKey: assignment.taskKey,
    title: assignment.taskKey,
    assignedFor: assignment.assignedFor.toISOString().slice(0, 10),
    completedAt: assignment.completedAt?.toISOString() ?? null,
    swapReason: assignment.swapReason,
    rationale: assignment.rationale ?? null,
  };
}
