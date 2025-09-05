select
  player_name,
  unnest(seasons)   -- cross join unnest etc.
from players
where current season = 1998
and player_name = 'Scottie Pippen'
