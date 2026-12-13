ALTER TABLE "notes_page"
    ADD COLUMN "row_Sts_Cd" CHAR(1) NOT NULL DEFAULT 'A';

ALTER TABLE "notes_block"
    ADD COLUMN "row_Sts_Cd" CHAR(1) NOT NULL DEFAULT 'A';

CREATE INDEX "notes_page_userId_row_Sts_Cd_idx"
    ON "notes_page"("userId", "row_Sts_Cd");

CREATE INDEX "notes_block_noteId_row_Sts_Cd_idx"
    ON "notes_block"("noteId", "row_Sts_Cd");
