INSERT INTO edges
WITH deduplicated AS (
  SELECT *,
    row_number() OVER (PARTITION BY player_id, game_id) AS row_num
  FROM game_details
)
SELECT
  player_id AS subject_id,
  'player'::vertex AS subject_type,
  game_id AS object_id,
  'game'::vertex AS object_type,
  'plays_in'::edge AS edge_type,
  json_build_object(
    'start_position', start_position,
    'pts', pts,
    'team_id', team_id,
    'team_abbreviation', team_abbreviation
  ) AS properties
FROM deduplicated
WHERE row_num = 1
