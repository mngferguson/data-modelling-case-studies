SELECT
  player_name,
  UNNEST(seasons)   -- cross join unnest etc.
FROM players
WHERE current season = 1998
AND player_name = 'Scottie Pippen'
