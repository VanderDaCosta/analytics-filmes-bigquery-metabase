-- ==============
-- 1) DIM TABLE: dim_movies
-- ==============
CREATE OR REPLACE TABLE `netflix-pipeline-vander.netflix_analytical.dim_movies` AS 
SELECT
  SAFE_CAST (movieID AS INT64) AS movie_id,
  CAST (title AS STRING) AS title,
  CAST (genres AS STRING) AS genres,
  SAFE_CAST (REGEXP_EXTRACT(CAST(title AS STRING), r'\((\d{4})\)\s*$') AS INT64) AS release_year
FROM `netflix-pipeline-vander.netflix_raw.raw_movies`;


-- ==============
-- 2) FACT TABLE: fact_ratings
-- ==============
CREATE OR REPLACE TABLE `netflix-pipeline-vander.netflix_analytical.fact_ratings` AS 
WITH all_ratings AS (

  SELECT
  SAFE_CAST (NULLIF(userID, '') AS INT64) AS user_id,
  SAFE_CAST (NULLIF(movieID, '') AS INT64) AS movie_id,

  --removendo NA ou null
  SAFE_CAST(NULLIF(NULLIF(rating, 'NA'),'') AS FLOAT64) AS rating,

  --aceita timestamp com ou sem timezone
  COALESCE(
    SAFE.PARSE_TIMESTAMP('%Y-%m-%d %H:%M:%S%Ez', tstamp),
    SAFE.PARSE_TIMESTAMP('%Y-%m-%d %H:%M:%S', tstamp)
  ) AS rating_ts,

  'user_rating_history'AS src

  FROM `netflix-pipeline-vander.netflix_raw.raw_user_rating_history`

  UNION ALL

  SELECT
    SAFE_CAST (NULLIF(userID, '') AS INT64) AS user_id,
    SAFE_CAST (NULLIF(movieID, '') AS INT64) AS movie_id,

    SAFE_CAST(NULLIF(NULLIF(rating, 'NA'),'') AS FLOAT64) AS rating,
    
    COALESCE(
    SAFE.PARSE_TIMESTAMP('%Y-%m-%d %H:%M:%S%Ez', tstamp),
    SAFE.PARSE_TIMESTAMP('%Y-%m-%d %H:%M:%S', tstamp)
  ) AS rating_ts,

  'rating_for_additional_users'AS src

  FROM `netflix-pipeline-vander.netflix_raw.raw_ratings_for_additional_users`
)

SELECT
  user_id,
  movie_id,
  rating,
  rating_ts,
  src

FROM all_ratings
WHERE user_id IS NOT NULL
  AND movie_id IS NOT NULL
  AND rating BETWEEN 0.5 AND 5 -- descarta -1 (sem nota, alteração minha)
  AND rating_ts IS NOT NULL;
