create type scd as (
  scoring_class scoring_class,
  is_active boolean,
  start_season INTEGER,
  end_season INTEGER
)

with prev_season_scd as (
  select *
  from players_scd
  where current_season = 2020
  and end_season = 2020
),
    historical_scd as (
      select
        player_name,
        scoring_class,
        is_active,
        start_season,
        end_season
      from players_scd
      where current_season = 2020
      and end_season < 2020
    ),
    this_season_data as (
      select *
      from players
      where current_season = 2021
    ),
    unchanged_records as (
      select
        ts.player_name,
        ts.scoring_class,
        ts.is_active,
        ps.start_season,
        ts.current_season as end_season
      from this_season_data ts
      join prev_season_scd ps
      on ps.player_name = ts.player_name
        where ts.scoring_class = ps.scoring_class
        and ts.is_active = ps.is_active
    ),
    changed_records as (
      select
        ts.player_name,
        unnest(array[
            row(
              ps.scoring_class,
              ps.is_active,
              ps.start_season,
              ps.end_season
            )::scd_type,
            row(
              ts.scoring_class,
              ts.is_active,
              ts.current_season,
              ts.current_season
            )::scd_type
          ]) as records
      from this_season_data ts
      -- Because we're doing a negatory comparison, a left join specifically is necessary.
      left join prev_season_scd ps
      on ps.player_name = ts.player_name
        where ts.scoring_class <> ps.scoring_class
          or ts.is_active <> ps.is_active
    ),
    unnested_changed_records as (
      select
        player_name,
        (records::scd_type).scoring_class,
        (records::scd_type).is_active,
        (records::scd_type).start_season,
        (records::scd_type).end_season
      from changed_records
    ),
    new_records as (
      select
        ts.player_name,
        ts.scoring_class,
        ts.is_active,
        ts.current_season as start_season,
        ts.current_season as end_season
      from this_season_data ts
      left join prev_season_scd ps
      on ts.player_name = ps.player_name
        where ps.player_name is null
    )

select *, 2021 as current_season from (
  select * from historical_scd
  
  union all

  select * from unchanged_records

  union all

  select * from unnested_unchanged_records

  union all

  select * from new_records
)
