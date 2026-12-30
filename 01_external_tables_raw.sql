-- ==============
-- MOVIES
-- ==============
CREATE OR REPLACE EXTERNAL TABLE `netflix-pipeline-vander.netflix_raw.raw_movies`
(
  movieID string,
  title string,
  genres string
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://vander-netflix-data-video/bronze/movies.csv'],
  skip_leading_rows = 1,
  allow_quoted_newlines = TRUE,
  allow_jagged_rows = TRUE
);

-- ==============
-- USER RATING HISTORY
-- ==============
CREATE OR REPLACE EXTERNAL TABLE `netflix-pipeline-vander.netflix_raw.raw_user_rating_history`
(
  userID string,
  movieID string,
  rating string,
  tstamp string
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://vander-netflix-data-video/bronze/user_rating_history.csv'],
  skip_leading_rows = 1,
  allow_quoted_newlines = TRUE,
  allow_jagged_rows = TRUE
);

-- ==============
-- MOVIE ELICITATION
-- ==============
CREATE OR REPLACE EXTERNAL TABLE `netflix-pipeline-vander.netflix_raw.raw_movie_elicitation_set`
(
  movieID string,
  month_idx string,
  source string,
  tstamp string
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://vander-netflix-data-video/bronze/movie_elicitation_set.csv'],
  skip_leading_rows = 1,
  allow_quoted_newlines = TRUE,
  allow_jagged_rows = TRUE
);

-- ==============
-- BELIEF DATA
-- ==============
CREATE OR REPLACE EXTERNAL TABLE `netflix-pipeline-vander.netflix_raw.raw_belief_data`
(
  userID string,
  movieID string,
  isSeen string,
  watchDate string,
  userElicitRating string,
  userPredictRating string,
  userCertainty string,
  tstamp string,
  movie_idx string,
  source string,
  systemPredictRating string
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://vander-netflix-data-video/bronze/belief_data.csv'],
  skip_leading_rows = 1,
  allow_quoted_newlines = TRUE,
  allow_jagged_rows = TRUE
);

-- ==============
-- RATINGS FOR ADDITIONAL USERS
-- ==============
CREATE OR REPLACE EXTERNAL TABLE `netflix-pipeline-vander.netflix_raw.raw_ratings_for_additional_users`
(
  userID string,
  movieID string,
  rating string,
  tstamp string
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://vander-netflix-data-video/bronze/ratings_for_additional_users.csv'],
  skip_leading_rows = 1,
  allow_quoted_newlines = TRUE,
  allow_jagged_rows = TRUE
);

-- ==============
-- USER RECOMMENDATION HISTORY
-- ==============
CREATE OR REPLACE EXTERNAL TABLE `netflix-pipeline-vander.netflix_raw.raw_user_recommendation_history`
(
  userID string,
  tstamp string,
  movieID string,
  predictedRating string
  
)
OPTIONS (
  format = 'CSV',
  uris = ['gs://vander-netflix-data-video/bronze/user_recommendation_history.csv'],
  skip_leading_rows = 1,
  allow_quoted_newlines = TRUE,
  allow_jagged_rows = TRUE
);