-- Staging Table DDL (Updated to match exact assessment requirements)
-- Optimized for high-volume ingestion (billions of records)

CREATE OR REPLACE TABLE STG_MEMBER_PROFILE (
    -- Natural key as per requirement: Member_Name
    MEMBER_NAME             VARCHAR(255) NOT NULL,
    MEMBER_ID               VARCHAR(18) NOT NULL, -- Changed to VARCHAR(18) per spec
    ENROLLMENT_DATE         DATE NOT NULL,
    LAST_FLIGHT_DATE        DATE,
    TIER_CODE               CHAR(5),
    AGENT_NAME              VARCHAR(255),
    STATE                   CHAR(5),
    COUNTRY                 CHAR(5), -- Used for routing to Table_India, etc.
    POST_CODE               INTEGER,
    DOB                     DATE,
    IS_ACTIVE               CHAR(1), -- 'A' for Active

    -- Derived / Metadata fields
    SOURCE_FILE_NAME        VARCHAR(255),
    SOURCE_ROW_NUMBER       INTEGER,
    LOAD_TIMESTAMP          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    IS_QUARANTINED          BOOLEAN DEFAULT FALSE,
    QUARANTINE_REASON       VARCHAR(500),

    -- Primary key for deduplication
    CONSTRAINT PK_STG_MEMBER PRIMARY KEY (MEMBER_NAME, MEMBER_ID)
)
DATA_RETENTION_TIME_IN_DAYS = 1;

-- Clustering by Country for massive parallelism in routing
ALTER TABLE STG_MEMBER_PROFILE CLUSTER BY (COUNTRY, IS_QUARANTINED);
