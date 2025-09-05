select player_name,
  (seasons[cardinality(seasons)]::season_stats).pts /
    case when (seasons[1]::season_stats).pts = 0 then 1
    else (seasons[1]::season_stats).pts end
      as ratio_last_to_first
  from players
  where current_season = 2001;
