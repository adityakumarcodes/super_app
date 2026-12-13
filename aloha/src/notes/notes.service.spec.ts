import { Test } from '@nestjs/testing';
import { PrismaService } from '../prisma/prisma.service';
import { StorageService } from '../storage/storage.service';
import { NotesService } from './notes.service';

jest.mock('../prisma/prisma.service', () => ({
  PrismaService: class PrismaService {},
}));
jest.mock('../generated/prisma/client', () => ({
  Prisma: {
    PrismaClientKnownRequestError: class PrismaClientKnownRequestError extends Error {},
  },
}));
jest.mock('../storage/storage.service', () => ({
  StorageService: class StorageService {},
}));

type StoredFolder = {
  id: number;
  userId: string;
  name: string;
  createdAt: Date;
};

class NotesPrismaMock {
  private folders: StoredFolder[] = [];
  private nextFolderId = 1;

  notesFolder = {
    create: jest.fn(({ data }: { data: { userId: string; name: string } }) => {
      const folder = {
        id: this.nextFolderId++,
        ...data,
        createdAt: new Date(),
      };
      this.folders.push(folder);
      return folder;
    }),
    findMany: jest.fn(({ where }: { where: { userId: string } }) =>
      this.folders
        .filter((folder) => folder.userId === where.userId)
        .sort((a, b) => a.name.localeCompare(b.name))
        .map(({ id, name, createdAt }) => ({ id, name, createdAt })),
    ),
  };
  notesPage = {
    findMany: jest.fn().mockResolvedValue([]),
    findFirst: jest.fn().mockResolvedValue({ id: 42 }),
    update: jest.fn().mockResolvedValue({}),
  };
  notesBlock = {
    updateMany: jest.fn().mockResolvedValue({ count: 1 }),
  };

  $transaction<T>(callback: (tx: NotesPrismaMock) => Promise<T>): Promise<T> {
    return callback(this);
  }
}

describe('NotesService folders', () => {
  let service: NotesService;
  let prisma: NotesPrismaMock;
  let storage: {
    getSignedUrl: jest.Mock;
    upload: jest.Mock;
    delete: jest.Mock;
  };

  beforeEach(async () => {
    prisma = new NotesPrismaMock();
    storage = {
      getSignedUrl: jest.fn(),
      upload: jest.fn(),
      delete: jest.fn(),
    };

    const moduleRef = await Test.createTestingModule({
      providers: [
        NotesService,
        { provide: PrismaService, useValue: prisma },
        { provide: StorageService, useValue: storage },
      ],
    }).compile();
    service = moduleRef.get(NotesService);
  });

  it('creates and lists the three requested folders for their owner', async () => {
    const names = ['My Notes', 'My Skills', 'TODOS'];
    await Promise.all(
      names.map((name) => service.createFolder('user-1', name)),
    );

    const result = await service.findAllFolders('user-1');
    expect(result.map((folder) => folder.name)).toEqual(names);
    await expect(service.findAllFolders('user-2')).resolves.toEqual([]);
  });

  it('marks a note and its active blocks deleted without removing files', async () => {
    await service.deletePage(42, 'user-1');

    expect(prisma.notesPage.findFirst).toHaveBeenCalledWith({
      where: { id: 42, userId: 'user-1', status: 'A' },
      select: { id: true },
    });
    expect(prisma.notesBlock.updateMany).toHaveBeenCalledWith({
      where: { noteId: 42, status: 'A' },
      data: { status: 'D' },
    });
    expect(prisma.notesPage.update).toHaveBeenCalledWith({
      where: { id: 42 },
      data: { status: 'D' },
    });
    expect(storage.delete).not.toHaveBeenCalled();
  });

  it('hides deleted notes and blocks from reads', async () => {
    prisma.notesPage.findMany.mockResolvedValue([]);
    await service.findAllPages('user-1');

    expect(prisma.notesPage.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { userId: 'user-1', status: 'A' },
      }),
    );

    prisma.notesPage.findFirst.mockResolvedValue({
      id: 42,
      imageUrl: null,
      blocks: [],
    });
    await service.findPageWithBlocks(42, 'user-1');
    expect(prisma.notesPage.findFirst).toHaveBeenLastCalledWith({
      where: { id: 42, userId: 'user-1', status: 'A' },
      include: {
        blocks: {
          where: { status: 'A' },
          orderBy: { order: 'asc' },
        },
      },
    });
  });
});
