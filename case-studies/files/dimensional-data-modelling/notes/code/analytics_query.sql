SELECT player_name,
  (seasons[cardinality(seasons)]::season_stats).pts /
    CASE WHEN (seasons[1]::season_stats).pts = 0 THEN 1
    ELSE (seasons[1]::season_stats).pts END
      AS ratio_last_to_first
  FROM players
  WHERE current_season = 2001;
