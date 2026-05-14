CREATE OR REPLACE TABLE `higsbx-hartai01sbx.taxi_pipeline.silver_trips`
PARTITION BY DATE(trip_start_timestamp)
AS
SELECT *
FROM `bigquery-public-data.chicago_taxi_trips.taxi_trips`
WHERE
  EXTRACT(YEAR FROM trip_start_timestamp) = 2023
  AND payment_type = 'Credit Card'
  AND trip_miles > 0
  AND trip_seconds > 0
  AND fare > 0
  AND tips >= 0
  AND pickup_community_area IS NOT NULL
  AND company IS NOT NULL;