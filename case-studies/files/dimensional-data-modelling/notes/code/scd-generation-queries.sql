WITH start_streak AS (
  SELECT
    player_name,
    current_season,
    scoring_class,
    LAG(scoring_class, 1) OVER (PARTITION BY player_name ORDER BY current_season) <> scoring_class
    OR LAG(scoring_class, 1) OVER (PARTITION BY player_name ORDER BY current_season) IS NULL AS mark_change
  FROM players
),
streak_found AS (
  SELECT
    player_name,
    scoring_class,
    current_season,
    SUM(CASE WHEN mark_change THEN 1 ELSE 0 END)
      OVER (PARTITION BY player_name ORDER BY current_season) AS streak_marker
  FROM start_streak
),
aggregated AS (
  SELECT
    player_name,
    scoring_class,
    streak_marker,
    MIN(current_season) AS start_date,
    MAX(current_season) AS end_date
  FROM streak_found
  GROUP BY player_name, scoring_class, streak_marker
)

SELECT
  player_name,
  scoring_class,
  start_date,
  end_date
FROM aggregated
