-- ============================================================
--  migración: portugués de brasil (pt) como idioma de la app
--  tlahtolcalli  [postgresql] · ejecutar una vez en neon antes de desplegar el back; luego borrar.
--
--  · ta_users.ui_lang y ct_language_desc.locale aceptan 'pt'
--  · ct_families.name_pt (nombre de cada familia en portugués)
--  · texto en portugués de los cursos que ya están en la base (nhn, hus, yua, zai, nci).
--    los cursos sin texto en portugués (p. ej. tcf) salen en la portada con su texto en español.
--  re-ejecutable.
-- ============================================================

begin;

alter table ta_users drop constraint if exists chk_users_ui_lang;
alter table ta_users add constraint chk_users_ui_lang check (ui_lang in ('es', 'en', 'pt'));

alter table ct_language_desc drop constraint if exists chk_language_desc_locale;
alter table ct_language_desc add constraint chk_language_desc_locale check (locale in ('es', 'en', 'pt'));

alter table ct_families add column if not exists name_pt varchar(100);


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



-- texto de la landing (es | en | pt): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Variante nhn, escrita en ortografía moderna con macrones. Creado a partir de investigación; incorpora los comentarios de un hablante, pero no tiene una revisión completa.', null),
       ('en', 'Central Nahuatl', 'Variant nhn, written in modern spelling with macrons. Built from research; includes feedback from a speaker, but hasn''t had a full review.', null),
       ('pt', 'Náhuatl central', 'Variante nhn, escrita em ortografia moderna com mácrons. Criado a partir de pesquisa; inclui os comentários de um falante, mas não tem uma revisão completa.', null)
       ) as x (locale, name, description, variant)
 where l.code = 'nhn'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


-- texto de la landing (es | en | pt): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Variante hus de San Luis Potosí, con la norma de escritura del INALI. Creado a partir de investigación, sin revisión de hablantes.', 'San Luis Potosí'),
       ('en', null, 'Variant hus from San Luis Potosí, with INALI''s writing standard. Built from research, without review by speakers.', 'San Luis Potosí'),
       ('pt', null, 'Variante hus de San Luis Potosí, com a norma de escrita do INALI. Criado a partir de pesquisa, sem revisão de falantes.', 'San Luis Potosí')
       ) as x (locale, name, description, variant)
 where l.code = 'hus'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


-- texto de la landing (es | en | pt): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Variante yua de la península de Yucatán, con el alfabeto maya de 1984. Creado a partir de investigación, sin revisión de hablantes.', 'Península de Yucatán'),
       ('en', 'Yucatec Maya', 'Variant yua from the Yucatán Peninsula, with the 1984 Maya alphabet. Built from research, without review by speakers.', 'Yucatán Peninsula'),
       ('pt', 'Maia iucateque', 'Variante yua da península de Iucatã, com o alfabeto maia de 1984. Criado a partir de pesquisa, sem revisão de falantes.', 'Península de Iucatã')
       ) as x (locale, name, description, variant)
 where l.code = 'yua'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


-- texto de la landing (es | en | pt): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Diidxazá, escrito con un hablante de la lengua, que llenó y revisó las palabras y frases de cada nivel.', 'Istmo de Tehuantepec'),
       ('en', 'Isthmus Zapotec', 'Diidxazá, written with a speaker of the language, who filled in and reviewed the words and phrases of each level.', 'Isthmus of Tehuantepec'),
       ('pt', 'Zapoteco do Istmo', 'Diidxazá, escrito com um falante da língua, que preencheu e revisou as palavras e frases de cada nível.', 'Istmo de Tehuantepec')
       ) as x (locale, name, description, variant)
 where l.code = 'zai'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


-- texto de la landing (es | en | pt): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Náhuatl de los siglos XVI y XVII, con la ortografía de Molina y Carochi. Basado en fuentes históricas: hoy no tiene hablantes nativos.', 'Valle de México, siglos XVI y XVII'),
       ('en', 'Classical Nahuatl', 'Nahuatl of the 16th and 17th centuries, with the spelling of Molina and Carochi. Based on historical sources: it has no native speakers today.', 'Valley of Mexico, 16th–17th centuries'),
       ('pt', 'Náhuatl clássico', 'Náhuatl dos séculos XVI e XVII, com a ortografia de Molina e Carochi. Baseado em fontes históricas: hoje não tem falantes nativos.', 'Vale do México, séculos XVI e XVII')
       ) as x (locale, name, description, variant)
 where l.code = 'nci'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


commit;

-- verificación: cada curso con sus textos (es, en, pt) y las familias con nombre en portugués
select l.code, string_agg(d.locale, ', ' order by d.locale) as textos
  from ct_languages l
  left join ct_language_desc d on d.language_id = l.id
 group by l.code
 order by l.code;
select code, name_pt from ct_families order by code;
