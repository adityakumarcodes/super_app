import { Body, Controller, Get, Post } from '@nestjs/common';
import { Session, type UserSession } from '@thallesp/nestjs-better-auth';
import { DeepgramService } from './deepgram.service';
import type { SaveTranscriptDto } from './save-transcript.dto';

@Controller('deepgram')
export class DeepgramController {
  constructor(private readonly deepgramService: DeepgramService) {}

  @Get('token')
  async getToken(@Session() session: UserSession) {
    return this.deepgramService.generateTemporaryToken();
  }

  @Post('save')
  async saveTranscript(
    @Session() session: UserSession,
    @Body() dto: SaveTranscriptDto,
  ) {
    return this.deepgramService.saveTranscript(session.user.id, dto);
  }
}
