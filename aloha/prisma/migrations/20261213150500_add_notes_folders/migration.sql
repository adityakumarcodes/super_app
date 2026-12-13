CREATE TABLE "notes_folder" (
    "id" SERIAL NOT NULL,
    "userId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notes_folder_pkey" PRIMARY KEY ("id")
);

ALTER TABLE "notes_page" ADD COLUMN "folderId" INTEGER;

CREATE UNIQUE INDEX "notes_folder_userId_name_key" ON "notes_folder"("userId", "name");
CREATE INDEX "notes_folder_userId_idx" ON "notes_folder"("userId");
CREATE INDEX "notes_page_folderId_idx" ON "notes_page"("folderId");

ALTER TABLE "notes_folder" ADD CONSTRAINT "notes_folder_userId_fkey"
    FOREIGN KEY ("userId") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "notes_page" ADD CONSTRAINT "notes_page_folderId_fkey"
    FOREIGN KEY ("folderId") REFERENCES "notes_folder"("id") ON DELETE SET NULL ON UPDATE CASCADE;
