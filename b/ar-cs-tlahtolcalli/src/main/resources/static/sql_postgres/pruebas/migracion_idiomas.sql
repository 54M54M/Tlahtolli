-- ============================================================
--  migración: familias lingüísticas y descripción de los cursos (landing)
--  tlahtolcalli  [postgresql] · ejecutar una vez en neon antes de desplegar el back; luego borrar.
--
--  · crea ct_families (11 familias del inali) y ct_language_desc (nombre, descripción y variante por idioma de la app)
--  · ct_languages.family pasa a ser llave de ct_families
--  · carga la descripción de los cursos que ya están en la base (nhn, hus, yua, zai, nci)
--  re-ejecutable.
-- ============================================================

begin;

-- familias lingüísticas de méxico (inali, 11). code es la clave que usa ct_languages.family;
-- las 11 filas se cargan en 2.-datos_generales.sql
create table if not exists ct_families (
    code     varchar(40)   not null,
    name_es  varchar(100)  not null,
    name_en  varchar(100)  not null,
    constraint pk_families primary key (code)
);

-- texto de cada curso en la landing, por idioma de la app (es | en): nombre, descripción y variante (pueblo o región).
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
    constraint chk_language_desc_locale check (locale in ('es', 'en')),
    constraint fk_language_desc_lang    foreign key (language_id) references ct_languages (id) on delete cascade
);

-- las 11 familias lingüísticas de méxico (inali). code = ct_languages.family; los nombres salen en la landing
insert into ct_families (code, name_es, name_en)
values ('algic',           'Álgica',             'Algic'),
       ('uto-aztec',       'Yuto-nahua',         'Uto-Aztecan'),
       ('cochimi-yuman',   'Cochimí-yumana',     'Cochimí-Yuman'),
       ('seri',            'Seri',               'Seri'),
       ('otomangue',       'Oto-mangue',         'Oto-Manguean'),
       ('maya',            'Maya',               'Mayan'),
       ('totonac-tepehua', 'Totonaco-tepehua',   'Totonac-Tepehua'),
       ('tarascan',        'Tarasca',            'Tarascan'),
       ('mixe-zoque',      'Mixe-zoque',         'Mixe-Zoque'),
       ('chontal-oaxaca',  'Chontal de Oaxaca',  'Oaxaca Chontal'),
       ('huave',           'Huave',              'Huave')
on conflict (code) do update set name_es = excluded.name_es, name_en = excluded.name_en;

-- familias que no estén en el catálogo (no debería haber ninguna): se dejan sin familia para no romper la llave
update ct_languages set family = null where family is not null and family not in (select code from ct_families);

do $$
begin
    if not exists (select 1 from pg_constraint where conname = 'fk_languages_family') then
        alter table ct_languages add constraint fk_languages_family foreign key (family) references ct_families (code);
    end if;
end $$;


-- texto de la landing (es | en): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Variante nhn, escrita en ortografía moderna con macrones. Creado a partir de investigación; incorpora los comentarios de un hablante, pero no tiene una revisión completa.', null),
       ('en', 'Central Nahuatl', 'Variant nhn, written in modern spelling with macrons. Built from research; includes feedback from a speaker, but hasn''t had a full review.', null)
       ) as x (locale, name, description, variant)
 where l.code = 'nhn'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


-- texto de la landing (es | en): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Variante hus de San Luis Potosí, con la norma de escritura del INALI. Creado a partir de investigación, sin revisión de hablantes.', 'San Luis Potosí'),
       ('en', null, 'Variant hus from San Luis Potosí, with INALI''s writing standard. Built from research, without review by speakers.', 'San Luis Potosí')
       ) as x (locale, name, description, variant)
 where l.code = 'hus'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


-- texto de la landing (es | en): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Variante yua de la península de Yucatán, con el alfabeto maya de 1984. Creado a partir de investigación, sin revisión de hablantes.', 'Península de Yucatán'),
       ('en', 'Yucatec Maya', 'Variant yua from the Yucatán Peninsula, with the 1984 Maya alphabet. Built from research, without review by speakers.', 'Yucatán Peninsula')
       ) as x (locale, name, description, variant)
 where l.code = 'yua'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


-- texto de la landing (es | en): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Diidxazá, escrito con un hablante de la lengua, que llenó y revisó las palabras y frases de cada nivel.', 'Istmo de Tehuantepec'),
       ('en', 'Isthmus Zapotec', 'Diidxazá, written with a speaker of the language, who filled in and reviewed the words and phrases of each level.', 'Isthmus of Tehuantepec')
       ) as x (locale, name, description, variant)
 where l.code = 'zai'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


-- texto de la landing (es | en): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Náhuatl de los siglos XVI y XVII, con la ortografía de Molina y Carochi. Basado en fuentes históricas: hoy no tiene hablantes nativos.', 'Valle de México, siglos XVI y XVII'),
       ('en', 'Classical Nahuatl', 'Nahuatl of the 16th and 17th centuries, with the spelling of Molina and Carochi. Based on historical sources: it has no native speakers today.', 'Valley of Mexico, 16th–17th centuries')
       ) as x (locale, name, description, variant)
 where l.code = 'nci'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;


-- texto de la landing (es | en): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
from ct_languages l, (values
                          ('es', null, 'Variante tcf (tlapaneco central bajo), con la norma de escritura del INALI. Creado a partir de investigación, sin revisión de hablantes.', 'San Luis Acatlán, Guerrero'),
                          ('en', 'Me''phaa (Tlapanec)', 'Variant tcf (Lower Central Tlapanec), with INALI''s writing standard. Built from research, without review by speakers.', 'San Luis Acatlán, Guerrero')
) as x (locale, name, description, variant)
where l.code = 'tcf'
    on conflict (language_id, locale) do update
                                             set name = excluded.name, description = excluded.description, variant = excluded.variant;

commit;

-- verificación: 11 familias, cada curso con su familia y sus dos textos (es, en)
select l.code, l.family, f.name_es, count(d.id) as textos
  from ct_languages l
  left join ct_families f on f.code = l.family
  left join ct_language_desc d on d.language_id = l.id
 group by l.code, l.family, f.name_es
 order by l.code;
