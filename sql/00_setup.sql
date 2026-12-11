-- ============================================
-- INCREMENTAL LOADING SUPPORT
-- ============================================

-- Watermark table to track last processed file state per source
CREATE TABLE IF NOT EXISTS PIPELINE_WATERMARK (
    SOURCE_FILE_NAME    VARCHAR(255) PRIMARY KEY,
    LAST_MODIFIED       TIMESTAMP_LTZ,
    LAST_ROW_COUNT      INTEGER,
    LAST_LOADED_AT      TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP(),
    LAST_RUN_ID         VARCHAR(100)
);

-- Create unique constraint on staging for idempotent inserts
ALTER TABLE STG_MEMBER_PROFILE
    ADD CONSTRAINT PK_STG_MEMBER_PROFILE_SOURCE UNIQUE (SOURCE_FILE_NAME, SOURCE_ROW_NUMBER);

-- Target tables need natural key for MERGE (MEMBER_ID + SOURCE_COUNTRY)
-- Add if not exists (safe to run multiple times)