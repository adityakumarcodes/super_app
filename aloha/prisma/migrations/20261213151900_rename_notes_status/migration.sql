ALTER TABLE "notes_page" RENAME COLUMN "row_Sts_Cd" TO "status";
ALTER TABLE "notes_block" RENAME COLUMN "row_Sts_Cd" TO "status";

ALTER INDEX "notes_page_userId_row_Sts_Cd_idx"
    RENAME TO "notes_page_userId_status_idx";
ALTER INDEX "notes_block_noteId_row_Sts_Cd_idx"
    RENAME TO "notes_block_noteId_status_idx";
