import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Prisma } from '../generated/prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import type { NoteInput, NoteBlockInput } from './notes.dto';
import { blocksToContent } from './notes.format';
import { StorageService } from '../storage/storage.service';

type StoredBlock = { type: string; data: Prisma.JsonValue };

const isHttpUrl = (value: string) => /^https?:\/\//i.test(value);
const activeStatus = 'A';
const deletedStatus = 'D';

/** Returns the `file` object of a block's data (image blocks), if any. */
function imageFile(data: unknown): Record<string, unknown> | undefined {
  const file =
    data && typeof data === 'object' && !Array.isArray(data)
      ? (data as Record<string, unknown>).file
      : undefined;
  return file && typeof file === 'object' && !Array.isArray(file)
    ? (file as Record<string, unknown>)
    : undefined;
}

@Injectable()
export class NotesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly storageService: StorageService,
  ) {}

  private readonly pageWithBlocks = {
    include: {
      blocks: {
        where: { status: activeStatus },
        orderBy: { order: 'asc' },
      },
    },
  } as const;

  /** Signs a stored file path for display. http URLs pass through; anything else, or a signing failure, gives null. */
  private async displayUrl(
    value: unknown,
    userId: string,
  ): Promise<string | null> {
    if (typeof value !== 'string' || !value) return null;
    if (isHttpUrl(value)) return value;
    try {
      return (await this.storageService.getSignedUrl(value, userId)).url;
    } catch {
      return null;
    }
  }

  /** Adds `coverUrl` (signed) next to `imageUrl` (the storage path used for writes). */
  private async present<P extends { imageUrl: string | null }>(
    page: P,
    userId: string,
  ) {
    return { ...page, coverUrl: await this.displayUrl(page.imageUrl, userId) };
  }

  /**
   * Shapes a full page the same way for every client: `coverUrl`, a signed
   * `file.url` on image blocks (`file.path` is kept for saving) and `content`,
   * the note as text (null when it cannot be written as text).
   */
  private async presentWithBlocks<
    P extends { imageUrl: string | null; blocks: StoredBlock[] },
  >(page: P, userId: string) {
    const blocks = await Promise.all(
      page.blocks.map(async (block) => {
        const file = imageFile(block.data);
        const url = file
          ? await this.displayUrl(file.path ?? file.url, userId)
          : null;
        if (!url) return block;
        return {
          ...block,
          data: {
            ...(block.data as Prisma.JsonObject),
            file: { ...file, url },
          },
        };
      }),
    );

    return {
      ...(await this.present(page, userId)),
      blocks,
      content: blocksToContent(page.blocks),
    };
  }

  async findAllPages(userId: string) {
    const pages = await this.prisma.notesPage.findMany({
      where: { userId, status: activeStatus },
      orderBy: { updatedAt: 'desc' },
      select: {
        id: true,
        userId: true,
        title: true,
        imageUrl: true,
        folderId: true,
        createdAt: true,
        updatedAt: true,
      },
    });

    return Promise.all(pages.map((page) => this.present(page, userId)));
  }

  async findAllFolders(userId: string) {
    return this.prisma.notesFolder.findMany({
      where: { userId },
      orderBy: { id: 'asc' },
      select: { id: true, name: true, parentId: true, createdAt: true },
    });
  }

  async createFolder(
    userId: string,
    name: string,
    parentId: number | null = null,
  ) {
    try {
      if (parentId !== null) {
        const parent = await this.prisma.notesFolder.findFirst({
          where: { id: parentId, userId },
          select: { id: true },
        });
        if (!parent) {
          throw new NotFoundException('Parent folder not found.');
        }
      }

      return await this.prisma.notesFolder.create({
        data: { userId, name, parentId },
        select: { id: true, name: true, parentId: true, createdAt: true },
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002'
      ) {
        throw new ConflictException('A folder with this name already exists.');
      }
      throw error;
    }
  }

  async renameFolder(id: number, userId: string, name: string) {
    try {
      return await this.prisma.$transaction(async (tx) => {
        const existing = await tx.notesFolder.findFirst({
          where: { id, userId },
          select: { id: true },
        });
        if (!existing) {
          throw new NotFoundException('Folder not found.');
        }

        return tx.notesFolder.update({
          where: { id: existing.id },
          data: { name },
          select: { id: true, name: true, parentId: true, createdAt: true },
        });
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002'
      ) {
        throw new ConflictException('A folder with this name already exists.');
      }
      throw error;
    }
  }

  async deleteFolder(id: number, userId: string) {
    const result = await this.prisma.notesFolder.deleteMany({
      where: { id, userId },
    });
    if (result.count === 0) {
      throw new NotFoundException('Folder not found.');
    }
  }

  async findPageWithBlocks(id: number, userId: string) {
    const page = await this.prisma.notesPage.findFirst({
      where: { id, userId, status: activeStatus },
      ...this.pageWithBlocks,
    });

    if (!page) {
      throw new NotFoundException('Note not found.');
    }

    return this.presentWithBlocks(page, userId);
  }

  async findBlocksByPage(id: number, userId: string) {
    const page = await this.findPageWithBlocks(id, userId);
    return page.blocks;
  }

  /** Sets each block's order and drops expiring signed URLs: only `file.path` is stored. */
  private sanitizeBlocks(blocks?: NoteBlockInput[]) {
    return blocks?.map((block, order) => {
      const data = { ...block.data } as Record<string, unknown>;
      const file = imageFile(data);
      if (file?.path) {
        const stored = { ...file };
        delete stored.url;
        data.file = stored;
      }
      return { ...block, data: data as Prisma.InputJsonObject, order };
    });
  }

  async createPage(userId: string, input: NoteInput) {
    const blocks = this.sanitizeBlocks(input.blocks);
    if (input.folderId != null) {
      await this.assertFolderOwner(input.folderId, userId);
    }

    const page = await this.prisma.notesPage.create({
      data: {
        userId,
        folderId: input.folderId,
        title: input.title,
        imageUrl: input.imageUrl,
        blocks: blocks ? { create: blocks } : undefined,
      },
      ...this.pageWithBlocks,
    });

    return this.presentWithBlocks(page, userId);
  }

  /** Checks ownership and, when blocks are given, replaces all of them, in one transaction. */
  async updatePage(id: number, userId: string, input: NoteInput) {
    const blocks = this.sanitizeBlocks(input.blocks);

    const page = await this.prisma.$transaction(async (tx) => {
      const existing = await tx.notesPage.findFirst({
        where: { id, userId, status: activeStatus },
        select: { id: true },
      });

      if (!existing) {
        throw new NotFoundException('Note not found.');
      }

      if (input.folderId != null) {
        const folder = await tx.notesFolder.findFirst({
          where: { id: input.folderId, userId },
          select: { id: true },
        });
        if (!folder) {
          throw new NotFoundException('Folder not found.');
        }
      }

      return tx.notesPage.update({
        where: { id: existing.id },
        data: {
          folderId: input.folderId,
          title: input.title,
          imageUrl: input.imageUrl,
          blocks:
            blocks === undefined
              ? undefined
              : {
                  deleteMany: {},
                  create: blocks,
                },
        },
        ...this.pageWithBlocks,
      });
    });

    return this.presentWithBlocks(page, userId);
  }

  private async assertFolderOwner(folderId: number, userId: string) {
    const folder = await this.prisma.notesFolder.findFirst({
      where: { id: folderId, userId },
      select: { id: true },
    });
    if (!folder) {
      throw new NotFoundException('Folder not found.');
    }
  }

  /** Marks the page and its active blocks as deleted without removing their files. */
  async deletePage(id: number, userId: string) {
    await this.prisma.$transaction(async (tx) => {
      const page = await tx.notesPage.findFirst({
        where: { id, userId, status: activeStatus },
        select: { id: true },
      });

      if (!page) {
        throw new NotFoundException('Note not found.');
      }

      await tx.notesBlock.updateMany({
        where: { noteId: id, status: activeStatus },
        data: { status: deletedStatus },
      });
      await tx.notesPage.update({
        where: { id: page.id },
        data: { status: deletedStatus },
      });
    });
  }
}
