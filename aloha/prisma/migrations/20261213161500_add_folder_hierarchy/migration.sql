ALTER TABLE "notes_folder" ADD COLUMN "parentId" INTEGER;

CREATE INDEX "notes_folder_parentId_idx" ON "notes_folder"("parentId");

ALTER TABLE "notes_folder" ADD CONSTRAINT "notes_folder_parentId_fkey"
    FOREIGN KEY ("parentId") REFERENCES "notes_folder"("id")
    ON DELETE SET NULL ON UPDATE CASCADE;
