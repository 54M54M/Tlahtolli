-- ============================================================
--  migración 4.16.0 · marcos, repaso de errores y apoyo en ko-fi (14-dic-2026)
--  correr una vez en neon (editor sql, rama primary, base neondb) ANTES del deploy del back.
--  re-ejecutable. no toca datos. después de ejecutarlo se puede borrar.
-- ============================================================

begin;

-- apoyo en ko-fi (webhook): support = aporte (30 días de energía más rápida, marco corazón para siempre);
-- plus = membresía mensual (energía ilimitada, tomīn diario, marco tonatiuh mientras esté activa)
create table if not exists ta_supporters (
    user_id           integer      not null,
    support_until     timestamptz,                            -- beneficios de support hasta
    plus_until        timestamptz,                            -- beneficios de plus hasta
    first_support_at  timestamptz  not null default now(),    -- desde cuándo apoya (marco corazón)
    updated_at        timestamptz  not null default now(),
    constraint pk_supporters      primary key (user_id),
    constraint fk_supporters_user foreign key (user_id) references ta_users (id) on delete cascade
);

-- avisos de ko-fi tal como llegaron (sin repetir); user_id null = el correo no es de ninguna cuenta (se asigna desde el monitor)
create table if not exists ta_kofi_events (
    message_id   varchar(80)    not null,
    kind         varchar(30)    not null,                     -- Donation · Subscription · Shop Order · Commission
    email        varchar(150),
    from_name    varchar(120),
    tier_name    varchar(80),
    amount       numeric(10,2),
    currency     varchar(10),
    is_sub       boolean        not null default false,
    user_id      integer,
    applied      boolean        not null default false,       -- ya se dieron los beneficios
    received_at  timestamptz    not null default now(),
    constraint pk_kofi_events      primary key (message_id),
    constraint fk_kofi_events_user foreign key (user_id) references ta_users (id) on delete set null
);

-- marcos que se compran en el tianquiz o se ganan en un evento (los de logros y planes se calculan al vuelo)
create table if not exists ta_user_frames (
    user_id      integer      not null,
    frame        varchar(20)  not null,
    acquired_at  timestamptz  not null default now(),
    constraint pk_user_frames      primary key (user_id, frame),
    constraint fk_user_frames_user foreign key (user_id) references ta_users (id) on delete cascade
);

-- palabras que el usuario falla (repaso de errores): se suman al terminar cada lección
create table if not exists ta_word_mistakes (
    user_id      integer       not null,
    language_id  integer       not null,
    word         varchar(500)  not null,
    misses       integer       not null default 0,
    hits         integer       not null default 0,
    last_miss    timestamptz,
    constraint pk_word_mistakes      primary key (user_id, language_id, word),
    constraint fk_word_mistakes_user foreign key (user_id)     references ta_users (id) on delete cascade,
    constraint fk_word_mistakes_lang foreign key (language_id) references ct_languages (id) on delete cascade
);

alter table ta_users add column if not exists frame varchar(20);
create index if not exists idx_kofi_events_user   on ta_kofi_events (user_id);
create index if not exists idx_word_mistakes_rank on ta_word_mistakes (user_id, language_id, last_miss desc);

commit;

-- revisión: deben salir 36 tablas
select count(1) as tablas from information_schema.tables where table_schema = 'public' and table_type = 'BASE TABLE';
