with last_season as (
  select *
  from players
  where current_season = 1997
), this season as (
  select * from player_seasons
  where season = 1998
)

insert into players
select
  coalesce(ps.player_name, ts.player_name) as player_name,
  coalesce(ps.height, ts.height) as height,
  coalesce(ps.college, ts.college) as college,
  coalesce(ps.country, ts.country) as country,
  coalesce(ps.draft_year, ts.draft_year) as draft_year,
  coalesce(ps.draft_round, ts.draft_round) as draft_round,
  coalesce(ps.draft_number, ts.draft_number) as draft_number,
  coalesce(
    ps.seasons,
    array[]::season_stats[]
  ) || case when ts.season is not null then
    array[row(
      ts.season,
      ts.pts,
      ts.ast,
      ts.reb,
      ts.weight)::season_stats]
  else array[]::season_stats[] end as seasons,
  case
    when ts.season is not null then
      (case when ts.pts > 20 then 'star'
        when ts.pts > 15 then 'good'
        when ts.pts > 10 then 'average'
        else 'bad' end)::scoring_class
  end as scoring class,
  ts.season is not null as is_active,
  1998 as current_season
from prev_season ps
full outer join this_season ts
on ps.player_name = ts.player_name
