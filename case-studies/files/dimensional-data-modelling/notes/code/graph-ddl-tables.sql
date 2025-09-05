create type vertex as enum('player', 'team', 'game');

create table vertices (
  identifier TEXT,
  type vertex,
  properties JSON,
  PRIMARY KEY (identifier, type)
);

create type edge as
  enum ('plays_against',
        'shares_team',
        'plays_in',
        'plays_on'
    );

create table edges (
  subject_id TEXT,
  subject_type vertex,
  object_id TEXT,
  object_type vertex,
  edge_type edge_type,
  properties JSON,
  PRIMARY KEY (subject_id,
              subject_type,
              object_id,
              object_type,
              edge_type)
)
