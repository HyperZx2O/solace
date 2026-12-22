import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { IsIn, IsOptional, IsString, MaxLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import type { AuthenticatedUser } from '../auth/auth.types';
import { ChatService } from './chat.service';

class ChatMessageDto {
  @IsOptional()
  @IsString()
  @MaxLength(36)
  conversationId?: string;

  @IsString()
  @MaxLength(4000)
  text!: string;
}

class ChatShareDto {
  @IsIn(['disabled', 'summary_only', 'approved_excerpts'])
  mode!: 'disabled' | 'summary_only' | 'approved_excerpts';
}

@Controller('v1/patient/chat')
@Roles('patient')
export class ChatController {
  constructor(private readonly chat: ChatService) {}

  @Get('conversations')
  list(@CurrentUser() user: AuthenticatedUser) {
    return this.chat.list(user);
  }

  @Post('messages')
  send(@CurrentUser() user: AuthenticatedUser, @Body() dto: ChatMessageDto) {
    return this.chat.send(user, dto);
  }

  @Get('conversations/:id')
  getConversation(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id', new ParseUUIDPipe()) id: string,
  ) {
    return this.chat.getConversation(user, id);
  }

  @Delete('conversations/:id')
  deleteConversation(
    @CurrentUser() user: AuthenticatedUser,
    @Param('id', new ParseUUIDPipe()) id: string,
  ) {
    return this.chat.deleteConversation(user, id);
  }

  @Post('sharing')
  setSharing(@CurrentUser() user: AuthenticatedUser, @Body() dto: ChatShareDto) {
    return this.chat.setSharing(user, dto.mode);
  }
}
