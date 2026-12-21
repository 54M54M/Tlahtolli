-- ============================================================
--  curso — Zapoteco del Istmo (zai, diidxazá) · niveles 1 y 2 · en pruebas (status = 'draft')
--  tlahtolcalli  [postgresql]
--
--  fuente: Tlahtolcalli_Diidxaza_Unidad_1_1.xlsx y Tlahtolcalli_Diidxaza_Unidad_2.xlsx, revisados y corregidos
--  por un hablante. la «unidad n» de cada archivo es el nivel n de la app; sus 6 lecciones son las 6 unidades.
--  ejecutar después de 1.-esquema.sql y 2.-datos_generales.sql.
--
--  contenido: 2 niveles · 12 unidades · 146 palabras y frases (todas con desglose) · 72 ejercicios
--    nivel 1 · saluda y preséntate: 52 palabras y frases · 36 ejercicios
--    nivel 2 · tu familia: 94 palabras y frases · 36 ejercicios
--
--  formas del hablante:
--    · cuando dio dos formas se cargan las dos: la conservada (xi nuu xou') y la común (xi modo nuulu')
--    · cada forma lleva su aclaración (forma tradicional, forma común, forma con «tal»…) para no confundir
--    · nosotros: -nu inclusivo (cadu'yanu), -du exclusivo (cadu'yadu)
--    · xquixepe' siempre con a quién va dirigido (lii, laatu); «muchas gracias» no tiene forma directa
--    · se escribe xquixepe' sin acento en todas las frases (en la conversación venía xquíxepe')
--    · no se incluyó «tica guixi, cadu'yanu» porque quedó sin revisar en la hoja de frases
--    nivel 2:
--    · solo frases que el hablante dio o marcó como correctas; las que corrigió van con su corrección
--      (ñee nuutu xneza la?, badunguiiu nga ti binnidxiiña', bixhoze' nga ti binni runi dxiiña')
--    · hermanos según quién habla: biché (entre hombres), benda' (entre mujeres), bizana' (sexo opuesto)
--    · abuelos: se cargan la forma original (bixhozebida', jñaabida') y los préstamos (tata, nana, xhahuelo, xhahuela)
--    · dentro de una frase, jñaa' y bixhoze' van en minúscula (en el archivo venían con mayúscula)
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
select id, 'Xi nuu xou''?', '¿cómo estás? (forma tradicional)', 'xi nuu xou''', null, 'xi = qué, cuál; nuu = estar; xou'' = tú (de xa: amigo, conocido)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi modo nuulu''?', '¿cómo estás? (forma común)', 'xi mo-do nuu-lu''', null, 'xi modo = cómo (del español «de qué modo»); nuulu'' = estás (de nuu, estar)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi tal xa?', '¿cómo estás? (forma con «tal»)', 'xi tal xa', null, 'xi = qué; tal = palabra del español; xa = amigo, conocido' from ct_languages where code = 'zai';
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
select id, 'Cadu''yanu', 'nos vemos (todos)', 'ca-du''-ya-nu', null, 'cadu''ya = nos vemos; -nu = nosotros (inclusivo)' from ct_languages where code = 'zai';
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
select id, 'Xi sica nuu ladxidólu?', '¿cómo te sientes? (forma tradicional)', 'xi si-ca nuu la-dxi-dó-lu', null, 'xi = qué; sica = de qué manera; nuu = estar; ladxidó'' = corazón; -lu = tu' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi sica nuu ladxidótu?', '¿cómo se sienten? (forma tradicional)', 'xi si-ca nuu la-dxi-dó-tu', null, 'xi = qué; sica = de qué manera; nuu = estar; ladxidó'' = corazón; -tu = ustedes' from ct_languages where code = 'zai';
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
select id, 'Xi modo nuube?', '¿cómo está él / ella? (forma común)', 'xi mo-do nuu-be', null, 'xi modo = cómo; nuu = estar; -be = él, ella' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi nuu xabe?', '¿cómo está él / ella? (forma tradicional)', 'xi nuu xa-be', null, 'xi = qué; nuu = estar; xa = persona; -be = él, ella' from ct_languages where code = 'zai';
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
       '¿Cómo estás? (forma tradicional)',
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
       '¿Cómo estás? (forma con «tal»)',
       '["Xi tal xa?"]',
       '["Tulálu?", "Naa lá'' ya Ana, lii ya?", "Xi modo runi'' sentirtu la?", "Xi tal xa?"]',
       'neza',
       'Xi tal xa?: xi (qué) + tal (palabra del español) + xa (amigo, conocido)',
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
       'ndaalu = tu presencia (ndaa = parte; -lu = tu)',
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
       'ndaatu = su presencia (ndaa = parte; -tu = ustedes)',
       20, 'medium',
       'Bienvenidos (a ustedes)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 1;

-- nivel 1 · unidad 2: despedidas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nos vemos (todos)',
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
       '¿Cómo te sientes? (forma tradicional)',
       '["Xi sica nuu ladxidólu?"]',
       '["Xi sica nuu ladxidólu?", "Naa lá'' ya Ana, lii ya?", "Xi sica nuu ladxidótu?", "Nuaa xneza, lii ya?"]',
       'tonatiuh',
       'Xi sica nuu ladxidólu?: xi (qué) + sica (de qué manera) + nuu (estar) + ladxidó'' (corazón) + -lu (tu)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo se sienten? (forma tradicional)',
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
       'Él / ella está cansado(a)'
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

-- ═════════════════════════════════════════════
--  nivel 2 · tu familia (binni lidxe)
--  fuente: Tlahtolcalli_Diidxaza_Unidad_2.xlsx, llenado por el hablante; frases combinadas solo las que marcó
--  como correctas en «Frases para revisar» o con la corrección que él escribió.
-- ═════════════════════════════════════════════
insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 2, 'Tu familia', 'Binni lidxe', null, 6, 'Completar Nivel 1', 0
from ct_languages where code = 'zai';

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Nosotros y ellos', null,
       'Conocer los pronombres en plural y usarlos en frases cortas',
       'Laanu: nosotros que te incluye (-nu). Laadu: nosotros sin ti (-du). Laatu: ustedes (-tu). Laacabe: ellos, ellas (personas); se acorta a -cabe al final del verbo: ma'' bidxágacabe. En preguntas cortas sin otra palabra de pregunta va ñee al inicio: ñee nuutu xneza la?', 0, 'Completar Nivel 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'La familia', null,
       'Nombrar a los miembros de la familia',
       'Con mi (1.ª persona) la última vocal cambia: jñaa > jñaa'', bixhoze > bixhoze'', xhiiñi > xhiiñe. Casa es yoo, pero «la casa de» es lidxi y «mi casa» lidxe. Ca al inicio hace plural. Ndi'' = este, esta; nga = es. Tu papá: bixhozelu o bixhozo.', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Cómo es mi familia', null,
       'Describir a la familia con palabras sencillas',
       'X nga Y = X es Y, para lo que se es desde siempre: jñaa'' nga sicarú. Para un oficio se dice nga ti binni runi dxiiña'' (es una persona que trabaja). Huiini'' empequeñece con cariño (jñaa'' huiini'' = mamita); nahuiini'' describe (chaparro). Nacha''hui'' = buena persona; xneza = bien, correcto.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Hermanos y amigos', null,
       'Hablar de hermanos, hermanas y amigos',
       'Cambia según quién habla: entre hombres biché (mi hermano, mi amigo), entre mujeres benda'' (mi hermana, mi amiga), y del sexo opuesto bizana''. Xhuncu es el más joven de la familia, también de cariño. Xhamigo/xhamiga vienen del español; con mi: xhamigua'', xhamiga''.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Los abuelos', null,
       'Hablar de los abuelos y de las personas mayores con respeto',
       'Bixhozebida'' y jñaabida'' son las formas originales (bida = anciano); tata y nana vienen del náhuatl, xhahuelo y xhahuela del español. Ta y Na son la forma educada para un señor o una señora. Binnigola = persona mayor; a los consejos de los mayores se les llama diidxagola.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Mi familia completa', null,
       'Una conversación corta sobre la familia',
       'Napa'' = tengo; qui gapa'' = no tengo (al negar, napa cambia a gapa). Ca = plural: ca xhiiñe = mis hijos. Ne = y, con. Nabeza'' = vivo (de residencia). Al preguntar a un hombre se dice bichilu; a una mujer, bendálu. Tu mamá: jñou'' o jñaalu.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2;

-- nivel 2 · unidad 1: nosotros y ellos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laanu', 'nosotros (te incluye)', 'laa-nu', null, 'laa = base del pronombre; -nu = nosotros inclusivo: te incluye a ti' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laadu', 'nosotros (sin ti)', 'laa-du', null, 'laa = base del pronombre; -du = nosotros exclusivo: solo nuestro grupo' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laatu', 'ustedes', 'laa-tu', null, 'laa = base del pronombre; -tu = ustedes' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laacabe', 'ellos / ellas', 'laa-ca-be', null, 'laacabe = ellos, ellas (personas); al final del verbo se acorta a -cabe' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nuunu xneza', 'nosotros (contigo) estamos bien', 'nuu-nu xne-za', null, 'nuu = estar; -nu = nosotros (te incluye); xneza = bien' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nuudu xneza', 'nosotros (sin ti) estamos bien', 'nuu-du xne-za', null, 'nuu = estar; -du = nosotros (sin ti); xneza = bien' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nuutu nayeche', 'ustedes están contentos(as)', 'nuu-tu na-ye-che', null, 'nuu = estar; -tu = ustedes; nayeche = contento' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nuucabe nayeche', 'ellos / ellas están contentos(as)', 'nuu-ca-be na-ye-che', null, 'nuu = estar; -cabe = ellos, ellas; nayeche = contento' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma'' bidxágacabe', 'ellos / ellas están cansados(as)', 'ma'' bi-dxá-ga-ca-be', null, 'ma'' = ya; bidxága = cansado; -cabe = ellos, ellas (de laacabe)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma'' bidxágadu', 'nosotros (sin ti) ya estamos cansados', 'ma'' bi-dxá-ga-du', null, 'ma'' = ya; bidxága = cansado; -du = nosotros (sin ti)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ñee nuutu xneza la?', '¿ustedes están bien?', 'ñee nuu-tu xne-za la', null, 'ñee = marca de pregunta al inicio; nuu = estar; -tu = ustedes; xneza = bien; la = marca de pregunta' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xquixepe'' laatu, cadu''yanu guixi', 'gracias a ustedes, nos vemos mañana', 'xqui-xe-pe'' laa-tu ca-du''-ya-nu gui-xi', null, 'xquixepe'' laatu = gracias a ustedes; cadu''yanu = nos vemos (-nu, te incluye); guixi = mañana' from ct_languages where code = 'zai';

-- nivel 2 · unidad 2: la familia
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jñaa''', 'mi mamá', 'jñaa''', null, 'jñaa = mamá; con mi la vocal se corta: jñaa''. La j antes de consonante suena nasal' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Bixhoze''', 'mi papá', 'bi-xho-ze''', null, 'bixhoze = papá; con mi la última vocal se corta: bixhoze''' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xhiiñe', 'mi hijo / mi hija', 'xhii-ñe', null, 'xhiiñi = hijo, hija; con mi la i final cambia a e: xhiiñe' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lidxe', 'mi casa', 'li-dxe', null, 'yoo = casa; lidxi = la casa de...; con mi: lidxe' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Binni lidxe', 'mi familia (la gente de mi casa)', 'bi-nni li-dxe', null, 'binni = persona, gente; lidxe = mi casa' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ca lisaa''', 'mi familia (mis parientes)', 'ca li-saa''', null, 'ca = plural; lisaa = pariente, miembro de la familia; con mi: lisaa''' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndi''', 'este / esta (cerca)', 'ndi''', null, 'ndi'' = esto, esta (muy cerca); se usa más con objetos que con personas' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndi'' nga jñaa''', 'esta es mi mamá', 'ndi'' nga jñaa''', null, 'ndi'' = esta; nga = es; jñaa'' = mi mamá' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndi'' nga bixhoze''', 'este es mi papá', 'ndi'' nga bi-xho-ze''', null, 'ndi'' = este; nga = es; bixhoze'' = mi papá' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndi'' nga lidxe', 'esta es mi casa', 'ndi'' nga li-dxe', null, 'ndi'' = esta; nga = es; lidxe = mi casa' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndi'' nga binni lidxe', 'esta es mi familia', 'ndi'' nga bi-nni li-dxe', null, 'ndi'' = esta; nga = es; binni lidxe = mi familia' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndi'' nga xhiiñe', 'este es mi hijo', 'ndi'' nga xhii-ñe', null, 'ndi'' = este; nga = es; xhiiñe = mi hijo' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jñaa'' ne bixhoze''', 'mi mamá y mi papá', 'jñaa'' ne bi-xho-ze''', null, 'jñaa'' = mi mamá; ne = y; bixhoze'' = mi papá' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tulá bixhozelu?', '¿cómo se llama tu papá?', 'tu-lá bi-xho-ze-lu', null, 'tu = quién; lá = nombre; bixhozelu = tu papá (-lu = tu; también bixhozo)' from ct_languages where code = 'zai';

-- nivel 2 · unidad 3: cómo es mi familia
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Naroba', 'grande', 'na-ro-ba', null, 'naroba = grande' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Huiini''', 'pequeño(a) (con cariño)', 'huii-ni''', null, 'huiini'' = pequeño; empequeñece con cariño: biché huiini'' = hermanito' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nahuiini''', 'pequeño(a), chaparro(a)', 'na-huii-ni''', null, 'nahuiini'' = pequeño, chaparro (describe a alguien o algo)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nasoo', 'alto(a)', 'na-soo', null, 'nasoo = alto' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sicarú', 'bonito(a)', 'si-ca-rú', null, 'sicarú = bonito, hermoso' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nacha''hui''', 'bueno(a) (persona)', 'na-cha''-hui''', null, 'nacha''hui'' = buena persona: bondadosa, amable, noble' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nadipa''', 'fuerte', 'na-di-pa''', null, 'nadipa'' = fuerte' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nandxo''', 'poderoso(a), fuerte', 'na-ndxo''', null, 'nandxo'' = poderoso; en algunos pueblos, como Unión Hidalgo, también fuerte' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Binnidxiiña''', 'trabajador(a)', 'bi-nni-dxii-ña''', null, 'binni = persona, gente; dxiiña'' = trabajo, oficio' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jñaa'' nga nacha''hui''', 'mi mamá es buena', 'jñaa'' nga na-cha''-hui''', null, 'jñaa'' = mi mamá; nga = es; nacha''hui'' = buena persona' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Bixhoze'' nga nadipa''', 'mi papá es fuerte', 'bi-xho-ze'' nga na-di-pa''', null, 'bixhoze'' = mi papá; nga = es; nadipa'' = fuerte' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lidxe nga naroba', 'mi casa es grande', 'li-dxe nga na-ro-ba', null, 'lidxe = mi casa; nga = es; naroba = grande' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lidxe nga nahuiini''', 'mi casa es pequeña', 'li-dxe nga na-huii-ni''', null, 'lidxe = mi casa; nga = es; nahuiini'' = pequeña' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xhiiñe nga nasoo', 'mi hijo es alto', 'xhii-ñe nga na-soo', null, 'xhiiñe = mi hijo; nga = es; nasoo = alto' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jñaa'' nga sicarú', 'mi mamá es bonita', 'jñaa'' nga si-ca-rú', null, 'jñaa'' = mi mamá; nga = es; sicarú = bonita' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Binni lidxe nga naroba', 'mi familia es grande', 'bi-nni li-dxe nga na-ro-ba', null, 'binni lidxe = mi familia; nga = es; naroba = grande' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Bixhoze'' nga ti binni runi dxiiña''', 'mi papá es trabajador', 'bi-xho-ze'' nga ti bi-nni ru-ni dxii-ña''', null, 'bixhoze'' = mi papá; nga = es; ti binni = una persona; runi = hace; dxiiña'' = trabajo' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jñaa'' huiini''', 'mi mamita', 'jñaa'' huii-ni''', null, 'jñaa'' = mi mamá; huiini'' = pequeña (de cariño)' from ct_languages where code = 'zai';

-- nivel 2 · unidad 4: hermanos y amigos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Biché', 'mi hermano / mi amigo (entre hombres)', 'bi-ché', null, 'bichi = hermano, amigo (entre hombres); con mi: biché' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Benda''', 'mi hermana / mi amiga (entre mujeres)', 'be-nda''', null, 'benda'' = hermana, amiga (entre mujeres)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Bizana''', 'mi hermano(a) (del sexo opuesto)', 'bi-za-na''', null, 'bizana = hermano o hermana del sexo opuesto; con mi: bizana''' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Biché naroba', 'mi hermano mayor (lo dice un hombre)', 'bi-ché na-ro-ba', null, 'biché = mi hermano (entre hombres); naroba = grande' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Biché huiini''', 'mi hermano menor (lo dice un hombre)', 'bi-ché huii-ni''', null, 'biché = mi hermano (entre hombres); huiini'' = pequeño' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xhuncu', 'el más joven de la familia', 'xhu-ncu', null, 'xhuncu = el miembro más joven de la familia; también es de cariño (xhunco, xhunca)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xhamigua''', 'mi amigo', 'xha-mi-gua''', null, 'xhamigo = amigo (del español); con mi, la o final cambia a ua'': xhamigua''' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xhamiga''', 'mi amiga', 'xha-mi-ga''', null, 'xhamiga = amiga (del español); con mi: xhamiga''' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Badunguiiu', 'muchacho, joven', 'ba-du-nguiiu', null, 'ba''du = niño, niña; nguiiu = hombre' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Badudxapa', 'muchacha, joven', 'ba-du-dxa-pa', null, 'badudxapa = muchacha, joven' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndi'' nga xhamigua''', 'este es mi amigo', 'ndi'' nga xha-mi-gua''', null, 'ndi'' = este; nga = es; xhamigua'' = mi amigo' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndi'' nga biché', 'este es mi hermano (lo dice un hombre)', 'ndi'' nga bi-ché', null, 'ndi'' = este; nga = es; biché = mi hermano (entre hombres)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laabe nga benda''', 'ella es mi hermana o mi amiga (lo dice una mujer)', 'laa-be nga be-nda''', null, 'laabe = él, ella; nga = es; benda'' = mi hermana, mi amiga (entre mujeres)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laabe nga bizana''', 'ella es mi hermana (lo dice un hombre)', 'laa-be nga bi-za-na''', null, 'laabe = él, ella; nga = es; bizana'' = mi hermana (del sexo opuesto)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laabe nga xhamigua'', lá''be Juan', 'él es mi amigo, se llama Juan', 'laa-be nga xha-mi-gua'' lá''-be juan', null, 'laabe = él; nga = es; xhamigua'' = mi amigo; lá''be = su nombre' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Biché naroba nga nasoo', 'mi hermano mayor es alto', 'bi-ché na-ro-ba nga na-soo', null, 'biché naroba = mi hermano mayor; nga = es; nasoo = alto' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Badunguiiu nga ti binnidxiiña''', 'el muchacho es trabajador', 'ba-du-nguiiu nga ti bi-nni-dxii-ña''', null, 'badunguiiu = muchacho; nga = es; ti = un, una; binnidxiiña'' = persona trabajadora' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Badudxapa nga sicarú', 'la muchacha es bonita', 'ba-du-dxa-pa nga si-ca-rú', null, 'badudxapa = muchacha; nga = es; sicarú = bonita' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ca biché', 'mis hermanos (lo dice un hombre)', 'ca bi-ché', null, 'ca = plural; biché = mi hermano (entre hombres)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laabe nga bichilu la?', '¿él es tu hermano? (lo pregunta un hombre)', 'laa-be nga bi-chi-lu la', null, 'laabe = él; nga = es; bichilu = tu hermano (-lu = tu); la = marca de pregunta' from ct_languages where code = 'zai';

-- nivel 2 · unidad 5: los abuelos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Bixhozebida''', 'mi abuelo', 'bi-xho-ze-bi-da''', null, 'bixhoze = papá; bida = anciano. Es la forma original' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tata', 'abuelo (del náhuatl)', 'ta-ta', null, 'tata = abuelo (préstamo del náhuatl)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xhahuelo', 'abuelo (del español)', 'xha-hue-lo', null, 'xhahuelo = abuelo (préstamo del español)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jñaabida''', 'mi abuela', 'jñaa-bi-da''', null, 'jñaa = mamá; bida = anciana. Es la forma original y más antigua' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nana', 'abuela (del náhuatl)', 'na-na', null, 'nana = abuela (préstamo del náhuatl)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xhahuela', 'abuela (del español)', 'xha-hue-la', null, 'xhahuela = abuela (préstamo del español)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ta', 'señor', 'ta', null, 'ta = señor; forma común y educada para un señor de cualquier edad' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na', 'señora', 'na', null, 'na = señora; forma común y educada para una señora de cualquier edad' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Binnigola', 'persona mayor, anciano(a)', 'bi-nni-go-la', null, 'binni = persona; gola = grande, antiguo. La vejez se une con la sabiduría' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Binni nuuxpiaani''', 'persona sabia', 'bi-nni nuux-piaa-ni''', null, 'binni = persona; nuu = hay, tiene; xpiaani'' = entendimiento, sabiduría (de biaani = luz)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Binni nanna', 'persona que sabe, sabio(a)', 'bi-nni na-nna', null, 'binni = persona, gente; nanna = sabe' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jñaabida'' nuuxpiaani''', 'mi abuela es sabia', 'jñaa-bi-da'' nuux-piaa-ni''', null, 'jñaabida'' = mi abuela; nuuxpiaani'' = es sabia (nuu = hay; xpiaani'' = su luz)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Bixhozebida'' nuu ngola', 'mi abuelo es grande (en edad)', 'bi-xho-ze-bi-da'' nuu ngo-la', null, 'bixhozebida'' = mi abuelo; nuu = está; ngola = grande, antiguo' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtale nadxiee jñaabida''', 'quiero mucho a mi abuela', 'xta-le na-dxiee jñaa-bi-da''', null, 'xtale = mucho; nadxiee = quiero (de nadxi: querer, amar); jñaabida'' = mi abuela' from ct_languages where code = 'zai';

-- nivel 2 · unidad 6: mi familia completa
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Napa''', 'tengo', 'na-pa''', null, 'napa = tener; con '' es yo: napa'' = tengo' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Qui gapa''', 'no tengo', 'qui ga-pa''', null, 'qui = negación; al negar, napa cambia a gapa' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tobi', 'uno', 'to-bi', null, 'tobi = uno' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chupa', 'dos', 'chu-pa', null, 'chupa = dos' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chonna', 'tres', 'cho-nna', null, 'chonna = tres' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ca xhiiñe', 'mis hijos', 'ca xhii-ñe', null, 'ca = plural; xhiiñe = mi hijo' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Napalu ca bichilu ne ca bizanalu la?', '¿tienes hermanos? (a un hombre)', 'na-pa-lu ca bi-chi-lu ne ca bi-za-na-lu la', null, 'napalu = tienes; ca = plural; bichilu = tus hermanos; ne = y; bizanalu = tus hermanas; la = marca de pregunta' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Napalu ca bendálu ne ca bizanalu la?', '¿tienes hermanos? (a una mujer)', 'na-pa-lu ca be-ndá-lu ne ca bi-za-na-lu la', null, 'napalu = tienes; ca = plural; bendálu = tus hermanas; ne = y; bizanalu = tus hermanos; la = marca de pregunta' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ya'', napa'' chupa biché', 'sí, tengo dos hermanos (lo dice un hombre)', 'ya'' na-pa'' chu-pa bi-ché', null, 'ya'' = sí; napa'' = tengo; chupa = dos; biché = mi hermano (entre hombres)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ya'', napa'' chupa bizana''', 'sí, tengo dos hermanos (lo dice una mujer)', 'ya'' na-pa'' chu-pa bi-za-na''', null, 'ya'' = sí; napa'' = tengo; chupa = dos; bizana'' = mi hermano (del sexo opuesto)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tulá jñou''?', '¿cómo se llama tu mamá? (forma corta)', 'tu-lá jñou''', null, 'tu = quién; lá = nombre; jñou'' = tu mamá' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tulá jñaalu?', '¿cómo se llama tu mamá? (forma con -lu)', 'tu-lá jñaa-lu', null, 'tu = quién; lá = nombre; jñaalu = tu mamá (-lu = tu)' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jñaa'' lá''be María', 'mi mamá se llama María', 'jñaa'' lá''-be ma-rí-a', null, 'jñaa'' = mi mamá; lá''be = su nombre' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Napa'' ti xhamigo, lá''be Juan', 'tengo un amigo, se llama Juan', 'na-pa'' ti xha-mi-go lá''-be juan', null, 'napa'' = tengo; ti = un; xhamigo = amigo; lá''be = su nombre' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nabeza'' ne binni lidxe', 'vivo con mi familia (la gente de mi casa)', 'na-be-za'' ne bi-nni li-dxe', null, 'nabeza'' = vivo (de residencia); ne = con; binni lidxe = mi familia' from ct_languages where code = 'zai';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nabeza'' ne ca lisaa''', 'vivo con mi familia (mis parientes)', 'na-be-za'' ne ca li-saa''', null, 'nabeza'' = vivo (de residencia); ne = con; ca lisaa'' = mi familia' from ct_languages where code = 'zai';

-- nivel 2 · unidad 1: nosotros y ellos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 1
and v.word in ('Laanu', 'Laadu', 'Laatu', 'Laacabe', 'Nuunu xneza', 'Nuudu xneza', 'Nuutu nayeche', 'Nuucabe nayeche', 'Ma'' bidxágacabe', 'Ma'' bidxágadu', 'Ñee nuutu xneza la?', 'Xquixepe'' laatu, cadu''yanu guixi');

-- nivel 2 · unidad 2: la familia
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 2
and v.word in ('Jñaa''', 'Bixhoze''', 'Xhiiñe', 'Lidxe', 'Binni lidxe', 'Ca lisaa''', 'Ndi''', 'Ndi'' nga jñaa''', 'Ndi'' nga bixhoze''', 'Ndi'' nga lidxe', 'Ndi'' nga binni lidxe', 'Ndi'' nga xhiiñe', 'Jñaa'' ne bixhoze''', 'Tulá bixhozelu?');

-- nivel 2 · unidad 3: cómo es mi familia
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 3
and v.word in ('Naroba', 'Huiini''', 'Nahuiini''', 'Nasoo', 'Sicarú', 'Nacha''hui''', 'Nadipa''', 'Nandxo''', 'Binnidxiiña''', 'Jñaa'' nga nacha''hui''', 'Bixhoze'' nga nadipa''', 'Lidxe nga naroba', 'Lidxe nga nahuiini''', 'Xhiiñe nga nasoo', 'Jñaa'' nga sicarú', 'Binni lidxe nga naroba', 'Bixhoze'' nga ti binni runi dxiiña''', 'Jñaa'' huiini''');

-- nivel 2 · unidad 4: hermanos y amigos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 4
and v.word in ('Biché', 'Benda''', 'Bizana''', 'Biché naroba', 'Biché huiini''', 'Xhuncu', 'Xhamigua''', 'Xhamiga''', 'Badunguiiu', 'Badudxapa', 'Ndi'' nga xhamigua''', 'Ndi'' nga biché', 'Laabe nga benda''', 'Laabe nga bizana''', 'Laabe nga xhamigua'', lá''be Juan', 'Biché naroba nga nasoo', 'Badunguiiu nga ti binnidxiiña''', 'Badudxapa nga sicarú', 'Ca biché', 'Laabe nga bichilu la?');

-- nivel 2 · unidad 5: los abuelos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 5
and v.word in ('Bixhozebida''', 'Tata', 'Xhahuelo', 'Jñaabida''', 'Nana', 'Xhahuela', 'Ta', 'Na', 'Binnigola', 'Binni nuuxpiaani''', 'Binni nanna', 'Jñaabida'' nuuxpiaani''', 'Bixhozebida'' nuu ngola', 'Xtale nadxiee jñaabida''');

-- nivel 2 · unidad 6: mi familia completa
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 6
and v.word in ('Napa''', 'Qui gapa''', 'Tobi', 'Chupa', 'Chonna', 'Ca xhiiñe', 'Napalu ca bichilu ne ca bizanalu la?', 'Napalu ca bendálu ne ca bizanalu la?', 'Ya'', napa'' chupa biché', 'Ya'', napa'' chupa bizana''', 'Tulá jñou''?', 'Tulá jñaalu?', 'Jñaa'' lá''be María', 'Napa'' ti xhamigo, lá''be Juan', 'Nabeza'' ne binni lidxe', 'Nabeza'' ne ca lisaa''');

-- nivel 2 · unidad 1: nosotros y ellos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nosotros (te incluye)',
       '["Laanu"]',
       '["Laatu", "Laadu", "Jñaabida''", "Laanu"]',
       'coltzin',
       'Laanu significa nosotros (te incluye)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nosotros (sin ti)',
       '["Laadu"]',
       '["Tobi", "Laanu", "Laadu", "Laatu"]',
       'neza',
       'Laadu significa nosotros (sin ti)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ellos / ellas',
       '["Laacabe"]',
       '["Laatu", "Ndi''", "Laacabe", "Laadu"]',
       'tonatiuh',
       'Laacabe significa ellos / ellas',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ustedes están contentos(as)',
       '["Nuutu nayeche"]',
       '["Jñaa'' ne bixhoze''", "Nuutu nayeche", "Ma'' bidxágadu", "Nuunu xneza"]',
       'xochitl',
       'Nuutu nayeche: nuu (estar) + -tu (ustedes) + nayeche (contento)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ma'' ______',
       '["bidxágacabe", "Ma'' bidxágacabe"]',
       null,
       'aquetzalli',
       'bidxágacabe = ellos están cansados (bidxága = cansado; -cabe = ellos, ellas)',
       20, 'medium',
       'Ellos / ellas están cansados(as)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ñee ______ xneza la?',
       '["nuutu", "Ñee nuutu xneza la?", "Ñee nuutu xneza la"]',
       null,
       'yohualli',
       'nuutu = ustedes están (nuu = estar; -tu = ustedes)',
       20, 'medium',
       '¿Ustedes están bien?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 1;

-- nivel 2 · unidad 2: la familia
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi mamá',
       '["Jñaa''"]',
       '["Ndi''", "Benda''", "Bixhoze''", "Jñaa''"]',
       'citlali',
       'Jñaa'' significa mi mamá',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hijo / mi hija',
       '["Xhiiñe"]',
       '["Nacha''hui''", "Lidxe", "Bixhoze''", "Xhiiñe"]',
       'coltzin',
       'Xhiiñe significa mi hijo / mi hija',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi familia (la gente de mi casa)',
       '["Binni lidxe"]',
       '["Ndi'' nga xhiiñe", "Lidxe nga nahuiini''", "Jñaa'' ne bixhoze''", "Binni lidxe"]',
       'neza',
       'Binni lidxe: binni (persona, gente) + lidxe (mi casa)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Este es mi papá',
       '["Ndi'' nga bixhoze''"]',
       '["Ndi'' nga xhiiñe", "Ca xhiiñe", "Binni lidxe", "Ndi'' nga bixhoze''"]',
       'tonatiuh',
       'Ndi'' nga bixhoze'': ndi'' (este) + nga (es) + bixhoze'' (mi papá)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ndi'' nga ______',
       '["jñaa''", "Ndi'' nga jñaa''"]',
       null,
       'xochitl',
       'jñaa'' = mi mamá',
       20, 'medium',
       'Esta es mi mamá'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Jñaa'' ne ______',
       '["bixhoze''", "Jñaa'' ne bixhoze''"]',
       null,
       'aquetzalli',
       'bixhoze'' = mi papá',
       20, 'medium',
       'Mi mamá y mi papá'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 2;

-- nivel 2 · unidad 3: cómo es mi familia
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Grande',
       '["Naroba"]',
       '["Naroba", "Binnidxiiña''", "Sicarú", "Nana"]',
       'yohualli',
       'Naroba significa grande',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Alto(a)',
       '["Nasoo"]',
       '["Biché", "Nahuiini''", "Nasoo", "Binnidxiiña''"]',
       'citlali',
       'Nasoo significa alto(a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bueno(a) (persona)',
       '["Nacha''hui''"]',
       '["Nacha''hui''", "Sicarú", "Huiini''", "Biché"]',
       'coltzin',
       'Nacha''hui'' significa bueno(a) (persona)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi casa es pequeña',
       '["Lidxe nga nahuiini''"]',
       '["Ma'' bidxágacabe", "Jñaa'' nga sicarú", "Jñaa'' huiini''", "Lidxe nga nahuiini''"]',
       'neza',
       'Lidxe nga nahuiini'': lidxe (mi casa) + nga (es) + nahuiini'' (pequeña)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Bixhoze'' nga ______',
       '["nadipa''", "Bixhoze'' nga nadipa''"]',
       null,
       'tonatiuh',
       'nadipa'' = fuerte',
       20, 'medium',
       'Mi papá es fuerte'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Jñaa'' nga ______',
       '["sicarú", "Jñaa'' nga sicarú"]',
       null,
       'xochitl',
       'sicarú = bonita',
       20, 'medium',
       'Mi mamá es bonita'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 3;

-- nivel 2 · unidad 4: hermanos y amigos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hermana / mi amiga (entre mujeres)',
       '["Benda''"]',
       '["Badunguiiu", "Benda''", "Xhuncu", "Jñaa''"]',
       'aquetzalli',
       'Benda'' significa mi hermana / mi amiga (entre mujeres)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi amigo',
       '["Xhamigua''"]',
       '["Xhamigua''", "Ta", "Badudxapa", "Xhuncu"]',
       'yohualli',
       'Xhamigua'' significa mi amigo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Muchacha, joven',
       '["Badudxapa"]',
       '["Xhamigua''", "Xhuncu", "Badudxapa", "Bixhozebida''"]',
       'citlali',
       'Badudxapa significa muchacha, joven',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hermano mayor es alto',
       '["Biché naroba nga nasoo"]',
       '["Badunguiiu nga ti binnidxiiña''", "Laabe nga benda''", "Nabeza'' ne ca lisaa''", "Biché naroba nga nasoo"]',
       'coltzin',
       'Biché naroba nga nasoo: biché naroba (mi hermano mayor) + nga (es) + nasoo (alto)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ndi'' nga ______',
       '["xhamigua''", "Ndi'' nga xhamigua''"]',
       null,
       'neza',
       'xhamigua'' = mi amigo',
       20, 'medium',
       'Este es mi amigo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ca ______',
       '["biché", "Ca biché"]',
       null,
       'tonatiuh',
       'biché = mi hermano (entre hombres)',
       20, 'medium',
       'Mis hermanos (lo dice un hombre)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 4;

-- nivel 2 · unidad 5: los abuelos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi abuelo',
       '["Bixhozebida''"]',
       '["Bixhozebida''", "Na", "Nana", "Xhamigua''"]',
       'xochitl',
       'Bixhozebida'' significa mi abuelo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi abuela',
       '["Jñaabida''"]',
       '["Nahuiini''", "Jñaabida''", "Tata", "Bixhozebida''"]',
       'aquetzalli',
       'Jñaabida'' significa mi abuela',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Persona mayor, anciano(a)',
       '["Binnigola"]',
       '["Nadipa''", "Xhiiñe", "Binnigola", "Laadu"]',
       'yohualli',
       'Binnigola significa persona mayor, anciano(a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero mucho a mi abuela',
       '["Xtale nadxiee jñaabida''"]',
       '["Binni nanna", "Bixhozebida'' nuu ngola", "Laabe nga bizana''", "Xtale nadxiee jñaabida''"]',
       'citlali',
       'Xtale nadxiee jñaabida'': xtale (mucho) + nadxiee (quiero (de nadxi: querer, amar)) + jñaabida'' (mi abuela)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Jñaabida'' ______',
       '["nuuxpiaani''", "Jñaabida'' nuuxpiaani''"]',
       null,
       'coltzin',
       'nuuxpiaani'' = es sabia (nuu = hay, tiene; xpiaani'' = su luz, sabiduría)',
       20, 'medium',
       'Mi abuela es sabia'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Bixhozebida'' nuu ______',
       '["ngola", "Bixhozebida'' nuu ngola"]',
       null,
       'neza',
       'ngola = grande, antiguo',
       20, 'medium',
       'Mi abuelo es grande (en edad)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 5;

-- nivel 2 · unidad 6: mi familia completa
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tengo',
       '["Napa''"]',
       '["Napa''", "Chupa", "Chonna", "Ndi''"]',
       'tonatiuh',
       'Napa'' significa tengo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No tengo',
       '["Qui gapa''"]',
       '["Bixhoze'' nga ti binni runi dxiiña''", "Tulá jñou''?", "Qui gapa''", "Tulá jñaalu?"]',
       'xochitl',
       'Qui gapa'': qui (negación) + al negar, napa cambia a gapa',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dos',
       '["Chupa"]',
       '["Chonna", "Nacha''hui''", "Chupa", "Napa''"]',
       'aquetzalli',
       'Chupa significa dos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi mamá se llama María',
       '["Jñaa'' lá''be María"]',
       '["Nabeza'' ne binni lidxe", "Tulá bixhozelu?", "Jñaa'' lá''be María", "Napalu ca bichilu ne ca bizanalu la?"]',
       'yohualli',
       'Jñaa'' lá''be María: jñaa'' (mi mamá) + lá''be (su nombre)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Napa'' ti ______, lá''be Juan',
       '["xhamigo", "Napa'' ti xhamigo, lá''be Juan"]',
       null,
       'citlali',
       'xhamigo = amigo',
       20, 'medium',
       'Tengo un amigo, se llama Juan'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nabeza'' ne ______',
       '["binni lidxe", "Nabeza'' ne binni lidxe"]',
       null,
       'coltzin',
       'binni lidxe = mi familia',
       20, 'medium',
       'Vivo con mi familia'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'zai' and l.level_num = 2 and u.unit_num = 6;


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
        "type": "cutVowel",
        "letter": "a''",
        "pronunciation": "a + pausa",
        "syllables": {
            "a": "a''"
        },
        "example": "Ya''",
        "hint": "La a se corta de golpe, con una pausa breve en la garganta"
    },
    {
        "type": "cutVowel",
        "letter": "e''",
        "pronunciation": "e + pausa",
        "syllables": {
            "e": "e''"
        },
        "example": "Xquixepe''",
        "hint": "La e se corta de golpe, con una pausa breve en la garganta"
    },
    {
        "type": "cutVowel",
        "letter": "i''",
        "pronunciation": "i + pausa",
        "syllables": {
            "i": "i''"
        },
        "example": "Ndi''",
        "hint": "La i se corta de golpe, con una pausa breve en la garganta"
    },
    {
        "type": "cutVowel",
        "letter": "o''",
        "pronunciation": "o + pausa",
        "syllables": {
            "o": "o''"
        },
        "example": "Co''",
        "hint": "La o se corta de golpe, con una pausa breve en la garganta"
    },
    {
        "type": "cutVowel",
        "letter": "u''",
        "pronunciation": "u + pausa",
        "syllables": {
            "u": "u''"
        },
        "example": "Cadu''yanu",
        "hint": "La u se corta de golpe, con una pausa breve en la garganta"
    },
    {
        "type": "brokenVowel",
        "letter": "aa",
        "pronunciation": "aa",
        "syllables": {
            "a": "aa"
        },
        "example": "Naa",
        "hint": "La a se alarga: aa"
    },
    {
        "type": "brokenVowel",
        "letter": "ee",
        "pronunciation": "ee",
        "syllables": {
            "e": "ee"
        },
        "example": "Beeu",
        "hint": "La e se alarga: ee"
    },
    {
        "type": "brokenVowel",
        "letter": "ii",
        "pronunciation": "ii",
        "syllables": {
            "i": "ii"
        },
        "example": "Diidxa''",
        "hint": "La i se alarga: ii"
    },
    {
        "type": "brokenVowel",
        "letter": "oo",
        "pronunciation": "oo",
        "syllables": {
            "o": "oo"
        },
        "example": "Yoo",
        "hint": "La o se alarga: oo"
    },
    {
        "type": "brokenVowel",
        "letter": "uu",
        "pronunciation": "uu",
        "syllables": {
            "u": "uu"
        },
        "example": "Nuu",
        "hint": "La u se alarga: uu"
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
        "letter": "c",
        "pronunciation": "k",
        "syllables": {
            "a": "ca",
            "e": null,
            "i": null,
            "o": "co",
            "u": "cu"
        },
        "example": "Cadu''yanu",
        "hint": "Suena como k; va con a, o, u: ca = ka"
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
        "example": "Gubidxa",
        "hint": "Parecido a la j del inglés («jeans»): dxa = dya"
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
        "example": "Gueta",
        "hint": "Siempre suave, como en «gato»"
    },
    {
        "type": "consonant",
        "letter": "hu",
        "pronunciation": "w",
        "syllables": {
            "a": "hua",
            "e": "hue",
            "i": "hui",
            "o": null,
            "u": null
        },
        "example": "Huiini''",
        "hint": "Como la w del inglés: hua = wa"
    },
    {
        "type": "consonant",
        "letter": "j",
        "pronunciation": "j",
        "syllables": {
            "a": "ja",
            "e": "je",
            "i": "ji",
            "o": "jo",
            "u": "ju"
        },
        "example": "Jñaa''"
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
        "letter": "qu",
        "pronunciation": "k",
        "syllables": {
            "a": null,
            "e": "que",
            "i": "qui",
            "o": null,
            "u": null
        },
        "example": "Xquixepe''",
        "hint": "Suena como k; va con e, i: que = ke"
    },
    {
        "type": "consonant",
        "letter": "r",
        "pronunciation": "r",
        "syllables": {
            "a": "ra",
            "e": "re",
            "i": "ri",
            "o": "ro",
            "u": "ru"
        },
        "example": "Sicarú",
        "hint": "Siempre suave, como en «pero»"
    },
    {
        "type": "consonant",
        "letter": "rr",
        "pronunciation": "rr",
        "syllables": {
            "a": "rra",
            "e": "rre",
            "i": "rri",
            "o": "rro",
            "u": "rru"
        },
        "example": null,
        "hint": "Fuerte, como en «perro»"
    },
    {
        "type": "consonant",
        "letter": "s",
        "pronunciation": "s",
        "syllables": {
            "a": "sa",
            "e": "se",
            "i": "si",
            "o": "so",
            "u": "su"
        },
        "example": "Gasti"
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
        "example": "Xiiñi''",
        "hint": "Como la sh del inglés: xa = sha"
    },
    {
        "type": "consonant",
        "letter": "xh",
        "pronunciation": "zh",
        "syllables": {
            "a": "xha",
            "e": "xhe",
            "i": "xhi",
            "o": "xho",
            "u": "xhu"
        },
        "example": "Bixhoze",
        "hint": "Una sh suave, como la j del francés: xha = zha"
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
        "example": "Binnizá",
        "hint": "Suena como s: za = sa"
    }
]',
       '["Vocales cortadas: se escriben con apóstrofo después de la vocal (ya'', co'', ndi'')", "Vocales quebradas: se escriben con dos vocales iguales (naa, beeu, diidxa'')", "c va con a, o, u (cadu''yanu); qu con e, i (xquixepe''); hu suena como w (huiini'')", "La r sencilla siempre es suave (sicarú); la rr es fuerte", "xh suena como sh suave (bixhoze); x como sh fuerte (xiiñi'')", "dx suena parecido a la j del inglés (diidxa'', gubidxa)", "El acento marca el tono alto donde hace falta distinguir palabras (xquíxe)", "f, k y otras letras del español solo aparecen en préstamos"]'
from ct_languages where code = 'zai'
  and not exists (select 1 from ct_writing_systems w where w.language_id = ct_languages.id);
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
--  esperado: ct_levels 2 · ct_units 12 · ct_vocabulary 146 · ct_exercises 72 · desglose 146 · status 1 (draft)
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
