import { Injectable, InternalServerErrorException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { NotesService } from '../notes/notes.service';
import {
  parseCreateNoteInput,
  parseUpdateNoteInput,
} from '../notes/notes.dto';
import type { SaveTranscriptDto } from './save-transcript.dto';

@Injectable()
export class DeepgramService {
  constructor(
    private readonly configService: ConfigService,
    private readonly notesService: NotesService,
  ) {}

  async generateTemporaryToken() {
    const apiKey = this.configService.get<string>('DEEPGRAM_API_KEY');
    if (!apiKey) {
      throw new InternalServerErrorException('DEEPGRAM_API_KEY is missing');
    }

    const response = await fetch('https://api.deepgram.com/v1/auth/grant', {
      method: 'POST',
      headers: {
        Authorization: `Token ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ ttl_seconds: 30 }),
    });

    if (!response.ok) {
      const errorBody = await response.text();
      throw new InternalServerErrorException(
        `Deepgram token grant failed: ${errorBody}`,
      );
    }

    return response.json();
  }

  async saveTranscript(userId: string, dto: SaveTranscriptDto) {
    const input = {
      ...(dto.title ? { title: dto.title } : {}),
      ...(dto.folderId !== undefined ? { folderId: dto.folderId } : {}),
      content: dto.transcript,
    };

    if (dto.noteId) {
      return this.notesService.updatePage(
        dto.noteId,
        userId,
        parseUpdateNoteInput(input),
      );
    }

    return this.notesService.createPage(
      userId,
      parseCreateNoteInput({ ...input, title: dto.title || 'Voice Note' }),
    );
  }
}
