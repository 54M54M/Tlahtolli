-- ============================================================
--  2. datos generales — tlahtolcalli  [postgresql]
--
--  familias lingüísticas, usuario demo (contraseña demo1234), su energía y los logros globales.
--  ejecutar después de 1.-esquema.sql y antes de los cursos (los cursos le abren la primera
--  unidad al usuario demo). reemplaza a los scripts 2 y 3.
--
--  re-ejecutable: no duplica ni pisa lo que ya existe.
-- ============================================================

begin;

-- las 11 familias lingüísticas de méxico (inali). code = ct_languages.family; los nombres salen en la landing
insert into ct_families (code, name_es, name_en, name_pt)
values ('algic',           'Álgica',             'Algic',            'Álgica'),
       ('uto-aztec',       'Yuto-nahua',         'Uto-Aztecan',      'Uto-asteca'),
       ('cochimi-yuman',   'Cochimí-yumana',     'Cochimí-Yuman',    'Cochimí-yumana'),
       ('seri',            'Seri',               'Seri',             'Seri'),
       ('otomangue',       'Oto-mangue',         'Oto-Manguean',     'Oto-mangue'),
       ('maya',            'Maya',               'Mayan',            'Maia'),
       ('totonac-tepehua', 'Totonaco-tepehua',   'Totonac-Tepehua',  'Totonaco-tepehua'),
       ('tarascan',        'Tarasca',            'Tarascan',         'Tarasca'),
       ('mixe-zoque',      'Mixe-zoque',         'Mixe-Zoque',       'Mixe-zoque'),
       ('chontal-oaxaca',  'Chontal de Oaxaca',  'Oaxaca Chontal',   'Chontal de Oaxaca'),
       ('huave',           'Huave',              'Huave',            'Huave')
on conflict (code) do update set name_es = excluded.name_es, name_en = excluded.name_en, name_pt = excluded.name_pt;

-- usuario demo · hash bcrypt (strength 10) de 'demo1234'
insert into ta_users (username, full_name, email, password_hash, email_verified, email_verified_at)
values ('tetecuhtli', 'UserDemo', 'demo@tlahtolli.mx',
        '$2a$10$LS0y45bwfjhU/YXkI6Txou8q6G2KQbljINC0u.W4CGU9jRjod9ksa', true, now())
on conflict do nothing;   -- ya existe (por usuario o por correo)

insert into ta_user_energy (user_id, max_energy, current_enrg, streak_count, last_update, daily_usage)
select id, 15, 15, 0, now(), 0 from ta_users where username = 'tetecuhtli'
on conflict (user_id) do nothing;

-- logros globales (language_tag null = todos los idiomas)
insert into ct_achievements (title, description, icon, xp_reward, requirement, category, rarity, language_tag)
select x.title, x.description, x.icon, x.xp_reward, x.requirement, x.category, x.rarity, null
  from (values
        ('Primer Día',              'Completaste tu primera lección',          '🎉',  50, 'completar 1 lección',       'general',     'common'),
        ('Racha de 7 días',         'Estudiaste durante 7 días consecutivos',  '🔥', 100, 'mantener racha de 7 días',  'dedication',  'rare'),
        ('Vocabulario Básico',      'Aprendiste 50 palabras nuevas',           '📚', 150, 'aprender 50 palabras',      'vocabulary',  'common'),
        ('Racha de 30 días',        'Estudiaste durante 30 días consecutivos', '⚡', 300, 'mantener racha de 30 días', 'dedication',  'epic'),
        ('Perfeccionista',          'Completaste 10 lecciones perfectas',      '⭐', 200, '10 lecciones perfectas',    'performance', 'rare'),
        ('Estudiante Comprometido', 'Estudiaste 1000 minutos',                 '⏰', 150, '1000 minutos de estudio',   'dedication',  'common'),
        ('Racha salvada',           'Un chimalli cuidó tu racha',              '🛡️',  50, 'un chimalli cuida tu racha',      'dedication', 'common'),
        ('Primera compra',          'Compraste algo en el Tianquiz',           '🛍️',  50, 'primera compra en el tianquiz',   'general',    'common'),
        ('Costal lleno',            'Juntaste 500 tomīn ganados',              '💰', 100, 'juntar 500 tomīn',                 'general',    'rare')
       ) as x(title, description, icon, xp_reward, requirement, category, rarity)
 where not exists (select 1 from ct_achievements a where a.title = x.title);

-- logros en otros idiomas de la app (en | pt), por el título en español
insert into ct_achievement_desc (achievement_id, locale, title, description, requirement)
select a.id, x.locale, x.title, x.description, x.requirement
  from ct_achievements a
  join (values
       ('Primer Día', 'en', 'First Day', 'You completed your first lesson', 'complete 1 lesson'),
       ('Primer Día', 'pt', 'Primeiro dia', 'Você concluiu sua primeira lição', 'concluir 1 lição'),
       ('Racha de 7 días', 'en', '7-Day Streak', 'You studied 7 days in a row', 'keep a 7-day streak'),
       ('Racha de 7 días', 'pt', 'Sequência de 7 dias', 'Você estudou 7 dias seguidos', 'manter uma sequência de 7 dias'),
       ('Vocabulario Básico', 'en', 'Basic Vocabulary', 'You learned 50 new words', 'learn 50 words'),
       ('Vocabulario Básico', 'pt', 'Vocabulário básico', 'Você aprendeu 50 palavras novas', 'aprender 50 palavras'),
       ('Racha de 30 días', 'en', '30-Day Streak', 'You studied 30 days in a row', 'keep a 30-day streak'),
       ('Racha de 30 días', 'pt', 'Sequência de 30 dias', 'Você estudou 30 dias seguidos', 'manter uma sequência de 30 dias'),
       ('Perfeccionista', 'en', 'Perfectionist', 'You completed 10 perfect lessons', '10 perfect lessons'),
       ('Perfeccionista', 'pt', 'Perfeccionista', 'Você concluiu 10 lições perfeitas', '10 lições perfeitas'),
       ('Estudiante Comprometido', 'en', 'Committed Learner', 'You studied for 1000 minutes', '1000 minutes of study'),
       ('Estudiante Comprometido', 'pt', 'Estudante dedicado', 'Você estudou 1000 minutos', '1000 minutos de estudo'),
       ('Racha salvada', 'en', 'Streak Saved', 'A chimalli protected your streak', 'a chimalli protects your streak'),
       ('Racha salvada', 'pt', 'Sequência salva', 'Um chimalli protegeu sua sequência', 'um chimalli protege sua sequência'),
       ('Primera compra', 'en', 'First Purchase', 'You bought something at the Tianquiz', 'first purchase at the tianquiz'),
       ('Primera compra', 'pt', 'Primeira compra', 'Você comprou algo no Tianquiz', 'primeira compra no tianquiz'),
       ('Costal lleno', 'en', 'Full Sack', 'You collected 500 earned tomīn', 'collect 500 tomīn'),
       ('Costal lleno', 'pt', 'Saco cheio', 'Você juntou 500 tomīn ganhos', 'juntar 500 tomīn')
       ) as x (es_title, locale, title, description, requirement) on x.es_title = a.title
on conflict (achievement_id, locale) do update
   set title = excluded.title, description = excluded.description, requirement = excluded.requirement;

commit;

-- verificación
select 'ta_users' as tabla, count(1) as registros from ta_users
union all select 'ta_user_energy', count(1) from ta_user_energy
union all select 'ct_achievements', count(1) from ct_achievements
union all select 'ct_achievement_desc', count(1) from ct_achievement_desc;
