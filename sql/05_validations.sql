-- Data Validation Checks
-- Mandatory field checks, key-column uniqueness, and data quality checks

-- ============================================
-- VALIDATION 1: Mandatory Field Checks (Staging)
-- ============================================
CREATE OR REPLACE VIEW VW_VALIDATION_MANDATORY_FIELDS AS
SELECT
    'STG_MEMBER_PROFILE' AS TABLE_NAME,
    'MEMBER_ID' AS COLUMN_NAME,
    COUNT(*) AS VIOLATION_COUNT,
    'Mandatory field MEMBER_ID is NULL' AS VIOLATION_DESCRIPTION
FROM STG_MEMBER_PROFILE
WHERE MEMBER_ID IS NULL

UNION ALL
SELECT
    'STG_MEMBER_PROFILE',
    'MEMBER_NAME',
    COUNT(*),
    'Mandatory field MEMBER_NAME is NULL'
FROM STG_MEMBER_PROFILE
WHERE MEMBER_NAME IS NULL

UNION ALL
SELECT
    'STG_MEMBER_PROFILE',
    'TIER_CODE',
    COUNT(*),
    'Mandatory field TIER_CODE is NULL'
FROM STG_MEMBER_PROFILE
WHERE TIER_CODE IS NULL

UNION ALL
SELECT
    'STG_MEMBER_PROFILE',
    'ENROLLMENT_DATE',
    COUNT(*),
    'Mandatory field ENROLLMENT_DATE is NULL'
FROM STG_MEMBER_PROFILE
WHERE ENROLLMENT_DATE IS NULL

UNION ALL
SELECT
    'STG_MEMBER_PROFILE',
    'FLIGHT_DATE',
    COUNT(*),
    'Mandatory field FLIGHT_DATE is NULL'
FROM STG_MEMBER_PROFILE
WHERE FLIGHT_DATE IS NULL

UNION ALL
SELECT
    'STG_MEMBER_PROFILE',
    'SOURCE_COUNTRY',
    COUNT(*),
    'Mandatory field SOURCE_COUNTRY is NULL'
FROM STG_MEMBER_PROFILE
WHERE SOURCE_COUNTRY IS NULL;

-- ============================================
-- VALIDATION 2: Key Column Uniqueness
-- ============================================
CREATE OR REPLACE VIEW VW_VALIDATION_KEY_UNIQUENESS AS
SELECT
    'STG_MEMBER_PROFILE' AS TABLE_NAME,
    'MEMBER_ID + SOURCE_COUNTRY' AS COLUMN_NAME,
    COUNT(*) AS VIOLATION_COUNT,
    'Duplicate MEMBER_ID within same SOURCE_COUNTRY' AS VIOLATION_DESCRIPTION
FROM (
    SELECT MEMBER_ID, SOURCE_COUNTRY, COUNT(*) AS cnt
    FROM STG_MEMBER_PROFILE
    WHERE IS_QUARANTINED = FALSE
    GROUP BY MEMBER_ID, SOURCE_COUNTRY
    HAVING COUNT(*) > 1
)

UNION ALL
SELECT
    'STG_REDEMPTION_FLATTENED',
    'REDEMPTION_ID + SOURCE_COUNTRY',
    COUNT(*),
    'Duplicate REDEMPTION_ID within same SOURCE_COUNTRY'
FROM (
    SELECT REDEMPTION_ID, SOURCE_COUNTRY, COUNT(*) AS cnt
    FROM STG_REDEMPTION_FLATTENED
    WHERE IS_QUARANTINED = FALSE
    GROUP BY REDEMPTION_ID, SOURCE_COUNTRY
    HAVING COUNT(*) > 1
);

-- ============================================
-- VALIDATION 3: Data Quality Checks (from sample data)
-- ============================================
CREATE OR REPLACE VIEW VW_VALIDATION_DATA_QUALITY AS
-- Check 3a: Invalid DOB (NULL string, future dates, unreasonable ages)
SELECT
    'STG_MEMBER_PROFILE' AS TABLE_NAME,
    'DATE_OF_BIRTH' AS COLUMN_NAME,
    COUNT(*) AS VIOLATION_COUNT,
    'Invalid DOB: NULL string, future date, or age > 120' AS VIOLATION_DESCRIPTION
FROM STG_MEMBER_PROFILE
WHERE DATE_OF_BIRTH IS NOT NULL
    AND (
        DATE_OF_BIRTH > CURRENT_DATE()
        OR DATEDIFF(year, DATE_OF_BIRTH, CURRENT_DATE()) > 120
        OR DATEDIFF(year, DATE_OF_BIRTH, CURRENT_DATE()) < 0
    )

UNION ALL
-- Check 3b: Invalid Enrollment Date (before DOB, future dates)
SELECT
    'STG_MEMBER_PROFILE',
    'ENROLLMENT_DATE',
    COUNT(*),
    'Invalid Enrollment Date: before DOB or future date'
FROM STG_MEMBER_PROFILE
WHERE ENROLLMENT_DATE IS NOT NULL
    AND (
        ENROLLMENT_DATE > CURRENT_DATE()
        OR (DATE_OF_BIRTH IS NOT NULL AND ENROLLMENT_DATE < DATE_OF_BIRTH)
    )

UNION ALL
-- Check 3c: Invalid Flight Date (before Enrollment, future dates)
SELECT
    'STG_MEMBER_PROFILE',
    'FLIGHT_DATE',
    COUNT(*),
    'Invalid Flight Date: before Enrollment Date or future date'
FROM STG_MEMBER_PROFILE
WHERE FLIGHT_DATE IS NOT NULL
    AND (
        FLIGHT_DATE > CURRENT_DATE()
        OR FLIGHT_DATE < ENROLLMENT_DATE
    )

UNION ALL
-- Check 3d: Invalid Tier Code (not in expected values)
SELECT
    'STG_MEMBER_PROFILE',
    'TIER_CODE',
    COUNT(*),
    'Invalid Tier Code: not in (PLT, GLD, SLV)'
FROM STG_MEMBER_PROFILE
WHERE TIER_CODE NOT IN ('PLT', 'GLD', 'SLV')

UNION ALL
-- Check 3e: Duplicate Member Names within same country (potential data issue)
SELECT
    'STG_MEMBER_PROFILE',
    'MEMBER_NAME',
    COUNT(*),
    'Duplicate Member Name within same country - potential data issue'
FROM STG_MEMBER_PROFILE
WHERE IS_QUARANTINED = FALSE
GROUP BY MEMBER_NAME, SOURCE_COUNTRY
HAVING COUNT(*) > 1

UNION ALL
-- Check 3f: Stale member logic validation
SELECT
    'STG_MEMBER_PROFILE',
    'STALE_MEMBER',
    COUNT(*),
    'Stale member flag inconsistent with DAYS_SINCE_FLIGHT'
FROM STG_MEMBER_PROFILE
WHERE (STALE_MEMBER = TRUE AND DAYS_SINCE_FLIGHT <= 90)
   OR (STALE_MEMBER = FALSE AND DAYS_SINCE_FLIGHT > 90)

UNION ALL
-- Check 3g: Age calculation validation
SELECT
    'STG_MEMBER_PROFILE',
    'AGE',
    COUNT(*),
    'Age calculation inconsistent with DOB'
FROM STG_MEMBER_PROFILE
WHERE DATE_OF_BIRTH IS NOT NULL
    AND AGE IS NOT NULL
    AND AGE != FLOOR(DATEDIFF(day, DATE_OF_BIRTH, CURRENT_DATE()) / 365.25);

-- ============================================
-- VALIDATION 4: Redemption Feed Validations
-- ============================================
CREATE OR REPLACE VIEW VW_VALIDATION_REDEMPTION AS
-- Check 4a: Redemption date before member enrollment
SELECT
    'STG_REDEMPTION_FLATTENED' AS TABLE_NAME,
    'REDEMPTION_DATE' AS COLUMN_NAME,
    COUNT(*) AS VIOLATION_COUNT,
    'Redemption date before member enrollment date' AS VIOLATION_DESCRIPTION
FROM STG_REDEMPTION_FLATTENED r
JOIN VW_MEMBER_CONSOLIDATED m
    ON r.MEMBER_ID = m.MEMBER_ID
    AND r.SOURCE_COUNTRY = m.CURRENT_COUNTRY
WHERE r.REDEMPTION_DATE < m.ENROLLMENT_DATE

UNION ALL
-- Check 4b: Redemption value negative
SELECT
    'STG_REDEMPTION_FLATTENED',
    'REDEMPTION_VALUE',
    COUNT(*),
    'Redemption value is negative'
FROM STG_REDEMPTION_FLATTENED
WHERE REDEMPTION_VALUE < 0

UNION ALL
-- Check 4c: Flight redemption missing flight details
SELECT
    'STG_REDEMPTION_FLATTENED',
    'FLIGHT_DETAILS',
    COUNT(*),
    'Flight redemption missing flight number or airports'
FROM STG_REDEMPTION_FLATTENED
WHERE REDEMPTION_TYPE = 'FLIGHT'
    AND (FLIGHT_NUMBER IS NULL OR ORIGIN_AIRPORT IS NULL OR DESTINATION_AIRPORT IS NULL);

-- ============================================
-- MASTER VALIDATION VIEW (All Checks Combined)
-- ============================================
CREATE OR REPLACE VIEW VW_ALL_VALIDATIONS AS
SELECT * FROM VW_VALIDATION_MANDATORY_FIELDS
UNION ALL
SELECT * FROM VW_VALIDATION_KEY_UNIQUENESS
UNION ALL
SELECT * FROM VW_VALIDATION_DATA_QUALITY
UNION ALL
SELECT * FROM VW_VALIDATION_REDEMPTION;

-- ============================================
-- QUARANTINE PROCEDURE (Run after validations)
-- ============================================
-- Move invalid records to quarantine (MERGE pattern)
-- MERGE INTO STG_MEMBER_PROFILE AS target
-- USING (
--     SELECT MEMBER_KEY, 'Mandatory field MEMBER_ID is NULL' AS reason
--     FROM STG_MEMBER_PROFILE WHERE MEMBER_ID IS NULL
--     UNION ALL
--     SELECT MEMBER_KEY, 'Mandatory field MEMBER_NAME is NULL'
--     FROM STG_MEMBER_PROFILE WHERE MEMBER_NAME IS NULL
--     -- ... other mandatory fields
-- ) AS source
-- ON target.MEMBER_KEY = source.MEMBER_KEY
-- WHEN MATCHED THEN UPDATE SET
--     target.IS_QUARANTINED = TRUE,
--     target.QUARANTINE_REASON = source.reason,
--     target.UPDATED_TIMESTAMP = CURRENT_TIMESTAMP();