CREATE TABLE `higsbx-hartai01sbx.taxi_pipeline.gold_trips`
PARTITION BY DATE(trip_start_timestamp)
CLUSTER BY company
AS

-- Step 1: Add split FIRST
WITH base AS (
  SELECT
    *,
    CASE
      WHEN trip_start_timestamp < '2023-10-01' THEN 'train'
      ELSE 'test'
    END AS split
  FROM `higsbx-hartai01sbx.taxi_pipeline.silver_trips`
),

-- Step 2: Create features
features AS (
  SELECT
    *,
    
    -- Label
    CASE WHEN tips / fare > 0.20 THEN 1 ELSE 0 END AS label_high_tip,

    -- Time features
    EXTRACT(HOUR FROM trip_start_timestamp) AS trip_hour,
    EXTRACT(DAYOFWEEK FROM trip_start_timestamp) AS trip_day,

    -- Additional feature
    fare / trip_miles AS fare_per_mile,

    -- Lag feature
    LAG(tips) OVER (
      PARTITION BY company ORDER BY trip_start_timestamp
    ) AS prev_tip,

    -- Rolling window feature
    AVG(tips) OVER (
      PARTITION BY company
      ORDER BY trip_start_timestamp
      ROWS BETWEEN 10 PRECEDING AND CURRENT ROW
    ) AS rolling_avg_tip,

    -- Categorical encoding
    CASE 
      WHEN payment_type = 'Credit Card' THEN 1
      ELSE 0
    END AS payment_encoded

  FROM base
)

SELECT *
FROM features;