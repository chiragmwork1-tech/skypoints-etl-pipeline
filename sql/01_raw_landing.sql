-- Raw/Landing Table DDL
-- Stores raw data as-is from source files before any transformation
-- Partitioned by source_country for efficient querying

CREATE OR REPLACE TABLE RAW_MEMBER_LANDING (
    -- Source file metadata
    SOURCE_FILE_NAME VARCHAR(255) NOT NULL,
    SOURCE_COUNTRY VARCHAR(3) NOT NULL,  -- AUS, IND, USA
    SOURCE_ROW_NUMBER INTEGER NOT NULL,  -- Original row number in source file
    LOAD_TIMESTAMP TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),

    -- Raw columns from AUS file
    UNIQUE_ID INTEGER,
    MEMBER_NAME VARCHAR(255),
    TIER_TYPE VARCHAR(10),
    DATE_OF_BIRTH VARCHAR(50),  -- Stored as VARCHAR to handle 'NULL' strings and mixed formats
    DATE_OF_ENROLLMENT VARCHAR(50),  -- Stored as VARCHAR to handle invalid dates like '2021-13-13'
    DATE_OF_FLIGHT VARCHAR(50),

    -- Raw columns from IND file
    ID INTEGER,
    NAME VARCHAR(255),
    DOB VARCHAR(50),
    TIER_CODE VARCHAR(10),
    ENROLLMENT_DATE VARCHAR(50),
    INDIVIDUAL_OR_CORPORATE VARCHAR(1),
    FLIGHT_DATE VARCHAR(50),

    -- Raw columns from USA file
    USA_ID INTEGER,
    USA_NAME VARCHAR(255),
    USA_TIER_CODE VARCHAR(10),
    USA_ENROLLMENT_DATE VARCHAR(50),  -- Stored as VARCHAR to handle MMDDYYYY format
    USA_FLIGHT_DATE VARCHAR(50)       -- Stored as VARCHAR to handle MMDDYYYY format
)
DATA_RETENTION_TIME_IN_DAYS = 1;

-- Snowflake uses clustering keys instead of secondary indexes
ALTER TABLE RAW_MEMBER_LANDING CLUSTER BY (SOURCE_COUNTRY, SOURCE_FILE_NAME);