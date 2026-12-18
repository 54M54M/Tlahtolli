-- ============================================================
--  diidxazá (zai) y maya (yua) · cada forma con su propia aclaración (13-dic-2026)
--  antes varias formas decían lo mismo («¿cómo estás?» para xi nuu xou', xi modo nuulu' y xi tal xa):
--  la burbuja no decía cuál se pedía y la pista enseñaba otra forma.
--  ahora cada registro dice cuál es: (forma tradicional), (forma común), (forma con «tal»)…
--  además: «tal ((del español))» en la explicación de xi tal xa.
--  para una base que ya tiene los cursos; curso_zai.sql y curso_yua.sql ya traen lo corregido.
--  re-ejecutable. no toca avance de usuarios. después de ejecutarlo se puede borrar.
-- ============================================================

begin;

-- vocabulario: traducción con su aclaración
update ct_vocabulary v
   set translation = x.translation
  from (values
        ('zai', 'Xi nuu xou''?',            '¿cómo estás? (forma tradicional)'),
        ('zai', 'Xi modo nuulu''?',         '¿cómo estás? (forma común)'),
        ('zai', 'Xi tal xa?',               '¿cómo estás? (forma con «tal»)'),
        ('zai', 'Xi sica nuu ladxidólu?',   '¿cómo te sientes? (forma tradicional)'),
        ('zai', 'Xi sica nuu ladxidótu?',   '¿cómo se sienten? (forma tradicional)'),
        ('zai', 'Xi modo nuube?',           '¿cómo está él / ella? (forma común)'),
        ('zai', 'Xi nuu xabe?',             '¿cómo está él / ella? (forma tradicional)'),
        ('zai', 'Cadu''yanu',               'nos vemos (todos)'),
        ('zai', 'Binni lidxe',              'mi familia (la gente de mi casa)'),
        ('zai', 'Nabeza'' ne binni lidxe',  'vivo con mi familia (la gente de mi casa)'),
        ('zai', 'Tulá jñou''?',             '¿cómo se llama tu mamá? (forma corta)'),
        ('zai', 'Tulá jñaalu?',             '¿cómo se llama tu mamá? (forma con -lu)'),
        ('yua', 'Dios bo''otik',            'gracias (forma común)'),
        ('yua', 'Yuum bo''otik',            'gracias (forma tradicional) (lit. que el señor lo pague)'),
        ('yua', 'Jun',                      'uno (al contar)'),
        ('yua', 'Bej',                      'camino (sendero)'),
        ('yua', 'Kin xíimbal',              'camino (yo camino)')
       ) as x(code, word, translation)
  join ct_languages la on la.code = x.code
 where v.language_id = la.id and v.word = x.word;

update ct_vocabulary v
   set breakdown = 'xi = qué; tal = palabra del español; xa = amigo, conocido'
  from ct_languages la
 where v.language_id = la.id and la.code = 'zai' and v.word = 'Xi tal xa?';

-- ejercicios de opción múltiple: la burbuja dice qué forma se pide
update ct_exercises e
   set answer = x.answer
  from (values
        ('zai', 'Xi nuu xou''?',            '¿Cómo estás? (forma tradicional)'),
        ('zai', 'Xi modo nuulu''?',         '¿Cómo estás? (forma común)'),
        ('zai', 'Xi tal xa?',               '¿Cómo estás? (forma con «tal»)'),
        ('zai', 'Xi sica nuu ladxidólu?',   '¿Cómo te sientes? (forma tradicional)'),
        ('zai', 'Xi sica nuu ladxidótu?',   '¿Cómo se sienten? (forma tradicional)'),
        ('zai', 'Xi modo runi'' sentirlu la?', '¿Cómo te sientes? (forma común)'),
        ('zai', 'Xi modo runi'' sentirtu la?', '¿Cómo se sienten? (forma común)'),
        ('zai', 'Cadu''yanu',               'Nos vemos (todos)'),
        ('zai', 'Binni lidxe',              'Mi familia (la gente de mi casa)'),
        ('yua', 'Dios bo''otik',            'Gracias (forma común)'),
        ('yua', 'Yuum bo''otik',            'Gracias (forma tradicional)'),
        ('yua', 'Jun',                      'Uno (al contar)'),
        ('yua', 'Bej',                      'Camino (sendero)')
       ) as x(code, correct, answer),
       ct_units u
  join ct_levels l     on l.id = u.level_id
  join ct_languages la on la.id = l.language_id
 where e.unit_id = u.id and la.code = x.code
   and e.exercise_type = 'multiple-choice'
   and jsonb_typeof(e.correct_ans::jsonb) = 'array'
   and jsonb_array_length(e.correct_ans::jsonb) = 1
   and e.correct_ans::jsonb ->> 0 = x.correct;

update ct_exercises e
   set explanation = 'Xi tal xa?: xi (qué) + tal (palabra del español) + xa (amigo, conocido)'
  from ct_units u
  join ct_levels l     on l.id = u.level_id
  join ct_languages la on la.id = l.language_id
 where e.unit_id = u.id and la.code = 'zai'
   and e.explanation like 'Xi tal xa?:%';

-- pista de «kin ______» (yo camino)
update ct_exercises e
   set placeholder = 'Yo camino'
  from ct_units u
  join ct_levels l     on l.id = u.level_id
  join ct_languages la on la.id = l.language_id
 where e.unit_id = u.id and la.code = 'yua'
   and e.placeholder = 'Camino';

commit;

-- revisión: cada forma con su aclaración (no deben repetirse traducciones en un mismo idioma)
select la.code, lower(regexp_replace(v.translation, '\s\((?!de\s)[^)]*\)', '', 'g')) as base,
       string_agg(v.word || ' → ' || v.translation, ' | ') as formas
  from ct_vocabulary v
  join ct_languages la on la.id = v.language_id
 where la.code in ('zai', 'yua')
 group by la.code, base, lower(v.translation)
having count(*) > 1;
