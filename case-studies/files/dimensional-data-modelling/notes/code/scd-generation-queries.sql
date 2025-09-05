with start_streak as (
  select
    player_name,
    current_season,
    scoring_class,
    lag(scoring_class, 1) over (partition by player_name order by current_season) <> scoring_class
    or lag(scoring_class, 1) over (partition by player_name order by current_season) is null as mark_change
  from players
),
streak_found as (
  select
    player_name,
    scoring_class,
    current_season,
    sum(case when mark_change then 1 else 0 end)
      over (partition by player_name order by current_season) as streak_marker
  from start_streak
),
aggregated as (
  select
    player_name,
    scoring_class,
    streak_marker,
    min(current_season) as start_date,
    max(current_season) as end_date
  from streak_found
  group by player_name, scoring_class, streak_marker
)

select
  player_name,
  scoring_class,
  start_date,
  end_date
from aggregated
