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
  parentId: number | null;
  name: string;
  createdAt: Date;
};

class NotesPrismaMock {
  private folders: StoredFolder[] = [];
  private nextFolderId = 1;

  notesFolder = {
    create: jest.fn(
      ({
        data,
      }: {
        data: { userId: string; name: string; parentId: number | null };
      }) => {
        const folder = {
          id: this.nextFolderId++,
          ...data,
          createdAt: new Date(),
        };
        this.folders.push(folder);
        return folder;
      },
    ),
    findMany: jest.fn(({ where }: { where: { userId: string } }) =>
      this.folders
        .filter((folder) => folder.userId === where.userId)
        .sort((a, b) => a.id - b.id)
        .map(({ id, name, parentId, createdAt }) => ({
          id,
          name,
          parentId,
          createdAt,
        })),
    ),
    findFirst: jest.fn(({ where }: { where: { id: number; userId: string } }) =>
      this.folders.find(
        (folder) => folder.id === where.id && folder.userId === where.userId,
      ),
    ),
    update: jest.fn(
      ({ where, data }: { where: { id: number }; data: { name: string } }) => {
        const folder = this.folders.find((item) => item.id === where.id);
        if (!folder) throw new Error('Folder not found in test store.');
        folder.name = data.name;
        return folder;
      },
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
    for (const name of names) {
      await service.createFolder('user-1', name);
    }

    const result = await service.findAllFolders('user-1');
    expect(result.map((folder) => folder.name)).toEqual(names);
    await expect(service.findAllFolders('user-2')).resolves.toEqual([]);
  });

  it('orders folders by ID rather than name', async () => {
    const first = await service.createFolder('user-1', 'Zulu');
    const second = await service.createFolder('user-1', 'Alpha');

    const folders = await service.findAllFolders('user-1');

    expect(folders.map((folder) => folder.id)).toEqual([first.id, second.id]);
    expect(prisma.notesFolder.findMany).toHaveBeenLastCalledWith({
      where: { userId: 'user-1' },
      orderBy: { id: 'asc' },
      select: { id: true, name: true, parentId: true, createdAt: true },
    });
  });

  it('creates nested folders only under a folder owned by the user', async () => {
    const parent = await service.createFolder('user-1', 'Parent');
    const child = await service.createFolder('user-1', 'Child', parent.id);

    expect(child.parentId).toBe(parent.id);
    await expect(
      service.createFolder('user-2', 'Unauthorized child', parent.id),
    ).rejects.toThrow('Parent folder not found.');
    await expect(service.findAllFolders('user-1')).resolves.toEqual(
      expect.arrayContaining([
        expect.objectContaining({ id: parent.id, parentId: null }),
        expect.objectContaining({ id: child.id, parentId: parent.id }),
      ]),
    );
  });

  it('renames a folder and rejects folders owned by another user', async () => {
    const folder = await service.createFolder('user-1', 'My Notes');
    const renamed = await service.renameFolder(folder.id, 'user-1', 'Personal');

    expect(renamed.name).toBe('Personal');
    await expect(service.findAllFolders('user-1')).resolves.toEqual([
      expect.objectContaining({ id: folder.id, name: 'Personal' }),
    ]);
    await expect(
      service.renameFolder(folder.id, 'user-2', 'Other'),
    ).rejects.toThrow('Folder not found.');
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
