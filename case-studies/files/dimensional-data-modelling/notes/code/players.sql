create type season_stats as (
  season INTEGER,
  pts REAL,
  ast REAL,
  reb REAL,
  weight INTEGER,
);

create type scoring_class as ENUM ('bad', 'average', 'good', 'star');

create table players (
  player_name TEXT,
  height TEXT,
  college TEXT,
  country TEXT,
  draft_year TEXT,
  draft_round TEXT,
  draft_number TEXT,
  seasons season_stats[],
  scoring_class scoring_class,
  years_since_last_active INTEGER,
  is_active BOOLEAN,
  current_season INTEGER,
  PRIMARY KEY (player_name, current_season)
);
