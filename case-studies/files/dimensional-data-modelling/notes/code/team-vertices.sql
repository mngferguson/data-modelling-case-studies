with teams_deduped as(
  select
    *,
    row_number() over(partition by team_id) as row_num
  from teams
)

select
  team_id as id,
  'team'::vertex as type,
  json_build_object(
    'abbreviation', abbreviation,
    'nickname', nickname,
    'city', city,
    'arena', arena,
    'year_founded', yearfounded
  )
from teams_deduped
where row_num = 1
