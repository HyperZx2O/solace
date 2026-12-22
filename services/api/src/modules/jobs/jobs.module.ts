import { Module } from '@nestjs/common';
import { PrivacyModule } from '../privacy/privacy.module';
import { JournalModule } from '../journal/journal.module';
import { RestrictionModule } from '../restriction/restriction.module';
import { JobsService } from './jobs.service';
import { MaintenanceScheduler } from './maintenance.scheduler';

@Module({
  imports: [RestrictionModule, PrivacyModule, JournalModule],
  providers: [JobsService, MaintenanceScheduler],
  exports: [JobsService],
})
export class JobsModule {}
