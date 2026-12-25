-- ============================================================
--  1. esquema — tlahtolcalli  [postgresql]
--
--  estructura completa de la base (tablas, llaves, índices), tal como está hoy en neon.
--  reemplaza a los scripts de migración 1, 3, 8, 11, 12, 13, 14 y 16 (todos ya están aquí).
--
--  orden para una base nueva:
--    1.-esquema.sql            ← este archivo
--    2.-datos_generales.sql    usuario demo, energía, logros
--    3.-curso_nhn.sql          náhuatl central
--    4.-curso_hus.sql          tének
--    (opcional) pruebas/*.sql  cursos en pruebas (status = 'draft')
--
--  re-ejecutable: solo crea lo que no existe; no borra ni cambia datos.
-- ============================================================

-- ─────────────────────────────────────────────
--  catálogo (ct_*) y relaciones (rl_*)
-- ─────────────────────────────────────────────

-- familias lingüísticas de méxico (inali, 11). code es la clave que usa ct_languages.family;
-- las 11 filas se cargan en 2.-datos_generales.sql
create table if not exists ct_families (
    code     varchar(40)   not null,
    name_es  varchar(100)  not null,
    name_en  varchar(100)  not null,
    name_pt  varchar(100),
    constraint pk_families primary key (code)
);

create table if not exists ct_languages (
    id              serial,
    code            varchar(10)   not null,
    lang_name       varchar(100)  not null,
    native_name     varchar(100),
    color           varchar(20),
    flag            varchar(10),
    family          varchar(100),
    writing_system  varchar(20),
    status          varchar(20)   not null default 'published',   -- draft: solo front de desarrollo (tester/admin)
    constraint pk_languages        primary key (id),
    constraint uq_languages_code   unique (code),
    constraint chk_languages_ws    check (writing_system in ('syllabary', 'alphabet', 'logogram', 'abugida')),
    constraint chk_languages_status check (status in ('draft', 'published')),
    constraint fk_languages_family  foreign key (family) references ct_families (code)
);

-- texto de cada curso en la landing, por idioma de la app (es | en | pt): nombre, descripción y variante (pueblo o región).
-- sin fila para un idioma de la app se usa la de 'es'; sin nombre, ct_languages.lang_name
create table if not exists ct_language_desc (
    id           serial,
    language_id  integer       not null,
    locale       varchar(2)    not null,
    name         varchar(100),
    description  varchar(500)  not null,
    variant      varchar(120),
    constraint pk_language_desc         primary key (id),
    constraint uq_language_desc         unique (language_id, locale),
    constraint chk_language_desc_locale check (locale in ('es', 'en', 'pt')),
    constraint fk_language_desc_lang    foreign key (language_id) references ct_languages (id) on delete cascade
);

create table if not exists ct_levels (
    id            serial,
    language_id   integer       not null,
    level_num     smallint      not null,
    title         varchar(200)  not null,
    title_native  varchar(200),
    color         varchar(20),
    total_units   smallint      default 0,
    unlock_req    varchar(500),
    is_free       smallint      default 0,
    constraint pk_levels          primary key (id),
    constraint uq_levels_num      unique (language_id, level_num),
    constraint chk_levels_is_free check (is_free in (0, 1)),
    constraint fk_levels_lang     foreign key (language_id) references ct_languages (id) on delete cascade
);

create table if not exists ct_units (
    id          serial,
    level_id    integer       not null,
    unit_num    smallint      not null,
    title       varchar(200)  not null,
    color       varchar(20),
    objective   varchar(500),
    grammar     varchar(500),
    is_free     smallint      default 0,
    unlock_req  varchar(500),
    constraint pk_units          primary key (id),
    constraint uq_units_num      unique (level_id, unit_num),
    constraint chk_units_is_free check (is_free in (0, 1)),
    constraint fk_units_level    foreign key (level_id) references ct_levels (id) on delete cascade
);

create table if not exists ct_lessons (
    id          serial,
    unit_id     integer       not null,
    lesson_num  smallint      not null,
    title       varchar(200)  not null,
    description varchar(1000),
    is_free     smallint      default 0,
    xp_reward   integer       default 10,
    constraint pk_lessons          primary key (id),
    constraint uq_lessons_num      unique (unit_id, lesson_num),
    constraint chk_lessons_is_free check (is_free in (0, 1)),
    constraint fk_lessons_unit     foreign key (unit_id) references ct_units (id) on delete cascade
);

create table if not exists ct_vocabulary (
    id             serial,
    language_id    integer       not null,
    word           varchar(500)  not null,
    translation    varchar(500),
    pronunciation  varchar(500),
    example        varchar(1000),
    breakdown      varchar(1000),   -- desglose para la pista: 'no- = mi; tōka = nombre'
    constraint pk_vocabulary      primary key (id),
    constraint fk_vocabulary_lang foreign key (language_id) references ct_languages (id) on delete cascade
);

create table if not exists rl_unit_vocab (
    id        serial,
    unit_id   integer  not null,
    vocab_id  integer  not null,
    constraint pk_unit_vocab        primary key (id),
    constraint uq_unit_vocab        unique (unit_id, vocab_id),
    constraint fk_unit_vocab_unit   foreign key (unit_id)  references ct_units (id)      on delete cascade,
    constraint fk_unit_vocab_vocab  foreign key (vocab_id) references ct_vocabulary (id) on delete cascade
);

create table if not exists ct_exercises (
    id             serial,
    unit_id        integer,
    lesson_id      integer,
    exercise_type  varchar(50)   not null,
    question       varchar(2000),
    answer         varchar(2000),
    correct_ans    text,
    options        text,
    character_ref  varchar(100),
    explanation    varchar(2000),
    points         smallint      default 10,
    difficulty     varchar(20),
    placeholder    varchar(255),
    constraint pk_exercises        primary key (id),
    constraint fk_exercises_unit   foreign key (unit_id)   references ct_units (id)   on delete cascade,
    constraint fk_exercises_lesson foreign key (lesson_id) references ct_lessons (id) on delete cascade
);

create table if not exists ct_writing_systems (
    id           serial,
    language_id  integer       not null,
    system_type  varchar(30)   not null,
    system_name  varchar(200),
    description  varchar(1000),
    characters   text,          -- json: type, letter, pronunciation, syllables, example
    rules        text,
    notes        text,
    constraint pk_writing_systems   primary key (id),
    constraint chk_writing_sys_type check (system_type in ('syllabary', 'alphabet', 'logogram', 'abugida')),
    constraint fk_writing_sys_lang  foreign key (language_id) references ct_languages (id) on delete cascade
);

-- texto del glosario en otros idiomas de la app (en | pt): nombre, descripción, notas (json) y explicación de cada letra
-- (hints: json {letra: texto}). sin fila para un idioma se usa el texto de ct_writing_systems (español)
create table if not exists ct_writing_system_desc (
    id                 serial,
    writing_system_id  integer       not null,
    locale             varchar(2)    not null,
    system_name        varchar(200),
    description        varchar(1000),
    notes              text,
    hints              text,
    constraint pk_writing_sys_desc        primary key (id),
    constraint uq_writing_sys_desc        unique (writing_system_id, locale),
    constraint chk_writing_sys_desc_locale check (locale in ('es', 'en', 'pt')),
    constraint fk_writing_sys_desc_ws     foreign key (writing_system_id) references ct_writing_systems (id) on delete cascade
);

create table if not exists ct_achievements (
    id            serial,
    title         varchar(200)  not null,
    description   varchar(1000),
    icon          varchar(200),
    xp_reward     integer       default 0,
    requirement   varchar(500),
    category      varchar(100),
    rarity        varchar(50),
    language_tag  text,          -- null = global; '["nhn","hus"]' = solo esos idiomas
    constraint pk_achievements primary key (id)
);

-- título, descripción y requisito de cada logro en otros idiomas de la app (en | pt); sin fila se usa el español
create table if not exists ct_achievement_desc (
    id              serial,
    achievement_id  integer       not null,
    locale          varchar(2)    not null,
    title           varchar(200)  not null,
    description     varchar(1000),
    requirement     varchar(500),
    constraint pk_achievement_desc        primary key (id),
    constraint uq_achievement_desc        unique (achievement_id, locale),
    constraint chk_achievement_desc_locale check (locale in ('es', 'en', 'pt')),
    constraint fk_achievement_desc_ach    foreign key (achievement_id) references ct_achievements (id) on delete cascade
);

-- ─────────────────────────────────────────────
--  usuarios y su actividad (ta_*)
-- ─────────────────────────────────────────────

create table if not exists ta_users (
    id                   serial,
    username             varchar(50)   not null,
    full_name            varchar(100)  not null,
    email                varchar(150)  not null,
    user_level           smallint      default 1,
    xp                   integer       default 0,
    total_xp             integer       default 0,
    streak               smallint      default 0,            -- racha actual (días seguidos, cualquier idioma)
    join_date            date          default current_date,
    current_lang         integer,
    password_hash        varchar(255),                       -- null en cuentas solo con google
    role                 varchar(20)   not null default 'user',
    email_verified       boolean       not null default false,
    email_verified_at    timestamp,
    pending_email        varchar(150),
    username_changed_at  timestamp,
    google_sub           varchar(255),
    must_pick_username   boolean       not null default false,
    last_study_date      date,
    token_version        integer       not null default 0,   -- sube al restablecer contraseña: cierra sesiones
    profile_public       boolean       not null default true, -- perfil público: cualquiera con sesión lo ve y lo sigue sin pedir permiso
    social_seen_at       timestamptz,                         -- última vez que vio sus seguidores y solicitudes (puntito rojo)
    suspended_at         timestamptz,                         -- cuenta suspendida desde el monitor: no inicia sesión ni aparece
    notify_reminder      boolean       not null default true, -- avisos: recordatorio diario
    notify_follows       boolean       not null default true, -- avisos: alguien te sigue o te pide seguirte
    remind_hour          smallint,                            -- hora del recordatorio (7 a 21); null = automático (9, 15 y 20 h)
    ui_lang              varchar(2)    not null default 'es', -- idioma de la app: es | en | pt (correos y avisos)
    frame                varchar(20),                         -- marco del perfil elegido (FrameService); null = sin marco
    constraint pk_users             primary key (id),
    constraint uq_users_username    unique (username),
    constraint uq_users_email       unique (email),
    constraint uq_users_google_sub  unique (google_sub),
    constraint chk_users_role       check (role in ('user', 'tester', 'admin')),
    constraint chk_users_remind     check (remind_hour between 7 and 21),
    constraint chk_users_ui_lang    check (ui_lang in ('es', 'en', 'pt')),
    constraint fk_users_lang        foreign key (current_lang) references ct_languages (id)
);

create table if not exists ta_user_stats (
    id             serial,
    user_id        integer   not null,
    language_id    integer   not null,
    words_learned  integer   default 0,
    lessons_done   integer   default 0,   -- unidades distintas terminadas
    perfect_less   integer   default 0,   -- terminadas la primera vez con 90 % o más
    days_studied   integer   default 0,   -- días distintos (ta_study_days)
    best_streak    smallint  default 0,
    total_mins     integer   default 0,
    constraint pk_user_stats      primary key (id),
    constraint uq_user_stats      unique (user_id, language_id),
    constraint fk_user_stats_user foreign key (user_id)     references ta_users (id) on delete cascade,
    constraint fk_user_stats_lang foreign key (language_id) references ct_languages (id)
);

create table if not exists ta_user_energy (
    id            serial,
    user_id       integer      not null,
    max_energy    smallint     default 15,
    current_enrg  smallint     default 15,
    streak_count  smallint     default 0,
    last_update   timestamptz  default now(),
    daily_usage   smallint     default 0,
    constraint pk_user_energy        primary key (id),
    constraint uq_user_energy_user   unique (user_id),
    constraint chk_user_energy_range check (current_enrg >= 0 and current_enrg <= max_energy),
    constraint fk_user_energy_user   foreign key (user_id) references ta_users (id) on delete cascade
);

create table if not exists ta_user_progress (
    id            serial,
    user_id       integer   not null,
    unit_id       integer   not null,
    completed     smallint  default 0,
    is_current    smallint  default 0,
    is_locked     smallint  default 1,
    completed_at  date,
    constraint pk_user_progress      primary key (id),
    constraint uq_user_progress      unique (user_id, unit_id),
    constraint chk_up_completed      check (completed in (0, 1)),
    constraint chk_up_is_current     check (is_current in (0, 1)),
    constraint chk_up_is_locked      check (is_locked in (0, 1)),
    constraint fk_user_progress_user foreign key (user_id) references ta_users (id) on delete cascade,
    constraint fk_user_progress_unit foreign key (unit_id) references ct_units (id) on delete cascade
);

create table if not exists ta_lesson_history (
    id            serial,
    user_id       integer       not null,
    unit_id       integer       not null,
    lesson_id     integer,
    completed_at  date          default current_date,
    performance   numeric(4,2),
    time_seconds  integer,
    earned_exp    integer       default 0,
    correct_ans   smallint      default 0,
    total_exerc   smallint      default 0,
    was_perfect   smallint      default 0,
    constraint pk_lesson_history      primary key (id),
    constraint chk_lh_performance     check (performance >= 0 and performance <= 1),
    constraint chk_lh_was_perfect     check (was_perfect in (0, 1)),
    constraint fk_lesson_hist_user    foreign key (user_id)   references ta_users (id)   on delete cascade,
    constraint fk_lesson_hist_unit    foreign key (unit_id)   references ct_units (id)   on delete cascade,
    constraint fk_lesson_hist_lesson  foreign key (lesson_id) references ct_lessons (id) on delete cascade
);

create table if not exists ta_user_achievements (
    id            serial,
    user_id       integer      not null,
    achieve_id    integer      not null,
    earned_at     date         default current_date,
    progress      text,
    language_tag  varchar(10),
    constraint pk_user_achievements    primary key (id),
    constraint uq_user_achievements    unique (user_id, achieve_id, language_tag),
    constraint fk_user_achiev_user     foreign key (user_id)    references ta_users (id)        on delete cascade,
    constraint fk_user_achiev_achieve  foreign key (achieve_id) references ct_achievements (id) on delete cascade
);

-- enlaces por correo: verificar, cambiar correo, restablecer contraseña (se guarda el hash, no el token)
create table if not exists ta_email_tokens (
    id          integer       generated always as identity,
    user_id     integer       not null,
    email       varchar(150)  not null,
    token_hash  char(64)      not null,
    purpose     varchar(20)   not null,
    expires_at  timestamp     not null,
    used_at     timestamp,
    created_at  timestamp     not null default now(),
    constraint pk_email_tokens          primary key (id),
    constraint uq_email_tokens_hash     unique (token_hash),
    constraint chk_email_tokens_purpose check (purpose in ('verify', 'change', 'reset')),
    constraint fk_email_tokens_user     foreign key (user_id) references ta_users (id) on delete cascade
);

-- envíos hechos sin conexión: el id lo genera el teléfono; si llega dos veces, el segundo se ignora
create table if not exists ta_sync_ops (
    client_id   uuid         not null,
    user_id     integer      not null,
    kind        varchar(20)  not null,
    created_at  timestamp    not null default now(),
    constraint pk_sync_ops        primary key (client_id),
    constraint chk_sync_ops_kind  check (kind in ('lesson', 'quick', 'energy')),
    constraint fk_sync_ops_user   foreign key (user_id) references ta_users (id) on delete cascade
);

-- un renglón por usuario, idioma y día con al menos una lección: racha, días estudiados y mejor racha
create table if not exists ta_study_days (
    user_id      integer  not null,
    language_id  integer  not null,
    study_date   date     not null,
    constraint pk_study_days       primary key (user_id, language_id, study_date),
    constraint fk_study_days_user  foreign key (user_id)     references ta_users (id)     on delete cascade,
    constraint fk_study_days_lang  foreign key (language_id) references ct_languages (id) on delete cascade
);

-- intentos del nivel rápido por día (máximo 3 por nivel; el día es el de la app, hora de méxico)
create table if not exists ta_quick_attempts (
    user_id     integer   not null,
    level_id    integer   not null,
    day         date      not null,
    attempts    smallint  not null default 0,
    constraint pk_quick_attempts       primary key (user_id, level_id, day),
    constraint fk_quick_attempts_user  foreign key (user_id)  references ta_users (id)  on delete cascade,
    constraint fk_quick_attempts_level foreign key (level_id) references ct_levels (id) on delete cascade
);

-- centro de práctica por día: memoramas terminados (tomīn en los primeros del día) y el intento extra
-- de nivel rápido que da el primer memorama (sirve para cualquier nivel; el día es el de la app, hora de méxico)
create table if not exists ta_practice_days (
    user_id           integer   not null,
    day               date      not null,
    memoramas         smallint  not null default 0,
    quick_bonus       boolean   not null default false,
    quick_bonus_used  boolean   not null default false,
    constraint pk_practice_days      primary key (user_id, day),
    constraint fk_practice_days_user foreign key (user_id) references ta_users (id) on delete cascade
);

-- cursos en pruebas asignados a un tester (p. ej. un hablante que revisa solo su curso).
-- tester sin renglones aquí → ve todos los cursos en pruebas; con renglones → solo esos. los publicados, siempre.
create table if not exists ta_user_course_access (
    user_id      integer      not null,
    language_id  integer      not null,
    created_at   timestamptz  not null default now(),
    constraint pk_user_course_access       primary key (user_id, language_id),
    constraint fk_user_course_access_user  foreign key (user_id)     references ta_users (id)     on delete cascade,
    constraint fk_user_course_access_lang  foreign key (language_id) references ct_languages (id) on delete cascade
);

-- recordatorio diario (web push): una suscripción por navegador o teléfono del usuario.
-- no guarda contenido de notificaciones; solo a dónde mandarlas y a qué hora local.
create table if not exists ta_push_subs (
    id           serial,
    user_id      integer       not null,
    endpoint     text          not null,                          -- url del servicio de push del navegador
    p256dh       varchar(255)  not null,
    auth_key     varchar(255)  not null,
    remind_at    time          not null default '19:00',
    time_zone    varchar(64)   not null default 'America/Mexico_City',
    last_sent    date,                                            -- día local del último recordatorio
    last_sent_at timestamptz,                                     -- momento del último (hay hasta 3 al día)
    lang         varchar(2)    not null default 'es',             -- idioma de los avisos (el de la app de la cuenta)
    created_at   timestamptz   not null default now(),
    constraint pk_push_subs           primary key (id),
    constraint uq_push_subs_endpoint  unique (endpoint),
    constraint fk_push_subs_user      foreign key (user_id) references ta_users (id) on delete cascade
);

-- créditos de los cursos: hablantes y colaboradores que dieron o revisaron el material de cada lengua.
-- solo se muestran con consent = true (aceptaron aparecer, con ese nombre y ese enlace).
create table if not exists ct_credits (
    id            serial,
    language_id   integer       not null,
    display_name  varchar(120)  not null,                         -- como quiere aparecer (puede ser su usuario)
    role          varchar(200)  not null,                         -- qué hizo: «revisó y corrigió el nivel 1»
    variant       varchar(120),                                   -- pueblo o variante, si lo quiere mostrar
    links         jsonb         not null default '[]',            -- redes o sitio: [{"label": "Instagram", "url": "https://…"}]
    sort_order    integer       not null default 0,
    consent       boolean       not null default false,
    user_id       integer,                                        -- su cuenta en la app (insignia de colaborador en su perfil)
    created_at    timestamptz   not null default now(),
    constraint pk_credits           primary key (id),
    constraint fk_credits_language  foreign key (language_id) references ct_languages (id) on delete cascade,
    constraint fk_credits_user      foreign key (user_id)     references ta_users (id)     on delete set null,
    constraint chk_credits_links    check (jsonb_typeof(links) = 'array')
);

-- seguir a otros usuarios. con perfil público se sigue directo (accepted); con privado queda en solicitud
-- (pending) hasta que la persona la acepta. amigos = se siguen los dos.
create table if not exists ta_follows (
    follower_id  integer      not null,                          -- quien sigue
    followed_id  integer      not null,                          -- a quien sigue
    status       varchar(10)  not null default 'accepted',
    created_at   timestamptz  not null default now(),
    constraint pk_follows           primary key (follower_id, followed_id),
    constraint fk_follows_follower  foreign key (follower_id) references ta_users (id) on delete cascade,
    constraint fk_follows_followed  foreign key (followed_id) references ta_users (id) on delete cascade,
    constraint chk_follows_self     check (follower_id <> followed_id),
    constraint chk_follows_status   check (status in ('accepted', 'pending'))
);

-- bloqueos entre usuarios: quien bloquea deja de ser visto, seguido y encontrado por el bloqueado (y al revés).
create table if not exists ta_blocks (
    blocker_id  integer      not null,                           -- quien bloquea
    blocked_id  integer      not null,                           -- a quien bloquea
    created_at  timestamptz  not null default now(),
    constraint pk_blocks          primary key (blocker_id, blocked_id),
    constraint fk_blocks_blocker  foreign key (blocker_id) references ta_users (id) on delete cascade,
    constraint fk_blocks_blocked  foreign key (blocked_id) references ta_users (id) on delete cascade,
    constraint chk_blocks_self    check (blocker_id <> blocked_id)
);

-- catálogo de palabras que no se permiten en nombres de usuario (ofensivas o reservadas).
-- se compara sin acentos, sin mayúsculas, sin signos y con números tipo leet (p0t0 = poto).
--   exact    : el usuario completo o una de sus partes (separadas por . _ o números) es la palabra
--   contains : la palabra aparece en cualquier parte (solo para palabras que no salen dentro de palabras normales)
create table if not exists ct_blocked_words (
    id          serial,
    word        varchar(60)  not null,
    match       varchar(10)  not null default 'exact',
    created_at  timestamptz  not null default now(),
    constraint pk_blocked_words        primary key (id),
    constraint uq_blocked_words_word   unique (word),
    constraint chk_blocked_words_match check (match in ('exact', 'contains'))
);

-- reportes de ejercicios y de perfiles (también llegan por correo); se revisan en el monitor
create table if not exists ta_reports (
    id           serial,
    kind         varchar(10)   not null,                     -- exercise · profile
    reporter_id  integer,
    reported_id  integer,                                    -- perfil reportado (solo kind = profile)
    subject      varchar(200)  not null,
    reasons      text          not null default '',          -- motivos separados por « | »
    comment      text          not null default '',
    details      jsonb         not null default '{}',        -- pantalla, ejercicio, respuestas, versión…
    status       varchar(10)   not null default 'pending',
    created_at   timestamptz   not null default now(),
    resolved_at  timestamptz,
    constraint pk_reports          primary key (id),
    constraint fk_reports_reporter foreign key (reporter_id) references ta_users (id) on delete set null,
    constraint fk_reports_reported foreign key (reported_id) references ta_users (id) on delete set null,
    constraint chk_reports_kind    check (kind in ('exercise', 'profile')),
    constraint chk_reports_status  check (status in ('pending', 'resolved'))
);

-- tomīn (moneda que solo se gana jugando) y chimalli (protector de racha): un renglón por usuario
create table if not exists ta_user_wallet (
    user_id        integer      not null,
    tomin          integer      not null default 0,
    chimalli       smallint     not null default 0,      -- protectores guardados (máximo 2)
    chimalli_week  date,                                  -- lunes de la última recarga gratis
    repaso_day     date,                                  -- día del último repaso rápido (energía gratis)
    repaso_count   smallint     not null default 0,       -- repasos rápidos de ese día
    updated_at     timestamptz  not null default now(),
    constraint pk_user_wallet        primary key (user_id),
    constraint chk_user_wallet_tomin check (tomin >= 0),
    constraint chk_user_wallet_chim  check (chimalli between 0 and 2),
    constraint fk_user_wallet_user   foreign key (user_id) references ta_users (id) on delete cascade
);

-- movimientos de tomīn: positivo = ganado, negativo = gastado. ref evita pagar dos veces el mismo premio (reto de racha)
create table if not exists ta_tomin_moves (
    id          serial,
    user_id     integer      not null,
    amount      integer      not null,
    reason      varchar(30)  not null,                    -- leccion, sin_errores, nivel_rapido, reto, chimalli, energia, ajuste
    ref         varchar(60),
    note        varchar(200),                             -- motivo de un ajuste manual desde el monitor
    created_at  timestamptz  not null default now(),
    constraint pk_tomin_moves      primary key (id),
    constraint uq_tomin_moves_ref  unique (user_id, ref),
    constraint fk_tomin_moves_user foreign key (user_id) references ta_users (id) on delete cascade
);

-- días que cuidó un chimalli: cuentan en la racha aunque ese día no se haya estudiado
create table if not exists ta_streak_freezes (
    user_id      integer  not null,
    freeze_date  date     not null,
    seen         boolean  not null default false,          -- ya vio «tu chimalli cuidó tu racha» al abrir la app
    constraint pk_streak_freezes      primary key (user_id, freeze_date),
    constraint fk_streak_freezes_user foreign key (user_id) references ta_users (id) on delete cascade
);

-- rachas con amigos (por invitación): crece cada día que estudian los dos, desde que se aceptó. se calcula al abrir
-- novedades a partir de ta_study_days. user_a < user_b: una sola racha por pareja
create table if not exists ta_friend_streaks (
    id           serial,
    user_a       integer      not null,
    user_b       integer      not null,
    inviter_id   integer      not null,
    status       varchar(10)  not null default 'pending',
    created_at   timestamptz  not null default now(),
    accepted_on  date,
    constraint pk_friend_streaks         primary key (id),
    constraint uq_friend_streaks_pair    unique (user_a, user_b),
    constraint chk_friend_streaks_order  check (user_a < user_b),
    constraint chk_friend_streaks_status check (status in ('pending', 'active')),
    constraint fk_friend_streaks_a       foreign key (user_a)     references ta_users (id) on delete cascade,
    constraint fk_friend_streaks_b       foreign key (user_b)     references ta_users (id) on delete cascade,
    constraint fk_friend_streaks_inv     foreign key (inviter_id) references ta_users (id) on delete cascade
);

-- novedades para los amigos: subió de nivel, cumplió un reto de racha, desbloqueó un logro, quedó en 1.º, 2.º o 3.er
-- lugar de su tabla de la semana, terminó su primera lección de un idioma o sacó un perfecto. se borran a los 7 días
create table if not exists ta_friend_events (
    id          serial,
    user_id     integer       not null,
    kind        varchar(15)   not null,                    -- level · streak · achievement · podium · first_lesson · perfect
    value       integer,                                   -- nivel, días del reto, id del logro, lugar o id del idioma
    label       varchar(200),                              -- nombre del logro o de la lección
    created_at  timestamptz   not null default now(),
    constraint pk_friend_events      primary key (id),
    constraint chk_friend_events_kind check (kind in ('level', 'streak', 'achievement', 'podium', 'first_lesson', 'perfect')),
    constraint fk_friend_events_user foreign key (user_id) references ta_users (id) on delete cascade
);

-- tabla de la semana: grupos de hasta 13 personas de todos los idiomas, se arman cada lunes (LeagueService).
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

-- choques de mano: uno por persona y novedad
create table if not exists ta_high_fives (
    event_id    integer      not null,
    from_id     integer      not null,
    created_at  timestamptz  not null default now(),
    constraint pk_high_fives       primary key (event_id, from_id),
    constraint fk_high_fives_event foreign key (event_id) references ta_friend_events (id) on delete cascade,
    constraint fk_high_fives_from  foreign key (from_id)  references ta_users (id) on delete cascade
);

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

-- ajustes que se cambian desde el monitor sin reiniciar el servicio (límites de uso, …)
create table if not exists ct_settings (
    key         varchar(60)   not null,
    value       varchar(200)  not null,
    updated_at  timestamptz   not null default now(),
    constraint pk_settings primary key (key)
);

-- ─────────────────────────────────────────────
--  índices
-- ─────────────────────────────────────────────
create index if not exists idx_levels_lang               on ct_levels (language_id);
create index if not exists idx_units_level               on ct_units (level_id);
create index if not exists idx_lessons_unit              on ct_lessons (unit_id);
create index if not exists idx_vocabulary_lang           on ct_vocabulary (language_id);
create index if not exists idx_unit_vocab_unit           on rl_unit_vocab (unit_id);
create index if not exists idx_unit_vocab_vocab          on rl_unit_vocab (vocab_id);
create index if not exists idx_exercises_unit            on ct_exercises (unit_id);
create index if not exists idx_writing_sys_lang          on ct_writing_systems (language_id);
create index if not exists idx_users_current_lang        on ta_users (current_lang);
create index if not exists idx_user_stats_user           on ta_user_stats (user_id);
create index if not exists idx_user_stats_lang           on ta_user_stats (language_id);
create index if not exists idx_user_progress_user        on ta_user_progress (user_id);
create index if not exists idx_user_progress_unit        on ta_user_progress (unit_id);
create index if not exists idx_lesson_hist_user          on ta_lesson_history (user_id);
create index if not exists idx_lesson_hist_unit          on ta_lesson_history (unit_id);
create index if not exists idx_lesson_hist_date          on ta_lesson_history (completed_at);
create index if not exists idx_user_achiev_user          on ta_user_achievements (user_id);
create index if not exists idx_user_achiev_achieve       on ta_user_achievements (achieve_id);
create index if not exists idx_email_tokens_user         on ta_email_tokens (user_id, created_at);
create index if not exists idx_email_tokens_user_purpose on ta_email_tokens (user_id, purpose, created_at);
create index if not exists idx_sync_ops_created          on ta_sync_ops (created_at);
create index if not exists idx_push_subs_user            on ta_push_subs (user_id);
create index if not exists idx_credits_language          on ct_credits (language_id);
create index if not exists idx_follows_followed          on ta_follows (followed_id, status);
create index if not exists idx_blocks_blocked            on ta_blocks (blocked_id);
create index if not exists idx_users_username_lower      on ta_users (lower(username) varchar_pattern_ops);
create index if not exists idx_reports_status            on ta_reports (status, created_at desc);
create index if not exists idx_reports_reported          on ta_reports (reported_id);
create index if not exists idx_tomin_moves_user          on ta_tomin_moves (user_id, created_at desc);
create index if not exists idx_friend_streaks_b          on ta_friend_streaks (user_b);
create index if not exists idx_friend_events_user        on ta_friend_events (user_id, created_at desc);
create index if not exists idx_friend_events_created     on ta_friend_events (created_at);
create index if not exists idx_high_fives_from           on ta_high_fives (from_id);
create index if not exists idx_league_members_group     on ta_league_members (week_start, group_no);

-- créditos: varias redes por persona (bases donde ct_credits se creó con un solo enlace)
alter table ct_credits add column if not exists links jsonb not null default '[]';
alter table ct_credits drop column if exists link_url;
alter table ct_credits drop column if exists link_label;

-- perfiles y seguidores (bases existentes)
alter table ta_users add column if not exists profile_public boolean not null default true;
alter table ct_credits add column if not exists user_id integer;
alter table ta_users add column if not exists social_seen_at timestamptz;
alter table ta_users add column if not exists suspended_at timestamptz;
do $$ begin
    if not exists (select 1 from pg_constraint where conname = 'fk_credits_user') then
        alter table ct_credits add constraint fk_credits_user foreign key (user_id) references ta_users (id) on delete set null;
    end if;
end $$;

-- recordatorio: varios avisos al día (bases donde ta_push_subs ya existía)
alter table ta_push_subs add column if not exists last_sent_at timestamptz;

-- avisos por tipo y hora del recordatorio (bases donde ta_users ya existía)
alter table ta_users add column if not exists notify_reminder boolean not null default true;
alter table ta_users add column if not exists notify_follows  boolean not null default true;
alter table ta_users add column if not exists remind_hour     smallint;
alter table ta_users drop constraint if exists chk_users_remind;
alter table ta_users add constraint chk_users_remind check (remind_hour between 7 and 21);

-- novedades: motivo de ajustes de tomīn y aviso del chimalli (bases donde ya existían las tablas).
-- los días que ya cuidó un chimalli antes de este cambio quedan como vistos (no salen de golpe al abrir la app)
alter table ta_tomin_moves add column if not exists note varchar(200);
alter table ta_streak_freezes add column if not exists seen boolean not null default true;
alter table ta_streak_freezes alter column seen set default false;

-- idioma de la app (es | en): cuenta y avisos de cada dispositivo (bases donde ya existían las tablas)
alter table ta_users add column if not exists ui_lang varchar(2) not null default 'es';
alter table ta_users drop constraint if exists chk_users_ui_lang;
alter table ta_users add constraint chk_users_ui_lang check (ui_lang in ('es', 'en', 'pt'));

-- portugués de brasil (pt) como idioma de la app
alter table ct_families add column if not exists name_pt varchar(100);
alter table ct_language_desc drop constraint if exists chk_language_desc_locale;
alter table ct_language_desc add constraint chk_language_desc_locale check (locale in ('es', 'en', 'pt'));
alter table ta_push_subs add column if not exists lang varchar(2) not null default 'es';

-- marcos de perfil, apoyo en ko-fi y repaso de errores (4.16): las tablas nuevas se crean arriba con create table
alter table ta_users add column if not exists frame varchar(20);
create index if not exists idx_kofi_events_user          on ta_kofi_events (user_id);
create index if not exists idx_word_mistakes_rank        on ta_word_mistakes (user_id, language_id, last_miss desc);

-- ─────────────────────────────────────────────
--  ajustes para bases que ya existían (re-ejecutables)
--  un cambio de estructura nuevo va aquí además de en su create table
-- ─────────────────────────────────────────────

-- rol tester (cursos en pruebas): la base de neon solo aceptaba 'user' y 'admin'
alter table ta_users drop constraint if exists chk_users_role;
alter table ta_users add constraint chk_users_role check (role in ('user', 'tester', 'admin'));

-- restos que ya no usa el back (opcional; revisa que estén vacíos antes de quitarlos)
-- select count(1) from ct_writing_systems where syllabary_data is not null or characters_json is not null or rules_json is not null;
-- alter table ct_writing_systems drop column if exists syllabary_data, drop column if exists characters_json, drop column if exists rules_json;
-- drop view if exists v_unit_access;

-- familias y descripción de cada curso (landing): la llave de ct_languages.family en bases que ya existían.
-- antes deben estar las 11 familias (2.-datos_generales.sql) y los códigos de family normalizados.
do $$
begin
    if not exists (select 1 from pg_constraint where conname = 'fk_languages_family') then
        alter table ct_languages add constraint fk_languages_family foreign key (family) references ct_families (code);
    end if;
end $$;

-- tabla de la semana (4.21): ta_league_weeks y ta_league_members se crean arriba con create table;
-- novedades nuevas de los amigos (podium, first_lesson, perfect)
alter table ta_friend_events drop constraint if exists chk_friend_events_kind;
alter table ta_friend_events add constraint chk_friend_events_kind
    check (kind in ('level', 'streak', 'achievement', 'podium', 'first_lesson', 'perfect'));

-- verificación: deben salir 44 tablas
select count(1) as tablas from information_schema.tables where table_schema = 'public' and table_type = 'BASE TABLE';
