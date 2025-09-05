CREATE TYPE scd AS (
  scoring_class scoring_class,
  is_active BOOLEAN,
  start_season INTEGER,
  end_season INTEGER
)

WITH prev_season_scd AS (
  SELECT *
  FROM players_scd
  WHERE current_season = 2020
  AND end_season = 2020
),
    historical_scd AS (
      SELECT
        player_name,
        scoring_class,
        is_active,
        start_season,
        end_season
      FROM players_scd
      WHERE current_season = 2020
      AND end_season < 2020
    ),
    this_season_data AS (
      SELECT *
      FROM players
      WHERE current_season = 2021
    ),
    unchanged_records AS (
      SELECT
        ts.player_name,
        ts.scoring_class,
        ts.is_active,
        ps.start_season,
        ts.current_season AS end_season
      FROM this_season_data ts
      JOIN prev_season_scd ps
      on ps.player_name = ts.player_name
        WHERE ts.scoring_class = ps.scoring_class
        AND ts.is_active = ps.is_active
    ),
    changed_records AS (
      SELECT
        ts.player_name,
        UNNEST(ARRAY[
            ROW(
              ps.scoring_class,
              ps.is_active,
              ps.start_season,
              ps.end_season
            )::scd_type,
            ROW(
              ts.scoring_class,
              ts.is_active,
              ts.current_season,
              ts.current_season
            )::scd_type
          ]) AS records
      FROM this_season_data ts
      -- Because we're doing a negatory comparison, a left join specifically is necessary.
      LEFT JOIN prev_season_scd ps
      ON ps.player_name = ts.player_name
        WHERE ts.scoring_class <> ps.scoring_class
          OR ts.is_active <> ps.is_active
    ),
    unnested_changed_records AS (
      SELECT
        player_name,
        (records::scd_type).scoring_class,
        (records::scd_type).is_active,
        (records::scd_type).start_season,
        (records::scd_type).end_season
      FROM changed_records
    ),
    new_records AS (
      SELECT
        ts.player_name,
        ts.scoring_class,
        ts.is_active,
        ts.current_season AS start_season,
        ts.current_season AS end_season
      FROM this_season_data ts
      LEFT JOIN prev_season_scd ps
      ON ts.player_name = ps.player_name
        WHERE ps.player_name IS NULL
    )

SELECT *, 2021 AS current_season FROM (
  SELECT * FROM historical_scd
  
  UNION ALL

  SELECT * FROM unchanged_records

  UNION ALL

  SELECT * FROM unnested_unchanged_records

  UNION ALL

  SELECT * FROM new_records
)
