-- tabla de la semana (4.21.0): correr en local, dev-tlahtolcalli, tlahtolcalli y backup-prod antes de desplegar el back.
-- se puede correr más de una vez. después de correrlo en todas, borrar este archivo.

-- una fila por semana: cuándo se armaron los grupos, cuándo se cerró (lugares finales) y cuándo salieron los avisos
create table if not exists ta_league_weeks (
    week_start   date         not null,                     -- lunes de la semana
    formed_at    timestamptz  not null default now(),
    closed_at    timestamptz,
    notified_at  timestamptz,
    constraint pk_league_weeks primary key (week_start)
);

-- quién está en qué grupo cada semana; al cerrar la semana se guardan la exp y el lugar finales
create table if not exists ta_league_members (
    week_start   date         not null,
    user_id      integer      not null,
    group_no     integer      not null,                     -- número de grupo dentro de la semana
    joined_at    timestamptz  not null default now(),
    final_xp     integer,
    final_rank   smallint,
    group_size   smallint,
    result_seen  boolean      not null default false,       -- ya vio el «¡Quedaste en 2.º lugar!»
    constraint pk_league_members      primary key (week_start, user_id),
    constraint fk_league_members_week foreign key (week_start) references ta_league_weeks (week_start) on delete cascade,
    constraint fk_league_members_user foreign key (user_id) references ta_users (id) on delete cascade
);

create index if not exists idx_league_members_group on ta_league_members (week_start, group_no);

-- novedades nuevas de los amigos: podio de la tabla, primera lección de un idioma y perfecto
alter table ta_friend_events drop constraint if exists chk_friend_events_kind;
alter table ta_friend_events add constraint chk_friend_events_kind
    check (kind in ('level', 'streak', 'achievement', 'podium', 'first_lesson', 'perfect'));

-- verificación: deben salir 2 tablas y la restricción con los 6 tipos
select table_name from information_schema.tables
 where table_schema = 'public' and table_name in ('ta_league_weeks', 'ta_league_members')
 order by table_name;

select pg_get_constraintdef(oid) as tipos
  from pg_constraint
 where conname = 'chk_friend_events_kind';
