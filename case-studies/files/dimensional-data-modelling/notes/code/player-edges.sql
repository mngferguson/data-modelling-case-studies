WITH deduplicated AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY player_id, game_id) AS row_num
  FROM game_details
),
filtered AS (
  SELECT * FROM deduplicated
  WHERE row_num = 1
),
aggregated AS (
  SELECT
    fl.player_id,
    fl.player_name,
    fr.player_id,
    fr.player_name,
    CASE WHEN fl.team_abbreviation = fr.team_abbreviation
      THEN 'shares_team'::edge
    ELSE 'plays_against'::edge END,
    count(1) AS num_games,
    sum(fl.pts) AS left_points,
    sum(fr.pts) AS right_points
  FROM filtered fl
    JOIN filtered fr
      ON fl.game_id = fr.game_id
      AND fl.player_name <> fr.player_name
  WHERE fl.player_id > fr.player_id
  GROUP by
    fl.player_id,
    fl.player_name,
    fr.player_id,
    fr.player_name,
    CASE WHEN fl.team_abbreviation = fr.team_abbreviation
      THEN 'shares_team'::edge
    ELSE 'plays_against'::edge END
)
SELECT * FROM aggregated
