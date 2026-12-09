-- ============================================================
--  curso — Zapoteco del Istmo (zai, diidxazá) · nivel 1 · en pruebas (status = 'draft')
--  tlahtolcalli  [postgresql]
--
--  fuente: Tlahtolcalli_Diidxaza_Unidad_1_1.xlsx, revisado y corregido por un hablante.
--  la «unidad 1» del archivo es el nivel 1 de la app; sus 6 lecciones son las 6 unidades.
--  ejecutar después de 1.-esquema.sql y 2.-datos_generales.sql.
--
--  contenido: 1 nivel · 6 unidades · 52 palabras y frases (todas con desglose) · 36 ejercicios
--
--  formas del hablante:
--    · cuando dio dos formas se cargan las dos: la conservada (xi nuu xou') y la común (xi modo nuulu')
--    · nosotros: -nu inclusivo (cadu'yanu), -du exclusivo (cadu'yadu)
--    · xquixepe' siempre con a quién va dirigido (lii, laatu); «muchas gracias» no tiene forma directa
--    · se escribe xquixepe' sin acento en todas las frases (en la conversación venía xquíxepe')
--    · no se incluyó «tica guixi, cadu'yanu» porque quedó sin revisar en la hoja de frases
--
--  re-ejecutable y conserva el glosario:
--    borra niveles, vocabulario y datos de usuarios de 'zai' y los vuelve a cargar;
--    el idioma y ct_writing_systems se conservan (el sistema de escritura solo se crea si no existe).
-- ============================================================

begin;

-- ─────────────────────────────────────────────
--  0. limpieza (re-ejecución)
-- ─────────────────────────────────────────────
update ta_users set current_lang = null
 where current_lang = (select id from ct_languages where code = 'zai');
delete from ta_user_stats
 where language_id = (select id from ct_languages where code = 'zai');
delete from ta_study_days
 where language_id = (select id from ct_languages where code = 'zai');
delete from ta_user_achievements where language_tag = 'zai';
delete from ct_levels                                   -- en cascada: unidades, lecciones, ejercicios, progreso, historial
 where language_id = (select id from ct_languages where code = 'zai');
delete from ct_vocabulary
 where language_id = (select id from ct_languages where code = 'zai');

-- ─────────────────────────────────────────────
--  1. idioma (en pruebas: solo se ve en el front de desarrollo); si ya existe se conserva
-- ─────────────────────────────────────────────
insert into ct_languages (code, lang_name, native_name, color, flag, family, writing_system, status)
select 'zai', 'Zapoteco del Istmo', 'Diidxazá', null, '🌺', 'otomangue', 'alphabet', 'draft'
 where not exists (select 1 from ct_languages where code = 'zai');

-- ─────────────────────────────────────────────
--  2. niveles
-- ─────────────────────────────────────────────
insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 1, 'Saluda y preséntate', 'Padiuxi', null, 6, 'Ninguno - Nivel inicial', 1
from ct_languages where code = 'zai';

-- ─────────────────────────────────────────────
--  3.1 unidades — nivel 1: saluda y preséntate
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Saludos', null,
       'Saludar y preguntar cómo está la otra persona',
       'Xi nuu xou'' es la forma más conservada de decir ¿cómo estás?; xi modo nuulu'' y xi tal xa toman «modo» y «tal» del español. Galán (del español) y nuaa xneza = estoy bien. Xneza también se escribe jneza.', 1, null
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Despedidas', null,
       'Despedirse y quedar de verse',
       'Cadu''yanu: nosotros inclusivo (-nu, se pueden sumar más personas). Cadu''yadu: nosotros exclusivo (-du, un grupo cerrado). Otra vez: xtibiaje, xtitiru o xtobi.', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, '¿Cómo te llamas?', null,
       'Preguntar y decir el nombre',
       'Lá'' = nombre. Al final: -lu = tu, -be = su (de él o ella): lá''lu, lá''be. Naa (yo), lii (tú), laabe (él, ella).', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Agradecer y responder', null,
       'Dar las gracias, responder y decir sí o no',
       'Xquixepe'' siempre lleva a quién va dirigido: xquixepe'' lii (a ti), xquixepe'' laatu (a ustedes); solo xquixepe'' queda incompleto. Mucho: xtale o stale.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Cómo me siento', null,
       'Preguntar y decir cómo se siente alguien',
       'Xi sica nuu ladxidólu? = ¿cómo está tu corazón?, o sea ¿cómo te sientes? Con -tu se pregunta a varias personas. Cadi niega ser o estar: cadi nuaa xneza = no estoy bien. -be al final = él, ella: nuube, bidxágabe.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Conversación básica', null,
       'Una conversación corta entre dos personas',
       'Padiuxi viene de rugapa diuxi, «saludar en el nombre de Dios»: sirve para buenos días, buenas tardes o buenas noches.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1;

-- ─────────────────────────────────────────────
--  4. vocabulario (con desglose: pista al tocar una palabra subrayada)
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi nuu xou''?', '¿cómo estás?', 'xi nuu xou''', null, 'xi = qué, cuál; nuu = estar; xou'' = tú (de xa: amigo, conocido)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi modo nuulu''?', '¿cómo estás? (forma común)', 'xi mo-do nuu-lu''', null, 'xi modo = cómo (del español «de qué modo»); nuulu'' = estás (de nuu, estar)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi tal xa?', '¿cómo estás? (otra forma)', 'xi tal xa', null, 'xi = qué; tal = (del español); xa = amigo, conocido' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lii ya?', '¿y tú?', 'lii ya', null, 'lii = tú; ya = marca de pregunta (no es «y»)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Galán', 'bien (forma común)', 'ga-lán', null, 'galán = bien (del español)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xneza', 'bien / bueno', 'xne-za', null, 'xneza = bien, bueno (también jneza)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nuaa xneza', 'estoy bien', 'nuaa xne-za', null, 'nuaa = estoy; xneza = bien' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sicarú beda ndaalu', 'bienvenido(a) / pase', 'si-ca-rú be-da ndaa-lu', null, 'sicarú = hermoso, bueno; beda = vino, llegó; ndaalu = tu presencia (ndaa = parte; -lu = tu)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sicarú beda ndaatu', 'bienvenidos (a ustedes)', 'si-ca-rú be-da ndaa-tu', null, 'sicarú = hermoso, bueno; beda = vino, llegó; ndaatu = su presencia (ndaa = parte; -tu = ustedes)' from ct_languages where code = 'zai';

-- nivel 1 · unidad 2: despedidas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cadu''yanu', 'nos vemos', 'ca-du''-ya-nu', null, 'cadu''ya = nos vemos; -nu = nosotros (inclusivo)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cadu''yadu', 'nos vemos (solo nuestro grupo)', 'ca-du''-ya-du', null, 'cadu''ya = nos vemos; -du = nosotros (exclusivo)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Guixi', 'mañana', 'gui-xi', null, 'guixi = mañana' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtibiaje', 'otra vez', 'xti-bia-je', null, 'xtibiaje = otra vez (también xtitiru, xtobi)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tica guixi', 'hasta mañana', 'ti-ca gui-xi', null, 'tica guixi = hasta mañana' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cadu''yanu xtibiaje', 'nos vemos otra vez', 'ca-du''-ya-nu xti-bia-je', null, 'cadu''yanu = nos vemos; xtibiaje = otra vez' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cadu''yanu guixi', 'nos vemos mañana', 'ca-du''-ya-nu gui-xi', null, 'cadu''yanu = nos vemos; guixi = mañana' from ct_languages where code = 'zai';

-- nivel 1 · unidad 3: ¿cómo te llamas?
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tulálu?', '¿cómo te llamas?', 'tu-lá-lu', null, 'tu = quién; lá'' = nombre; -lu = tu' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lá''lu', 'tu nombre', 'lá''-lu', null, 'lá'' = nombre; -lu = tu' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lá''be', 'su nombre (de él o ella)', 'lá''-be', null, 'lá'' = nombre; -be = su (de él o ella)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Naa', 'yo', 'naa', null, 'naa = yo' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lii', 'tú', 'lii', null, 'lii = tú' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laabe', 'él / ella', 'laa-be', null, 'laabe = él, ella (persona)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lá''be Juan', 'él / ella se llama Juan', 'lá''-be juan', null, 'lá''be = su nombre; Juan = (nombre)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Naa lá'' ya Ana, lii ya?', 'me llamo Ana, ¿y tú?', 'naa lá'' ya a-na lii ya', null, 'naa lá'' ya = me llamo; Ana = (nombre); lii = tú; ya = marca de pregunta' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Naa lá'' ya', 'me llamo / mi nombre', 'naa lá'' ya', null, 'naa = yo; lá'' = nombre; ya = mi (1.ª persona)' from ct_languages where code = 'zai';

-- nivel 1 · unidad 4: agradecer y responder
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xquixepe'' lii', 'gracias (a ti)', 'xqui-xe-pe'' lii', null, 'xquixepe'' = gracias; lii = a ti' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Gasti naca''', 'de nada', 'gas-ti na-ca''', null, 'gasti naca'' = de nada' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ya''', 'sí', 'ya''', null, 'ya'' = sí' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Co''', 'no', 'co''', null, 'co'' = no' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtale', 'mucho', 'xta-le', null, 'xtale = mucho (también stale)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ya'', xquixepe'' lii', 'sí, gracias', 'ya'' xqui-xe-pe'' lii', null, 'ya'' = sí; xquixepe'' = gracias; lii = a ti' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nuaa xneza, xquixepe'' lii', 'estoy bien, gracias', 'nuaa xne-za xqui-xe-pe'' lii', null, 'nuaa = estoy; xneza = bien; xquixepe'' = gracias; lii = a ti' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xquixepe'' laatu', 'gracias (a ustedes)', 'xqui-xe-pe'' laa-tu', null, 'xquixepe'' = gracias; laatu = ustedes' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Co'', xquixepe'' lii', 'no, gracias', 'co'' xqui-xe-pe'' lii', null, 'co'' = no; xquixepe'' = gracias; lii = a ti' from ct_languages where code = 'zai';

-- nivel 1 · unidad 5: cómo me siento
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi sica nuu ladxidólu?', '¿cómo te sientes?', 'xi si-ca nuu la-dxi-dó-lu', null, 'xi = qué; sica = de qué manera; nuu = estar; ladxidó'' = corazón; -lu = tu' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi sica nuu ladxidótu?', '¿cómo se sienten? (a ustedes)', 'xi si-ca nuu la-dxi-dó-tu', null, 'xi = qué; sica = de qué manera; nuu = estar; ladxidó'' = corazón; -tu = ustedes' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi modo runi'' sentirlu la?', '¿cómo te sientes? (forma común)', 'xi mo-do ru-ni'' sen-tir-lu la', null, 'xi modo = cómo; runi'' = hacer; sentirlu = tu sentir (del español, con -lu); la = marca de pregunta' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi modo runi'' sentirtu la?', '¿cómo se sienten? (forma común)', 'xi mo-do ru-ni'' sen-tir-tu la', null, 'xi modo = cómo; runi'' = hacer; sentirtu = su sentir (del español, con -tu); la = marca de pregunta' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Galán rune'' sentir', 'me siento bien (literal)', 'ga-lán ru-ne'' sen-tir', null, 'galán = bien; rune'' = hago; sentir = sentir (del español)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nuaa nayeche', 'estoy contento(a)', 'nuaa na-ye-che', null, 'nuaa = estoy; nayeche = contento(a)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma'' bidxága''', 'estoy cansado(a)', 'ma'' bi-dxá-ga''', null, 'ma'' = ya; bidxága'' = cansado (la '' final = yo)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Huara''ya''', 'estoy enfermo(a)', 'hua-ra''-ya''', null, 'huará = enfermo; ya'' = mi (1.ª persona)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi modo nuube?', '¿cómo está él / ella?', 'xi mo-do nuu-be', null, 'xi modo = cómo; nuu = estar; -be = él, ella' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi nuu xabe?', '¿cómo está él / ella? (otra forma)', 'xi nuu xa-be', null, 'xi = qué; nuu = estar; xa = persona; -be = él, ella' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma'' bidxágabe', 'él / ella está cansado(a)', 'ma'' bi-dxá-ga-be', null, 'ma'' = ya; bidxága = cansado; -be = él, ella' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cadi nuaa xneza', 'me siento mal', 'ca-di nuaa xne-za', null, 'cadi = no (niega ser o estar); nuaa = estoy; xneza = bien' from ct_languages where code = 'zai';

-- nivel 1 · unidad 6: conversación básica
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Padiuxi', 'hola', 'pa-diu-xi', null, 'padiuxi = hola (de rugapa diuxi: saludar en el nombre de Dios)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nuaa xneza, lii ya?', 'estoy bien, ¿y tú?', 'nuaa xne-za lii ya', null, 'nuaa = estoy; xneza = bien; lii = tú; ya = marca de pregunta' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Galán, tulálu?', 'bien, ¿cómo te llamas?', 'ga-lán tu-lá-lu', null, 'galán = bien; tu = quién; lá'' = nombre; -lu = tu' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sicarú beda ndaalu, xi nuu xou''?', 'bienvenido(a), ¿cómo estás?', 'si-ca-rú be-da ndaa-lu xi nuu xou''', null, 'sicarú beda ndaalu = bienvenido(a); xi nuu xou'' = ¿cómo estás?' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi modo nuulu''? Galán, lii ya?', '¿cómo estás? Bien, ¿y tú? (forma común)', 'xi mo-do nuu-lu'' ga-lán lii ya', null, 'xi modo nuulu'' = ¿cómo estás?; galán = bien; lii = tú; ya = marca de pregunta' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xquixepe'' lii, cadu''yanu guixi', 'gracias, nos vemos mañana', 'xqui-xe-pe'' lii ca-du''-ya-nu gui-xi', null, 'xquixepe'' lii = gracias; cadu''yanu = nos vemos; guixi = mañana' from ct_languages where code = 'zai';

-- ─────────────────────────────────────────────
--  5. rl_unit_vocab — vocabulario por unidad
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 1
and v.word in ('Xi nuu xou''?', 'Xi modo nuulu''?', 'Xi tal xa?', 'Lii ya?', 'Galán', 'Xneza', 'Nuaa xneza', 'Sicarú beda ndaalu', 'Sicarú beda ndaatu');

-- nivel 1 · unidad 2: despedidas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 2
and v.word in ('Cadu''yanu', 'Cadu''yadu', 'Guixi', 'Xtibiaje', 'Tica guixi', 'Cadu''yanu xtibiaje', 'Cadu''yanu guixi');

-- nivel 1 · unidad 3: ¿cómo te llamas?
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 3
and v.word in ('Tulálu?', 'Lá''lu', 'Lá''be', 'Naa', 'Lii', 'Laabe', 'Lá''be Juan', 'Naa lá'' ya Ana, lii ya?', 'Naa lá'' ya');

-- nivel 1 · unidad 4: agradecer y responder
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 4
and v.word in ('Xquixepe'' lii', 'Gasti naca''', 'Ya''', 'Co''', 'Xtale', 'Ya'', xquixepe'' lii', 'Nuaa xneza, xquixepe'' lii', 'Xquixepe'' laatu', 'Co'', xquixepe'' lii');

-- nivel 1 · unidad 5: cómo me siento
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 5
and v.word in ('Xi sica nuu ladxidólu?', 'Xi sica nuu ladxidótu?', 'Xi modo runi'' sentirlu la?', 'Xi modo runi'' sentirtu la?', 'Galán rune'' sentir', 'Nuaa nayeche', 'Ma'' bidxága''', 'Huara''ya''', 'Xi modo nuube?', 'Xi nuu xabe?', 'Ma'' bidxágabe', 'Cadi nuaa xneza');

-- nivel 1 · unidad 6: conversación básica
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 6
and v.word in ('Padiuxi', 'Nuaa xneza, lii ya?', 'Galán, tulálu?', 'Sicarú beda ndaalu, xi nuu xou''?', 'Xi modo nuulu''? Galán, lii ya?', 'Xquixepe'' lii, cadu''yanu guixi');

-- ─────────────────────────────────────────────
--  6. ejercicios (6 por unidad: 4 opción múltiple + 2 completar)
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo estás?',
       '["Xi nuu xou''?"]',
       '["Xi nuu xou''?", "Lii ya?", "Xi modo nuube?", "Tulálu?"]',
       'citlali',
       'Xi nuu xou''?: xi (qué, cuál) + nuu (estar) + xou'' (tú (de xa: amigo, conocido))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo estás? (forma común)',
       '["Xi modo nuulu''?"]',
       '["Xi modo nuulu''?", "Naa lá'' ya Ana, lii ya?", "Xi modo runi'' sentirlu la?", "Tulálu?"]',
       'coltzin',
       'Xi modo nuulu''?: xi modo (cómo (del español «de qué modo»)) + nuulu'' (estás (de nuu, estar))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo estás? (otra forma)',
       '["Xi tal xa?"]',
       '["Tulálu?", "Naa lá'' ya Ana, lii ya?", "Xi modo runi'' sentirtu la?", "Xi tal xa?"]',
       'neza',
       'Xi tal xa?: xi (qué) + tal ((del español)) + xa (amigo, conocido)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Y tú?',
       '["Lii ya?"]',
       '["Xi tal xa?", "Sicarú beda ndaalu, xi nuu xou''?", "Naa lá'' ya Ana, lii ya?", "Lii ya?"]',
       'tonatiuh',
       'Lii ya?: lii (tú) + ya (marca de pregunta (no es «y»))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Sicarú beda ______',
       '["ndaalu", "Sicarú beda ndaalu"]',
       null,
       'xochitl',
       'ndaalu = tu presencia (ndaa = parte',
       20, 'medium',
       'Bienvenido(a)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Sicarú beda ______',
       '["ndaatu", "Sicarú beda ndaatu"]',
       null,
       'aquetzalli',
       'ndaatu = su presencia (ndaa = parte',
       20, 'medium',
       'Bienvenidos (a ustedes)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 1;

-- nivel 1 · unidad 2: despedidas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nos vemos',
       '["Cadu''yanu"]',
       '["Nuaa xneza", "Co''", "Ma'' bidxágabe", "Cadu''yanu"]',
       'yohualli',
       'Cadu''yanu: cadu''ya (nos vemos) + -nu (nosotros (inclusivo))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nos vemos (solo nuestro grupo)',
       '["Cadu''yadu"]',
       '["Sicarú beda ndaalu", "Ma'' bidxága''", "Cadu''yadu", "Gasti naca''"]',
       'citlali',
       'Cadu''yadu: cadu''ya (nos vemos) + -du (nosotros (exclusivo))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mañana',
       '["Guixi"]',
       '["Guixi", "Lá''be Juan", "Naa lá'' ya", "Laabe"]',
       'coltzin',
       'Guixi significa mañana',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Otra vez',
       '["Xtibiaje"]',
       '["Sicarú beda ndaatu", "Xtibiaje", "Padiuxi", "Xquixepe'' lii, cadu''yanu guixi"]',
       'neza',
       'Xtibiaje significa otra vez',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cadu''yanu ______',
       '["xtibiaje", "Cadu''yanu xtibiaje"]',
       null,
       'tonatiuh',
       'xtibiaje = otra vez',
       20, 'medium',
       'Nos vemos otra vez'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cadu''yanu ______',
       '["guixi", "Cadu''yanu guixi"]',
       null,
       'xochitl',
       'guixi = mañana',
       20, 'medium',
       'Nos vemos mañana'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 2;

-- nivel 1 · unidad 3: ¿cómo te llamas?
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo te llamas?',
       '["Tulálu?"]',
       '["Xi modo runi'' sentirtu la?", "Galán, tulálu?", "Tulálu?", "Naa lá'' ya Ana, lii ya?"]',
       'aquetzalli',
       'Tulálu?: tu (quién) + lá'' (nombre) + -lu (tu)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tu nombre',
       '["Lá''lu"]',
       '["Lá''lu", "Cadi nuaa xneza", "Sicarú beda ndaalu", "Gasti naca''"]',
       'yohualli',
       'Lá''lu: lá'' (nombre) + -lu (tu)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Su nombre (de él o ella)',
       '["Lá''be"]',
       '["Xquixepe'' laatu", "Nuaa nayeche", "Lá''be", "Xneza"]',
       'citlali',
       'Lá''be: lá'' (nombre) + -be (su (de él o ella))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo',
       '["Naa"]',
       '["Cadu''yanu", "Huara''ya''", "Naa", "Lá''be Juan"]',
       'coltzin',
       'Naa significa yo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Naa lá'' ya Ana, lii ______?',
       '["ya", "Naa lá'' ya Ana, lii ya?", "Naa lá'' ya Ana, lii ya"]',
       null,
       'neza',
       'ya = marca de pregunta',
       20, 'medium',
       'Me llamo Ana, ¿y tú?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Naa lá'' ______',
       '["ya", "Naa lá'' ya"]',
       null,
       'tonatiuh',
       'ya = mi (1.ª persona)',
       20, 'medium',
       'Me llamo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 3;

-- nivel 1 · unidad 4: agradecer y responder
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Gracias (a ti)',
       '["Xquixepe'' lii"]',
       '["Xquixepe'' lii", "Guixi", "Sicarú beda ndaatu", "Laabe"]',
       'xochitl',
       'Xquixepe'' lii: xquixepe'' (gracias) + lii (a ti)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'De nada',
       '["Gasti naca''"]',
       '["Padiuxi", "Xquixepe'' laatu", "Gasti naca''", "Nuaa nayeche"]',
       'aquetzalli',
       'Gasti naca'' significa de nada',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Sí',
       '["Ya''"]',
       '["Xquixepe'' lii", "Cadu''yadu", "Ya''", "Cadu''yanu guixi"]',
       'yohualli',
       'Ya'' significa sí',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No',
       '["Co''"]',
       '["Huara''ya''", "Xquixepe'' lii", "Ma'' bidxága''", "Co''"]',
       'citlali',
       'Co'' significa no',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Xquixepe'' ______',
       '["laatu", "Xquixepe'' laatu"]',
       null,
       'coltzin',
       'laatu = ustedes',
       20, 'medium',
       'Gracias (a ustedes)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Co'', xquixepe'' ______',
       '["lii", "Co'', xquixepe'' lii"]',
       null,
       'neza',
       'lii = a ti',
       20, 'medium',
       'No, gracias'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 4;

-- nivel 1 · unidad 5: cómo me siento
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo te sientes?',
       '["Xi sica nuu ladxidólu?"]',
       '["Xi sica nuu ladxidólu?", "Naa lá'' ya Ana, lii ya?", "Xi sica nuu ladxidótu?", "Nuaa xneza, lii ya?"]',
       'tonatiuh',
       'Xi sica nuu ladxidólu?: xi (qué) + sica (de qué manera) + nuu (estar) + ladxidó'' (corazón) + -lu (tu)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo se sienten? (a ustedes)',
       '["Xi sica nuu ladxidótu?"]',
       '["Xi modo nuulu''?", "Sicarú beda ndaalu, xi nuu xou''?", "Xi modo runi'' sentirlu la?", "Xi sica nuu ladxidótu?"]',
       'xochitl',
       'Xi sica nuu ladxidótu?: xi (qué) + sica (de qué manera) + nuu (estar) + ladxidó'' (corazón) + -tu (ustedes)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo te sientes? (forma común)',
       '["Xi modo runi'' sentirlu la?"]',
       '["Xi modo runi'' sentirlu la?", "Tulálu?", "Xi modo nuulu''? Galán, lii ya?", "Xi nuu xou''?"]',
       'aquetzalli',
       'Xi modo runi'' sentirlu la?: xi modo (cómo) + runi'' (hacer) + sentirlu (tu sentir (del español, con -lu)) + la (marca de pregunta)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo se sienten? (forma común)',
       '["Xi modo runi'' sentirtu la?"]',
       '["Xi sica nuu ladxidólu?", "Nuaa xneza, lii ya?", "Naa lá'' ya Ana, lii ya?", "Xi modo runi'' sentirtu la?"]',
       'yohualli',
       'Xi modo runi'' sentirtu la?: xi modo (cómo) + runi'' (hacer) + sentirtu (su sentir (del español, con -tu)) + la (marca de pregunta)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ma'' ______',
       '["bidxágabe", "Ma'' bidxágabe"]',
       null,
       'citlali',
       'Ma'' bidxágabe: ma'' (ya) + bidxága (cansado) + -be (él, ella)',
       20, 'medium',
       'Él'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cadi nuaa ______',
       '["xneza", "Cadi nuaa xneza"]',
       null,
       'coltzin',
       'xneza = bien',
       20, 'medium',
       'Me siento mal'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 5;

-- nivel 1 · unidad 6: conversación básica
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hola',
       '["Padiuxi"]',
       '["Lá''be Juan", "Xtale", "Padiuxi", "Galán rune'' sentir"]',
       'neza',
       'Padiuxi significa hola',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy bien, ¿y tú?',
       '["Nuaa xneza, lii ya?"]',
       '["Xi sica nuu ladxidótu?", "Nuaa xneza, lii ya?", "Xi nuu xabe?", "Tulálu?"]',
       'tonatiuh',
       'Nuaa xneza, lii ya?: nuaa (estoy) + xneza (bien) + lii (tú) + ya (marca de pregunta)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bien, ¿cómo te llamas?',
       '["Galán, tulálu?"]',
       '["Lii ya?", "Xi modo runi'' sentirlu la?", "Galán, tulálu?", "Sicarú beda ndaalu, xi nuu xou''?"]',
       'xochitl',
       'Galán, tulálu?: galán (bien) + tu (quién) + lá'' (nombre) + -lu (tu)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bienvenido(a), ¿cómo estás?',
       '["Sicarú beda ndaalu, xi nuu xou''?"]',
       '["Xi nuu xou''?", "Tulálu?", "Sicarú beda ndaalu, xi nuu xou''?", "Xi nuu xabe?"]',
       'aquetzalli',
       'Sicarú beda ndaalu, xi nuu xou''?: sicarú beda ndaalu (bienvenido(a)) + xi nuu xou'' (¿cómo estás?)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Xi modo nuulu''? Galán, lii ______?',
       '["ya", "Xi modo nuulu''? Galán, lii ya?", "Xi modo nuulu''? Galán, lii ya"]',
       null,
       'yohualli',
       'ya = marca de pregunta',
       20, 'medium',
       '¿Cómo estás? Bien, ¿y tú? (forma común)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Xquixepe'' lii, cadu''yanu ______',
       '["guixi", "Xquixepe'' lii, cadu''yanu guixi"]',
       null,
       'citlali',
       'guixi = mañana',
       20, 'medium',
       'Gracias, nos vemos mañana'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 6;

-- ─────────────────────────────────────────────
--  7. sistema de escritura (glosario): solo si aún no existe
-- ─────────────────────────────────────────────
insert into ct_writing_systems (language_id, system_type, system_name, description, characters, notes)
select id, 'alphabet', 'alfabeto popular zapoteco',
       'Alfabeto popular del zapoteco del Istmo. Variante base: Juchitán. Borrador de prueba, pendiente de validar con hablantes.',
       '[
    {
        "type": "vowel",
        "letter": "a",
        "pronunciation": "a",
        "syllables": {
            "a": "a",
            "e": null,
            "i": null,
            "o": null,
            "u": null
        },
        "example": "Nisa"
    },
    {
        "type": "vowel",
        "letter": "e",
        "pronunciation": "e",
        "syllables": {
            "a": null,
            "e": "e",
            "i": null,
            "o": null,
            "u": null
        },
        "example": "Gueta"
    },
    {
        "type": "vowel",
        "letter": "i",
        "pronunciation": "i",
        "syllables": {
            "a": null,
            "e": null,
            "i": "i",
            "o": null,
            "u": null
        },
        "example": "Lii"
    },
    {
        "type": "vowel",
        "letter": "o",
        "pronunciation": "o",
        "syllables": {
            "a": null,
            "e": null,
            "i": null,
            "o": "o",
            "u": null
        },
        "example": "Tobi"
    },
    {
        "type": "vowel",
        "letter": "u",
        "pronunciation": "u",
        "syllables": {
            "a": null,
            "e": null,
            "i": null,
            "o": null,
            "u": "u"
        },
        "example": "Chupa"
    },
    {
        "type": "longVowel",
        "letter": "aa",
        "pronunciation": "a larga o cortada",
        "syllables": {
            "a": "aa (a larga o cortada)"
        },
        "example": "Naa"
    },
    {
        "type": "longVowel",
        "letter": "ee",
        "pronunciation": "e larga o cortada",
        "syllables": {
            "e": "ee (e larga o cortada)"
        },
        "example": "Beeu"
    },
    {
        "type": "longVowel",
        "letter": "ii",
        "pronunciation": "i larga o cortada",
        "syllables": {
            "i": "ii (i larga o cortada)"
        },
        "example": "Diidxa''"
    },
    {
        "type": "longVowel",
        "letter": "oo",
        "pronunciation": "o larga o cortada",
        "syllables": {
            "o": "oo (o larga o cortada)"
        },
        "example": "Yoo"
    },
    {
        "type": "longVowel",
        "letter": "uu",
        "pronunciation": "u larga o cortada",
        "syllables": {
            "u": "uu (u larga o cortada)"
        },
        "example": "Nuu"
    },
    {
        "type": "consonant",
        "letter": "b",
        "pronunciation": "b",
        "syllables": {
            "a": "ba",
            "e": "be",
            "i": "bi",
            "o": "bo",
            "u": "bu"
        },
        "example": "Beeu"
    },
    {
        "type": "consonant",
        "letter": "ch",
        "pronunciation": "ch",
        "syllables": {
            "a": "cha",
            "e": "che",
            "i": "chi",
            "o": "cho",
            "u": "chu"
        },
        "example": "Chupa"
    },
    {
        "type": "consonant",
        "letter": "d",
        "pronunciation": "d",
        "syllables": {
            "a": "da",
            "e": "de",
            "i": "di",
            "o": "do",
            "u": "du"
        },
        "example": "Diidxa''"
    },
    {
        "type": "consonant",
        "letter": "dx",
        "pronunciation": "dy",
        "syllables": {
            "a": "dxa",
            "e": "dxe",
            "i": "dxi",
            "o": "dxo",
            "u": "dxu"
        },
        "example": "Gubidxa"
    },
    {
        "type": "consonant",
        "letter": "g",
        "pronunciation": "g",
        "syllables": {
            "a": "ga",
            "e": "ge",
            "i": "gi",
            "o": "go",
            "u": "gu"
        },
        "example": "Gueta"
    },
    {
        "type": "consonant",
        "letter": "l",
        "pronunciation": "l",
        "syllables": {
            "a": "la",
            "e": "le",
            "i": "li",
            "o": "lo",
            "u": "lu"
        },
        "example": "Laabe"
    },
    {
        "type": "consonant",
        "letter": "m",
        "pronunciation": "m",
        "syllables": {
            "a": "ma",
            "e": "me",
            "i": "mi",
            "o": "mo",
            "u": "mu"
        },
        "example": "Modo"
    },
    {
        "type": "consonant",
        "letter": "n",
        "pronunciation": "n",
        "syllables": {
            "a": "na",
            "e": "ne",
            "i": "ni",
            "o": "no",
            "u": "nu"
        },
        "example": "Nisa"
    },
    {
        "type": "consonant",
        "letter": "ñ",
        "pronunciation": "ñ",
        "syllables": {
            "a": "ña",
            "e": "ñe",
            "i": "ñi",
            "o": "ño",
            "u": "ñu"
        },
        "example": "Jñaa"
    },
    {
        "type": "consonant",
        "letter": "p",
        "pronunciation": "p",
        "syllables": {
            "a": "pa",
            "e": "pe",
            "i": "pi",
            "o": "po",
            "u": "pu"
        },
        "example": "Padiuxi"
    },
    {
        "type": "consonant",
        "letter": "t",
        "pronunciation": "t",
        "syllables": {
            "a": "ta",
            "e": "te",
            "i": "ti",
            "o": "to",
            "u": "tu"
        },
        "example": "Tapa"
    },
    {
        "type": "consonant",
        "letter": "x",
        "pronunciation": "sh",
        "syllables": {
            "a": "xa",
            "e": "xe",
            "i": "xi",
            "o": "xo",
            "u": "xu"
        },
        "example": "Xiiñi''"
    },
    {
        "type": "consonant",
        "letter": "xh",
        "pronunciation": "sh suave",
        "syllables": {
            "a": "xha",
            "e": "xhe",
            "i": "xhi",
            "o": "xho",
            "u": "xhu"
        },
        "example": "Bixhoze"
    },
    {
        "type": "consonant",
        "letter": "y",
        "pronunciation": "y",
        "syllables": {
            "a": "ya",
            "e": "ye",
            "i": "yi",
            "o": "yo",
            "u": "yu"
        },
        "example": "Yoo"
    },
    {
        "type": "consonant",
        "letter": "z",
        "pronunciation": "s",
        "syllables": {
            "a": "za",
            "e": "ze",
            "i": "zi",
            "o": "zo",
            "u": "zu"
        },
        "example": "Binnizá"
    }
]',
       '["Vocal doble = vocal larga o cortada: diidxa'', yoo, beeu", "La comilla sola es el corte glotal: guie'', xuba''", "xh suena como sh suave (bixhoze); x como sh fuerte (xiiñi'')", "dx suena parecido a la j del inglés (diidxa'', gubidxa)", "El acento marca el tono alto donde hace falta distinguir palabras (xquíxe)"]'
from ct_languages where code = 'zai'
  and not exists (select 1 from ct_writing_systems w where w.language_id = ct_languages.id);

-- ─────────────────────────────────────────────
--  8. ta_user_progress — unidad 1 desbloqueada para el usuario demo
-- ─────────────────────────────────────────────
insert into ta_user_progress (user_id, unit_id, completed, is_current, is_locked)
select usr.id, u.id, 0, 1, 0
from ta_users usr
cross join (
    select u.id from ct_units u
    join ct_levels l on u.level_id = l.id
    join ct_languages la on l.language_id = la.id
    where la.code = 'zai' and l.level_num = 1 and u.unit_num = 1
) u
where usr.username = 'tetecuhtli';

-- ─────────────────────────────────────────────
--  9. ta_user_stats — registro inicial para el usuario demo
-- ─────────────────────────────────────────────
insert into ta_user_stats (user_id, language_id, words_learned, lessons_done, perfect_less, days_studied, best_streak, total_mins)
select usr.id, la.id, 0, 0, 0, 0, 0, 0
from ta_users usr
cross join ct_languages la
where usr.username = 'tetecuhtli' and la.code = 'zai';

commit;

-- ─────────────────────────────────────────────
--  verificación
--  esperado: ct_levels 1 · ct_units 6 · ct_vocabulary 52 · ct_exercises 36 · desglose 52 · status 1 (draft)
-- ─────────────────────────────────────────────
select 'ct_levels' as tabla, count(1) as registros from ct_levels where language_id = (select id from ct_languages where code = 'zai')
union all
select 'ct_units', count(1) from ct_units where level_id in (select id from ct_levels where language_id = (select id from ct_languages where code = 'zai'))
union all
select 'ct_vocabulary', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'zai')
union all
select 'ct_exercises', count(1) from ct_exercises where unit_id in (select u.id from ct_units u join ct_levels l on u.level_id = l.id where l.language_id = (select id from ct_languages where code = 'zai'))
union all
select 'desglose', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'zai') and breakdown is not null
union all
select 'status', case when status = 'draft' then 1 else 0 end from ct_languages where code = 'zai';
