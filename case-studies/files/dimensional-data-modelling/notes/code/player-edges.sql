with deduplicated as (
  select *, row_number() over (partition by player_id, game_id) as row_num
  from game_details
),
filtered as (
  select * from deduplicated
  where row_num = 1
),
aggregated as (
  select
    fl.player_id,
    fl.player_name,
    fr.player_id,
    fr.player_name,
    case when fl.team_abbreviation = fr.team_abbreviation
      then 'shares_team'::edge
    else 'plays_against'::edge end,
    count(1) as num_games,
    sum(fl.pts) as left_points,
    sum(fr.pts) as right_points
  from filtered fl
    join filtered fr
      on fl.game_id = fr.game_id
      and fl.player_name <> fr.player_name
  where fl.player_id > fr.player_id
  group by
    fl.player_id,
    fl.player_name,
    fr.player_id,
    fr.player_name,
    case when fl.team_abbreviation = fr.team_abbreviation
      then 'shares_team'::edge
    else 'plays_against'::edge end
)
select * from aggregated
