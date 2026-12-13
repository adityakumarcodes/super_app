import { Module } from '@nestjs/common';
import { DeepgramController } from './deepgram.controller';
import { DeepgramService } from './deepgram.service';
import { NotesModule } from '../notes/notes.module';

@Module({
  imports: [NotesModule],
  controllers: [DeepgramController],
  providers: [DeepgramService],
})
export class DeepgramModule {}
