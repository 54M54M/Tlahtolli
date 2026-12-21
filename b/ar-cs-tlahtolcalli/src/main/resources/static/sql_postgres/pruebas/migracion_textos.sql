-- ============================================================
--  migración: logros y glosario en inglés y portugués
--  tlahtolcalli  [postgresql] · ejecutar una vez en neon antes de desplegar el back; luego borrar.
--
--  · ct_achievement_desc: título, descripción y requisito de cada logro (en | pt)
--  · ct_writing_system_desc: nombre, descripción, notas y explicación de cada letra del glosario (en | pt)
--  · carga los textos de los 9 logros y del glosario de nhn, hus, zai, nci y yua.
--    los cursos sin texto (p. ej. tcf) siguen saliendo en español.
--  re-ejecutable.
-- ============================================================

begin;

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


-- glosario en otros idiomas de la app (en | pt): nombre, descripción, notas y explicación de cada letra
insert into ct_writing_system_desc (writing_system_id, locale, system_name, description, notes, hints)
select w.id, x.locale, x.system_name, x.description, x.notes, x.hints
  from ct_writing_systems w
  join ct_languages l on l.id = w.language_id and l.code = 'nhn'
  cross join (values
       ('en', 'modern alphabet', 'Modern spelling with macrons for long vowels. Draft pending validation with speakers of the variant.',
        '["Ch, tl, ts and kw are single sounds and are not split when dividing syllables", "A final tl stays in the previous syllable: xō-chitl, ne-wātl", "The macron marks a long vowel: ā, ē, ī, ō (ātl water, nāwi four, ōme two)", "The j marks the saltillo (a glottal stop): tlasojkāmati, kēmaj, ajmo", "The x sounds like sh: ximopanōlti", "A double l is pronounced as two l sounds: kwal-li", "Spanish accent marks are not used"]',
        '{"j": "At the end of a syllable it is a catch in the voice or a soft h: tlajtoli", "tl": "A single sound, like the tl in «atlas» said quickly", "ā": "The a is longer: aa", "ē": "The e is longer: ee", "ī": "The i is longer: ii", "ō": "The o is longer: oo"}'),
       ('pt', 'alfabeto moderno', 'Ortografia moderna com mácron para a vogal longa. Rascunho pendente de validação com falantes da variante.',
        '["Ch, tl, ts e kw representam um único som e não se separam na divisão silábica", "O tl final fica na sílaba anterior: xō-chitl, ne-wātl", "O mácron marca a vogal longa: ā, ē, ī, ō (ātl água, nāwi quatro, ōme dois)", "O j marca o saltillo (corte de voz): tlasojkāmati, kēmaj, ajmo", "O x soa como o x de «xícara»: ximopanōlti", "O l duplo se pronuncia como dois l: kwal-li", "Não se usam os acentos do espanhol"]',
        '{"j": "No fim de sílaba é um corte de voz ou um h suave: tlajtoli", "tl": "Um único som, como o tl de «atlas» dito rápido", "ā": "O a se alonga: aa", "ē": "O e se alonga: ee", "ī": "O i se alonga: ii", "ō": "O o se alonga: oo"}')
       ) as x (locale, system_name, description, notes, hints)
on conflict (writing_system_id, locale) do update
   set system_name = excluded.system_name, description = excluded.description, notes = excluded.notes, hints = excluded.hints;


-- glosario en otros idiomas de la app (en | pt): nombre, descripción, notas y explicación de cada letra
insert into ct_writing_system_desc (writing_system_id, locale, system_name, description, notes, hints)
select w.id, x.locale, x.system_name, x.description, x.notes, x.hints
  from ct_writing_systems w
  join ct_languages l on l.id = w.language_id and l.code = 'hus'
  cross join (values
       ('en', 'Tének alphabet', 'Tének writing standard (INALI). Base variant: San Luis Potosí. Draft pending validation with speakers.',
        '["Vowels: a, e, i, o, u; with an accent they are long: á, é, í, ó, ú (atáj, búk)", "The single quote is the saltillo (a glottal stop): ja'', bó'', kó''ol", "Ch, dh, kw, ts and tx are single sounds and are not split when dividing syllables", "Glottalized: b'', ch'', k'', k''w, t'', ts'', y'' (k''ubak, t''ojlab)", "Syllables: a consonant between vowels starts the next syllable (u-tsun, ba-t''aw, ko-xol)", "Plural in San Luis Potosí with -chik: tatá''chik, jajáchik, inikchik"]',
        '{"dh": "Like the th in «think»", "''": "A short catch of the voice in the throat", "b''": "Said with a burst of air from the throat", "ch''": "Said with a burst of air from the throat", "k''": "Said with a burst of air from the throat", "k''w": "Said with a burst of air from the throat", "t''": "Said with a burst of air from the throat", "ts''": "Said with a burst of air from the throat", "y''": "Said with a burst of air from the throat", "á": "The a is longer: aa", "é": "The e is longer: ee", "í": "The i is longer: ii", "ó": "The o is longer: oo", "ú": "The u is longer: uu"}'),
       ('pt', 'alfabeto tének', 'Norma de escrita do tének (INALI). Variante base: San Luis Potosí. Rascunho pendente de validação com falantes.',
        '["Vogais: a, e, i, o, u; com acento são longas: á, é, í, ó, ú (atáj, búk)", "O apóstrofo sozinho é o saltillo (corte de voz): ja'', bó'', kó''ol", "Ch, dh, kw, ts e tx são um único som e não se separam na divisão silábica", "Glotalizadas: b'', ch'', k'', k''w, t'', ts'', y'' (k''ubak, t''ojlab)", "Divisão silábica: uma consoante entre vogais abre a sílaba seguinte (u-tsun, ba-t''aw, ko-xol)", "Plural em San Luis Potosí com -chik: tatá''chik, jajáchik, inikchik"]',
        '{"dh": "Como o th do inglês em «think»", "''": "Um corte breve da voz na garganta", "b''": "Diz-se com um golpe de ar na garganta", "ch''": "Diz-se com um golpe de ar na garganta", "k''": "Diz-se com um golpe de ar na garganta", "k''w": "Diz-se com um golpe de ar na garganta", "t''": "Diz-se com um golpe de ar na garganta", "ts''": "Diz-se com um golpe de ar na garganta", "y''": "Diz-se com um golpe de ar na garganta", "á": "O a se alonga: aa", "é": "O e se alonga: ee", "í": "O i se alonga: ii", "ó": "O o se alonga: oo", "ú": "O u se alonga: uu"}')
       ) as x (locale, system_name, description, notes, hints)
on conflict (writing_system_id, locale) do update
   set system_name = excluded.system_name, description = excluded.description, notes = excluded.notes, hints = excluded.hints;


-- glosario en otros idiomas de la app (en | pt): nombre, descripción, notas y explicación de cada letra
insert into ct_writing_system_desc (writing_system_id, locale, system_name, description, notes, hints)
select w.id, x.locale, x.system_name, x.description, x.notes, x.hints
  from ct_writing_systems w
  join ct_languages l on l.id = w.language_id and l.code = 'zai'
  cross join (values
       ('en', 'Zapotec popular alphabet', 'Popular alphabet of Isthmus Zapotec. Base variant: Juchitán. Test draft, pending validation with speakers.',
        '["Checked vowels: written with an apostrophe after the vowel (ya'', co'', ndi'')", "Broken vowels: written with two equal vowels (naa, beeu, diidxa'')", "c goes with a, o, u (cadu''yanu); qu with e, i (xquixepe''); hu sounds like w (huiini'')", "A single r is always soft (sicarú); rr is trilled", "xh sounds like a soft sh, like the s in «measure» (bixhoze); x like sh (xiiñi'')", "dx sounds close to the English j (diidxa'', gubidxa)", "The accent marks a high tone where words need to be told apart (xquíxe)", "f, k and other Spanish letters only appear in loanwords"]',
        '{"a''": "The a is cut short, with a brief stop in the throat", "e''": "The e is cut short, with a brief stop in the throat", "i''": "The i is cut short, with a brief stop in the throat", "o''": "The o is cut short, with a brief stop in the throat", "u''": "The u is cut short, with a brief stop in the throat", "aa": "The a is longer: aa", "ee": "The e is longer: ee", "ii": "The i is longer: ii", "oo": "The o is longer: oo", "uu": "The u is longer: uu", "c": "Sounds like k; goes with a, o, u: ca = ka", "dx": "Close to the English j («jeans»): dxa = dya", "g": "Always hard, as in «go»", "hu": "Like the English w: hua = wa", "qu": "Sounds like k; goes with e, i: que = ke", "r": "Always a single tap, like the tt in American «butter»", "rr": "Trilled, as in Spanish «perro»", "x": "Like the English sh: xa = sha", "xh": "A soft sh, like the s in «measure»: xha = zha", "z": "Sounds like s: za = sa"}'),
       ('pt', 'alfabeto popular zapoteco', 'Alfabeto popular do zapoteco do Istmo. Variante base: Juchitán. Rascunho de teste, pendente de validação com falantes.',
        '["Vogais cortadas: escrevem-se com apóstrofo depois da vogal (ya'', co'', ndi'')", "Vogais quebradas: escrevem-se com duas vogais iguais (naa, beeu, diidxa'')", "c vai com a, o, u (cadu''yanu); qu com e, i (xquixepe''); hu soa como w (huiini'')", "O r simples é sempre fraco, como em «caro» (sicarú); o rr é forte e vibrado", "xh soa como o j de «janela» (bixhoze); x como o x de «xícara» (xiiñi'')", "dx soa parecido com o j do inglês (diidxa'', gubidxa)", "O acento marca o tom alto onde é preciso distinguir palavras (xquíxe)", "f, k e outras letras do espanhol só aparecem em empréstimos"]',
        '{"a''": "O a é cortado de repente, com uma pausa breve na garganta", "e''": "O e é cortado de repente, com uma pausa breve na garganta", "i''": "O i é cortado de repente, com uma pausa breve na garganta", "o''": "O o é cortado de repente, com uma pausa breve na garganta", "u''": "O u é cortado de repente, com uma pausa breve na garganta", "aa": "O a se alonga: aa", "ee": "O e se alonga: ee", "ii": "O i se alonga: ii", "oo": "O o se alonga: oo", "uu": "O u se alonga: uu", "c": "Soa como k; vai com a, o, u: ca = ka", "dx": "Parecido com o j do inglês («jeans»): dxa = dya", "g": "Sempre como em «gato»", "hu": "Como o w do inglês: hua = wa", "qu": "Soa como k; vai com e, i: que = ke", "r": "Sempre fraco, como em «caro»", "rr": "Forte e vibrado, como o rr do espanhol «perro»", "x": "Como o x de «xícara»: xa = sha", "xh": "Como o j de «janela»: xha = zha", "z": "Soa como s: za = sa"}')
       ) as x (locale, system_name, description, notes, hints)
on conflict (writing_system_id, locale) do update
   set system_name = excluded.system_name, description = excluded.description, notes = excluded.notes, hints = excluded.hints;


-- glosario en otros idiomas de la app (en | pt): nombre, descripción, notas y explicación de cada letra
insert into ct_writing_system_desc (writing_system_id, locale, system_name, description, notes, hints)
select w.id, x.locale, x.system_name, x.description, x.notes, x.hints
  from ct_writing_systems w
  join ct_languages l on l.id = w.language_id and l.code = 'nci'
  cross join (values
       ('en', 'classical alphabet', 'Traditional spelling of Classical Nahuatl (Molina, Carochi) with a macron for long vowels and h for the saltillo. Draft pending review by specialists.',
        '["Traditional spelling of Molina and Carochi, with a macron for long vowels and h for the saltillo", "C before a and o, and qu before e and i, sound like k: calli, quēmah", "C before e and i, and z, sound like s: cenca, mōztla", "Cu and uc sound like kw: cualli, yancuic; hu and uh sound like w: huēyi, nocnīuh", "Ch, tl, tz, cu and hu are single sounds and are not split when dividing syllables", "The macron marks a long vowel: ā, ē, ī, ō (ātl water, nāhui four, ōme two)", "The h marks the saltillo (a glottal stop): quēmah, ahmō, tehhuātl", "The x sounds like sh: xōchitl", "Spanish accent marks are not used"]',
        null),
       ('pt', 'alfabeto clássico', 'Ortografia tradicional do náhuatl clássico (Molina, Carochi) com mácron para a vogal longa e h para o saltillo. Rascunho pendente de revisão por especialistas.',
        '["Ortografia tradicional de Molina e Carochi, com mácron para a vogal longa e h para o saltillo", "C antes de a e o, e qu antes de e e i, soam como k: calli, quēmah", "C antes de e e i, e o z, soam como s: cenca, mōztla", "Cu e uc soam como kw: cualli, yancuic; hu e uh soam como w: huēyi, nocnīuh", "Ch, tl, tz, cu e hu representam um único som e não se separam na divisão silábica", "O mácron marca a vogal longa: ā, ē, ī, ō (ātl água, nāhui quatro, ōme dois)", "O h marca o saltillo (corte de voz): quēmah, ahmō, tehhuātl", "O x soa como o x de «xícara»: xōchitl", "Não se usam os acentos do espanhol"]',
        null)
       ) as x (locale, system_name, description, notes, hints)
on conflict (writing_system_id, locale) do update
   set system_name = excluded.system_name, description = excluded.description, notes = excluded.notes, hints = excluded.hints;


-- glosario en otros idiomas de la app (en | pt): nombre, descripción, notas y explicación de cada letra
insert into ct_writing_system_desc (writing_system_id, locale, system_name, description, notes, hints)
select w.id, x.locale, x.system_name, x.description, x.notes, x.hints
  from ct_writing_systems w
  join ct_languages l on l.id = w.language_id and l.code = 'yua'
  cross join (values
       ('en', 'Maya alphabet', '1984 Maya alphabet. Base variant: Peninsular Maya. Test draft, pending validation with speakers.',
        '["Double vowel = long vowel: k''aaba'', naj / taata", "Acute accent = high tone on a long vowel: áak''ab, óox", "The single quote is the glottal stop: ja'', na'', ma''alob", "Glottalized: ch'', k'', p'', t'', ts'' (k''iin, ts''íib)", "x sounds like sh (ixi''im); j like a soft h (jun, ja'')"]',
        '{"aa": "The a is longer: aa", "ee": "The e is longer: ee", "ii": "The i is longer: ii", "oo": "The o is longer: oo", "uu": "The u is longer: uu", "ch''": "Said with a burst of air from the throat", "k''": "Said with a burst of air from the throat", "p''": "Said with a burst of air from the throat", "t''": "Said with a burst of air from the throat", "ts''": "Said with a burst of air from the throat"}'),
       ('pt', 'alfabeto maia', 'Alfabeto maia de 1984. Variante base: maia peninsular. Rascunho de teste, pendente de validação com falantes.',
        '["Vogal dupla = vogal longa: k''aaba'', naj / taata", "Acento agudo = tom alto em vogal longa: áak''ab, óox", "O apóstrofo sozinho é o corte glotal: ja'', na'', ma''alob", "Glotalizadas: ch'', k'', p'', t'', ts'' (k''iin, ts''íib)", "x soa como o x de «xícara» (ixi''im); j como um h aspirado (jun, ja'')"]',
        '{"aa": "O a se alonga: aa", "ee": "O e se alonga: ee", "ii": "O i se alonga: ii", "oo": "O o se alonga: oo", "uu": "O u se alonga: uu", "ch''": "Diz-se com um golpe de ar na garganta", "k''": "Diz-se com um golpe de ar na garganta", "p''": "Diz-se com um golpe de ar na garganta", "t''": "Diz-se com um golpe de ar na garganta", "ts''": "Diz-se com um golpe de ar na garganta"}')
       ) as x (locale, system_name, description, notes, hints)
on conflict (writing_system_id, locale) do update
   set system_name = excluded.system_name, description = excluded.description, notes = excluded.notes, hints = excluded.hints;


commit;

-- verificación: 18 textos de logros (9 × en, pt) y 2 por glosario
select 'ct_achievement_desc' as tabla, count(1) as registros from ct_achievement_desc
union all
select 'ct_writing_system_desc (' || l.code || ')', count(d.id)
  from ct_languages l
  join ct_writing_systems w on w.language_id = l.id
  left join ct_writing_system_desc d on d.writing_system_id = w.id
 group by l.code;
