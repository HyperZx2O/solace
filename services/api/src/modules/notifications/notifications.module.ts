import { Module } from '@nestjs/common';
import { DeviceRepository } from './device.repository';
import { DeviceService } from './device.service';
import { NotificationPreferenceRepository } from './notification-preference.repository';
import { NotificationPreferenceService } from './notification-preference.service';
import { DeviceController, NotificationPreferenceController } from './notifications.controller';
import { FcmPushSender, SendGridEmailSender, WebhookSmsSender } from './notification-sender';

@Module({
  controllers: [DeviceController, NotificationPreferenceController],
  providers: [
    DeviceRepository,
    DeviceService,
    NotificationPreferenceRepository,
    NotificationPreferenceService,
    FcmPushSender,
    SendGridEmailSender,
    WebhookSmsSender,
  ],
  exports: [DeviceService, NotificationPreferenceService, FcmPushSender, SendGridEmailSender, WebhookSmsSender],
})
export class NotificationsModule {}
