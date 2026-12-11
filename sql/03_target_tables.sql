-- Target Tables per Country (Billions of records scale)
-- Names updated to Table_India, Table_USA, etc. per requirement

-- 1. India
CREATE OR REPLACE TABLE Table_India (
    MEMBER_NAME             VARCHAR(255) NOT NULL,
    MEMBER_ID               VARCHAR(18) NOT NULL,
    ENROLLMENT_DATE         DATE NOT NULL,
    LAST_FLIGHT_DATE        DATE,
    TIER_CODE               CHAR(5),
    AGENT_NAME              VARCHAR(255),
    STATE                   CHAR(5),
    COUNTRY                 CHAR(5),
    POST_CODE               INTEGER,
    DOB                     DATE,
    IS_ACTIVE               CHAR(1),
    LOAD_TIMESTAMP          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_TIMESTAMP       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    PRIMARY KEY (MEMBER_NAME, MEMBER_ID)
) CLUSTER BY (MEMBER_NAME);

-- 2. USA
CREATE OR REPLACE TABLE Table_USA (
    MEMBER_NAME             VARCHAR(255) NOT NULL,
    MEMBER_ID               VARCHAR(18) NOT NULL,
    ENROLLMENT_DATE         DATE NOT NULL,
    LAST_FLIGHT_DATE        DATE,
    TIER_CODE               CHAR(5),
    AGENT_NAME              VARCHAR(255),
    STATE                   CHAR(5),
    COUNTRY                 CHAR(5),
    POST_CODE               INTEGER,
    DOB                     DATE,
    IS_ACTIVE               CHAR(1),
    LOAD_TIMESTAMP          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_TIMESTAMP       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    PRIMARY KEY (MEMBER_NAME, MEMBER_ID)
) CLUSTER BY (MEMBER_NAME);

-- 3. Generic Target for other countries (CAN, AU, PHIL, etc.)
CREATE OR REPLACE TABLE Table_International (
    MEMBER_NAME             VARCHAR(255) NOT NULL,
    MEMBER_ID               VARCHAR(18) NOT NULL,
    ENROLLMENT_DATE         DATE NOT NULL,
    LAST_FLIGHT_DATE        DATE,
    TIER_CODE               CHAR(5),
    AGENT_NAME              VARCHAR(255),
    STATE                   CHAR(5),
    COUNTRY                 CHAR(5),
    POST_CODE               INTEGER,
    DOB                     DATE,
    IS_ACTIVE               CHAR(1),
    LOAD_TIMESTAMP          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_TIMESTAMP       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    PRIMARY KEY (MEMBER_NAME, MEMBER_ID)
) CLUSTER BY (COUNTRY, MEMBER_NAME);

-- Consolidated view
CREATE OR REPLACE VIEW VW_MEMBER_CONSOLIDATED AS
SELECT * FROM Table_India
UNION ALL
SELECT * FROM Table_USA
UNION ALL
SELECT * FROM Table_International;
