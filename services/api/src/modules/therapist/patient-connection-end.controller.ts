import { Controller, Delete, HttpCode, HttpStatus } from '@nestjs/common';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import type { AuthenticatedUser } from '../auth/auth.types';
import { InviteService } from './invite.service';

@Controller('v1/patient')
@Roles('patient')
export class PatientConnectionEndController {
  constructor(private readonly invites: InviteService) {}

  @Delete('connection')
  @HttpCode(HttpStatus.OK)
  endConnection(@CurrentUser() user: AuthenticatedUser) {
    return this.invites.endActiveConnection(user);
  }
}