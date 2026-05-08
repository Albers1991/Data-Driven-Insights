CREATE OR REPLACE VIEW MARKAAZ_INGESTION.POWERBI.VW_NEXT_EXPECTED_FILE_DATES AS

WITH date_range AS (
    SELECT
        DATEADD(day, seq4(), CURRENT_DATE) AS target_date
    FROM TABLE(GENERATOR(ROWCOUNT => 31))  -- generates 31 rows: 0 to 30
)

, expected_deliveries AS (
    SELECT 
        fs.supplier_id,
        fs.file_id,
        fs.file_name,
        fs.source,
        fs.frequency,
        dr.target_date AS expected_date
    FROM date_range dr
    JOIN MARKAAZ_INGESTION.MICHAEL_SMITH.file_schedule fs
      ON dr.target_date BETWEEN fs.start_date AND COALESCE(fs.end_date, '2099-12-31')
    WHERE (
        (fs.frequency = 'WEEKLY' AND fs.day_of_week = EXTRACT(DOW FROM dr.target_date))
        OR (fs.frequency = 'MONTHLY' AND fs.day_of_month = EXTRACT(DAY FROM dr.target_date))
        OR (fs.frequency = 'QUARTERLY' 
            AND fs.day_of_month = EXTRACT(DAY FROM dr.target_date)
            AND MOD(EXTRACT(MONTH FROM dr.target_date) - EXTRACT(MONTH FROM fs.start_date), 3) = 0)
    )
)

SELECT * FROM expected_deliveries;
