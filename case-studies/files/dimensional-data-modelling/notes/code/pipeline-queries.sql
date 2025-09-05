WITH last_season AS (
  SELECT *
  FROM players
  WHERE current_season = 1997
), this_season AS (
  SELECT * FROM player_seasons
  WHERE season = 1998
)

INSERT INTO players
SELECT
  COALESCE(ps.player_name, ts.player_name) as player_name,
  COALESCE(ps.height, ts.height) as height,
  COALESCE(ps.college, ts.college) as college,
  COALESCE(ps.country, ts.country) as country,
  COALESCE(ps.draft_year, ts.draft_year) as draft_year,
  COALESCE(ps.draft_round, ts.draft_round) as draft_round,
  COALESCE(ps.draft_number, ts.draft_number) as draft_number,
  COALESCE(
    ps.seasons,
    ARRAY[]::season_stats[]
  ) || CASE WHEN ts.season IS NOT NULL THEN
    ARRAY[ROW(
      ts.season,
      ts.pts,
      ts.ast,
      ts.reb,
      ts.weight)::season_stats]
  ELSE ARRAY[]::season_stats[] END AS seasons,
  CASE
  WHEN ts.season IS NOT NULL THEN
    (CASE WHEN ts.pts > 20 THEN 'star'
      WHEN ts.pts > 15 THEN 'good'
      WHEN ts.pts > 10 THEN 'average'
      ELSE 'bad' END)::scoring_class
    END AS scoring class,
  ts.season IS NOT NULL AS is_active,
  1998 AS current_season
FROM prev_season ps
FULL OUTER JOIN this_season ts
ON ps.player_name = ts.player_name
