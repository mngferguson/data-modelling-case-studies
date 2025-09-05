insert into edges
with deduplicated as (
  select *,
    row_number() over (partition by player_id, game_id) as row_num
  from game_details
)
select
  player_id as subject_id,
  'player'::vertex as subject_type,
  game_id as object_id,
  'game'::vertex as object_type,
  'plays_in'::edge as edge_type,
  json_build_object(
    'start_position', start_position,
    'pts', pts,
    'team_id', team_id,
    'team_abbreviation', team_abbreviation
  ) as properties
from deduplicated
where row_num = 1
