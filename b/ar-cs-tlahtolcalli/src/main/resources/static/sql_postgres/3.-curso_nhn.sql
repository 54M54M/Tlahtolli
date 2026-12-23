-- ============================================================
--  seed data — náhuatl central (nhn)
--  tlahtolcalli  [postgresql]
--
--  variante: náhuatl central (iso 639-3: nhn; grupo nah)
--  ejecutar después de:
--    1.-esquema.sql
--    2.-datos_generales.sql   (usuario demo y logros)
--
--  contenido (curso completo):
--    6 niveles · 36 unidades · 195 palabras y frases · 254 asociaciones · 216 ejercicios
--    ct_languages → ct_levels → ct_units → ct_vocabulary → rl_unit_vocab
--    → ct_exercises → ct_writing_systems → ta_user_progress → ta_user_stats → desglose (breakdown)
--
--  tipología: polisintética con procesos aglutinantes. una palabra verbal junta prefijos de sujeto
--    (ni-, ti-), de objeto (k-, mits-, nēch-, tla-), raíz y sufijos de tiempo (-s futuro, ō-…-k pasado);
--    el desglose separa esas piezas.
--
--  borrador para revisión con hablantes: todas las palabras, traducciones
--  y pronunciaciones deben validarse antes de publicarse.
--
--  norma ortográfica (una sola, en todo el contenido): ortografía moderna
--    · k, kw, w, s, ts, x (sh), ch, tl, l, m, n, p, t, y
--    · j = saltillo (corte de voz): tlasojkāmati, kēmaj, ajmo
--    · macrón = vocal larga: ā ē ī ō (ātl, nāwi, ōme); vocal sin macrón = corta
--    · sin acentos del español
--    · sílabas: ch, tl, ts y kw son un solo sonido; la tl final se queda en
--      la sílaba anterior (xō-chitl, ne-wātl)
--    · vocales largas tomadas del náhuatl clásico (karttunen, andrews):
--      validar con hablantes de la variante central
--  guía de pronunciación (generada con la misma regla para todo):
--    vocal larga = vocal doble (aa); x = sh; ' = saltillo; sílabas con guion
--
--  re-ejecutable: borra primero todo lo de 'nhn'.
-- ============================================================

begin;

-- ─────────────────────────────────────────────
--  0. limpieza (re-ejecución)
-- ─────────────────────────────────────────────
update ta_users set current_lang = null
 where current_lang = (select id from ct_languages where code = 'nhn');
delete from ta_user_stats
 where language_id = (select id from ct_languages where code = 'nhn');
delete from ct_languages where code = 'nhn';   -- en cascada: niveles, unidades, vocabulario, ejercicios, progreso

-- ─────────────────────────────────────────────
--  1. idioma
-- ─────────────────────────────────────────────
insert into ct_languages (code, lang_name, native_name, color, flag, family, writing_system)
values ('nhn', 'Náhuatl central', 'Nāwatlajtōlli', null, '🌽', 'uto-aztec', 'alphabet');

-- texto de la landing (es | en | pt): nombre, descripción y variante
insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Variante nhn, escrita en ortografía moderna con macrones. Creado a partir de investigación; incorpora los comentarios de un hablante, pero no tiene una revisión completa.', 'Valle de México'),
       ('en', 'Central Nahuatl', 'Variant nhn, written in modern spelling with macrons. Built from research; includes feedback from a speaker, but hasn''t had a full review.', 'Valley of Mexico'),
       ('pt', 'Náhuatl central', 'Variante nhn, escrita em ortografia moderna com mácrons. Criado a partir de pesquisa; inclui os comentários de um falante, mas não tem uma revisão completa.', 'Vale do México')
       ) as x (locale, name, description, variant)
 where l.code = 'nhn'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;

-- ─────────────────────────────────────────────
--  2. niveles (título en náhuatl: frase corta del propio curso)
-- ─────────────────────────────────────────────
insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 1, 'Saluda y preséntate', 'Kēn tinemi?', null, 6, 'Ninguno - Nivel inicial', 1
from ct_languages where code = 'nhn';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 2, 'Descríbete y describe a tu familia', 'Nonān īwān notaj', null, 6, 'Completar Nivel 1', 0
from ct_languages where code = 'nhn';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 3, 'Pide y da información', 'Tlen, ākin, kānin?', null, 6, 'Completar Nivel 2', 0
from ct_languages where code = 'nhn';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 4, 'Habla en tiempos (ayer/hoy/mañana)', 'Yālwa, āxkān, mostla', null, 6, 'Completar Nivel 3', 0
from ct_languages where code = 'nhn';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 5, 'Describe un día normal', 'Tlanēsi, tlayowa', null, 6, 'Completar Nivel 4', 0
from ct_languages where code = 'nhn';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 6, 'Describe y expresa preferencias', 'Tlen mitspaktiā?', null, 6, 'Completar Nivel 5', 0
from ct_languages where code = 'nhn';

-- ─────────────────────────────────────────────
--  3.1 unidades — nivel 1: saluda y preséntate
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Saludos', null,
       'Saludar y preguntar cómo está la otra persona',
       'Kēn tinemi? / Kwalli ninemi: el verbo nemi (vivir, andar) con ni- (yo) y ti- (tú)', 1, null
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Despedidas', null,
       'Despedirse y quedar de verse',
       'Timoittaske (nos vemos) y palabras de tiempo: mostla, oksēppa', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Cómo te llamas', null,
       'Preguntar y decir el nombre',
       'Posesivos no- (mi), mo- (tu), i- (su) con tōka (nombre); pronombres newātl, tewātl, yewātl', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Agradecer y responder', null,
       'Dar las gracias, responder y decir sí o no',
       'Tlasojkāmati, miak tlasojkāmati, ajmo tlen; kēmaj / ajmo', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Cómo me siento', null,
       'Decir cómo te sientes y preguntar a otros',
       'Prefijos de sujeto: ni- (yo), ti- (tú), sin prefijo (él/ella): niyōlpāki, tiyōlpāki, yōlpāki', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Conversación básica', null,
       'Unir saludo, nombre, estado y despedida en una conversación',
       'Īwān (y), tlen (qué) y repaso de la unidad 1 a la 5', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1;

-- ─────────────────────────────────────────────
--  3.2 unidades — nivel 2: descríbete y describe a tu familia
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Pronombres personales', null,
       'Conocer los pronombres en singular y plural',
       'Newātl, tewātl, yewātl (singular) y tewān, amewān, yewān (plural)', 0, 'Completar Nivel 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'La familia', null,
       'Nombrar a los miembros de la familia',
       'Posesivo no- (mi) con nombres de parentesco: nonān, notaj, nokonēw; inin (este, esta)', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Cómo es mi familia', null,
       'Describir a la familia con adjetivos',
       'Adjetivo después del nombre: notaj chikāwak (mi papá es fuerte)', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Hermanos y amigos', null,
       'Hablar de hermanos y amigos',
       'Noknīw (mi amigo), noāchkāw (mi hermano mayor), noikkāw (mi hermano menor)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Los abuelos', null,
       'Hablar de los abuelos y de las personas mayores',
       'Nokōl (mi abuelo), nosij (mi abuela); wēwe, ilamatl, tlamatini', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Mi familia completa', null,
       'Describir tu familia con oraciones completas',
       'Nikpia (tengo) y los números sē (uno) y ōme (dos); plural posesivo -wān: nokonēwān', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2;

-- ─────────────────────────────────────────────
--  3.3 unidades — nivel 3: pide y da información
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Palabras para preguntar', null,
       'Conocer las palabras para hacer preguntas',
       'Tlen (qué), ākin (quién), kānin (dónde), kēmman (cuándo), tleīka (por qué), kēn (cómo)', 0, 'Completar Nivel 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Preguntas personales', null,
       'Preguntar y responder sobre uno mismo',
       'Ākin tewātl?, Kānin tichānej?, Tlen tikchīwa?: la pregunta va al inicio', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Preguntas sobre otros', null,
       'Preguntar por otras personas',
       'Sin prefijo para él o ella: tekiti (trabaja), momachtiā (estudia), chānej (vive)', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Dónde está y qué necesito', null,
       'Preguntar por lugares y necesidades',
       'Nikan (aquí), ōmpa (allá); nikneki (quiero), moneki (se necesita)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Respuestas completas', null,
       'Responder con oraciones completas',
       'Nikan ka (aquí está), nikneki ātl (quiero agua), ajmo nikmati (no sé)', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Cuántos', null,
       'Preguntar cantidades y contar del uno al cinco',
       'Kēski (cuántos) y los números sē, ōme, ēyi, nāwi, mākwīlli', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3;

-- ─────────────────────────────────────────────
--  3.4 unidades — nivel 4: habla en tiempos (ayer/hoy/mañana)
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Hoy, ayer y mañana', null,
       'Ubicar las acciones en el tiempo',
       'Āxkān (hoy, ahora), yālwa (ayer), mostla (mañana), wīptla (pasado mañana)', 0, 'Completar Nivel 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Pasado y futuro', null,
       'Conjugar en pasado y futuro',
       'Pasado con ō- al inicio: ōnitekit (trabajé); futuro con -s al final: nitekitis (trabajaré)', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Ver y verse', null,
       'Usar un verbo con objeto en distintos tiempos',
       'Nikitta (lo veo), ōnikittak (lo vi), nikittas (lo veré); nimitsitta (te veo)', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Comer, beber e ir', null,
       'Hablar de actividades diarias en tres tiempos',
       'Nitlakwā (como), ōnitlakwaj (comí), nitlakwās (comeré); niyaw (voy), ōniya (fui)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Cuándo y dónde', null,
       'Combinar tiempo y lugar en una oración',
       'Primero el tiempo, luego el verbo y al final el lugar: yālwa ōniya ōmpa', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Contar lo que pasó', null,
       'Contar una secuencia de acciones',
       'Achto (primero), sātepan (después), niman (luego)', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4;

-- ─────────────────────────────────────────────
--  3.5 unidades — nivel 5: describe un día normal
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Por la mañana', null,
       'Describir cómo empieza el día',
       'Verbos reflexivos con ni- + mo/no: nimāltiā (me baño); nimēwa (me levanto)', 0, 'Completar Nivel 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Dormir y comer', null,
       'Hablar de la comida y el descanso',
       'Nikkwā (lo como) lleva objeto: nikkwā tlaxkalli; nitlakwā (como) no lo lleva', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Con otras personas', null,
       'Decir qué haces con otras personas',
       'Plural nosotros: ti- ... -j: titlakwāj (comemos), titekitij (trabajamos); nowān (conmigo), mowān (contigo)', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Mañana, tarde y noche', null,
       'Ubicar la rutina en las partes del día',
       'Teōtlak (tarde), yowalli (noche), tlayowa (anochece)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Rutinas en plural', null,
       'Describir lo que hacen varias personas',
       'Plural ellos: sin prefijo y con -j al final: kochij (duermen), tlakwāj (comen)', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Mi día completo', null,
       'Describir un día de principio a fin',
       'Repaso de rutina, tiempo y orden: tlanēsi, nimēwa, achto, sātepan, niman', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5;

-- ─────────────────────────────────────────────
--  3.6 unidades — nivel 6: describe y expresa preferencias
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Lo que me gusta', null,
       'Decir qué te gusta y qué no',
       'Nēchpaktiā (me gusta, lit. me alegra), mitspaktiā (te gusta); ajmo nēchpaktiā (no me gusta)', 0, 'Completar Nivel 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Lo que quiero', null,
       'Expresar deseos y necesidades',
       'Nikneki + verbo en futuro: nikneki nitlakwās (quiero comer); kineki (él o ella quiere)', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Pedir y ordenar', null,
       'Pedir algo con respeto y dar indicaciones',
       'Imperativo con xi-: xitlakwā (come), xiwālla (ven); nimitstlatlawtiā (por favor, te lo pido)', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Más y menos', null,
       'Comparar y valorar',
       'Ok achi (más), senka kwalli (muy bueno), ajmo kwalli (no es bueno)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Mis gustos', null,
       'Hablar de tus gustos con comida y bebida',
       'Nēchpaktiā + nombre: nēchpaktiā ātl (me gusta el agua)', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Expresión completa', null,
       'Conversar sobre gustos, deseos y peticiones',
       'Repaso del nivel: preguntas con tlen, gustos con nēchpaktiā y deseos con nikneki', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6;

-- ─────────────────────────────────────────────
--  4. vocabulario
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kēn tinemi?', '¿cómo estás? (lit. ¿cómo vives?)', 'keen ti-ne-mi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kwalli ninemi', 'estoy bien (lit. vivo bien)', 'kwal-li ni-ne-mi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Īwān tewātl?', '¿y tú?', 'ii-waan te-waatl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ximopanōlti', 'pase / bienvenido(a)', 'shi-mo-pa-nool-ti', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kwalli', 'bien / bueno', 'kwal-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kēn', 'cómo', 'keen', null from ct_languages where code = 'nhn';
-- nivel 1 · unidad 2: despedidas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Timoittaske', 'nos vemos', 'ti-mo-it-tas-ke', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Mostla', 'mañana', 'mos-tla', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Oksēppa', 'otra vez', 'ok-seep-pa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Timoittaske mostla', 'nos vemos mañana', 'ti-mo-it-tas-ke mos-tla', null from ct_languages where code = 'nhn';
-- nivel 1 · unidad 3: cómo te llamas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kēn motōka?', '¿cómo te llamas? (lit. ¿cómo es tu nombre?)', 'keen mo-too-ka', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Notōka', 'mi nombre / me llamo', 'no-too-ka', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Motōka', 'tu nombre', 'mo-too-ka', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ītōka', 'su nombre (de él o ella)', 'ii-too-ka', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Newātl', 'yo', 'ne-waatl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tewātl', 'tú', 'te-waatl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yewātl', 'él / ella', 'ye-waatl', null from ct_languages where code = 'nhn';
-- nivel 1 · unidad 4: agradecer y responder
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlasojkāmati', 'gracias', 'tla-so''-kaa-ma-ti', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Miak tlasojkāmati', 'muchas gracias', 'mi-ak tla-so''-kaa-ma-ti', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Miak', 'mucho', 'mi-ak', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ajmo tlen', 'de nada (lit. no es nada)', 'a''-mo tlen', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ajmo', 'no', 'a''-mo', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kēmaj', 'sí', 'kee-ma''', null from ct_languages where code = 'nhn';
-- nivel 1 · unidad 5: cómo me siento
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Niyōlpāki', 'estoy contento(a)', 'ni-yool-paa-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tiyōlpāki', 'estás contento(a)', 'ti-yool-paa-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yōlpāki', 'está contento(a)', 'yool-paa-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nisiawi', 'estoy cansado(a)', 'ni-si-a-wi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tisiawi', 'estás cansado(a)', 'ti-si-a-wi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Siawi', 'está cansado(a)', 'si-a-wi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ninokokoa', 'estoy enfermo(a)', 'ni-no-ko-ko-a', null from ct_languages where code = 'nhn';
-- nivel 1 · unidad 6: conversación básica
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Īwān', 'y', 'ii-waan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlen', 'qué', 'tlen', null from ct_languages where code = 'nhn';
-- nivel 2 · unidad 1: pronombres personales
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tewān', 'nosotros', 'te-waan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Amewān', 'ustedes', 'a-me-waan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yewān', 'ellos / ellas', 'ye-waan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Newātl niyōlpāki', 'yo estoy contento(a)', 'ne-waatl ni-yool-paa-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tewātl tisiawi', 'tú estás cansado(a)', 'te-waatl ti-si-a-wi', null from ct_languages where code = 'nhn';
-- nivel 2 · unidad 2: la familia
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nonān', 'mi mamá', 'no-naan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Notaj', 'mi papá', 'no-ta''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nokonēw', 'mi hijo(a)', 'no-ko-neew', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nochān', 'mi casa', 'no-chaan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Inin', 'este / esta', 'i-nin', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Inin nonān', 'esta es mi mamá', 'i-nin no-naan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Inin notaj', 'este es mi papá', 'i-nin no-ta''', null from ct_languages where code = 'nhn';
-- nivel 2 · unidad 3: cómo es mi familia
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Chikāwak', 'fuerte', 'chi-kaa-wak', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Wēy', 'grande', 'weey', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tepitōn', 'pequeño(a)', 'te-pi-toon', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yankwik', 'nuevo(a)', 'yan-kwik', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Notaj chikāwak', 'mi papá es fuerte', 'no-ta'' chi-kaa-wak', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nonān kwalli', 'mi mamá es buena', 'no-naan kwal-li', null from ct_languages where code = 'nhn';
-- nivel 2 · unidad 4: hermanos y amigos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Noknīw', 'mi amigo(a)', 'nok-niiw', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Noāchkāw', 'mi hermano mayor', 'no-aach-kaaw', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Noikkāw', 'mi hermano menor', 'no-ik-kaaw', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Telpōchtli', 'muchacho / joven', 'tel-pooch-tli', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ichpōchtli', 'muchacha / joven', 'ich-pooch-tli', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Inin noknīw', 'este es mi amigo', 'i-nin nok-niiw', null from ct_languages where code = 'nhn';
-- nivel 2 · unidad 5: los abuelos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nokōl', 'mi abuelo', 'no-kool', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nosij', 'mi abuela', 'no-si''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Wēwe', 'anciano', 'wee-we', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ilamatl', 'anciana', 'i-la-matl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlamatini', 'sabio(a)', 'tla-ma-ti-ni', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nosij tlamatini', 'mi abuela es sabia', 'no-si'' tla-ma-ti-ni', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nokōl wēwe', 'mi abuelo es anciano', 'no-kool wee-we', null from ct_languages where code = 'nhn';
-- nivel 2 · unidad 6: mi familia completa
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikpia', 'tengo', 'nik-pi-a', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Sē', 'uno', 'see', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōme', 'dos', 'oo-me', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nokonēwān', 'mis hijos', 'no-ko-nee-waan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikpia sē noknīw', 'tengo un amigo', 'nik-pi-a see nok-niiw', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikpia ōme nokonēwān', 'tengo dos hijos', 'nik-pi-a oo-me no-ko-nee-waan', null from ct_languages where code = 'nhn';
-- nivel 3 · unidad 1: palabras para preguntar
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ākin', 'quién', 'aa-kin', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kānin', 'dónde', 'kaa-nin', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kēmman', 'cuándo', 'keem-man', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tleīka', 'por qué', 'tle-ii-ka', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kēski', 'cuántos(as)', 'kees-ki', null from ct_languages where code = 'nhn';
-- nivel 3 · unidad 2: preguntas personales
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ākin tewātl?', '¿quién eres tú?', 'aa-kin te-waatl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kānin tichānej?', '¿dónde vives?', 'kaa-nin ti-chaa-ne''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nichānej Tlaxkallān', 'vivo en Tlaxcala', 'ni-chaa-ne'' tlash-kal-laan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlen tikchīwa?', '¿qué haces?', 'tlen tik-chii-wa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nitekiti', 'trabajo', 'ni-te-ki-ti', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nimomachtiā', 'estudio', 'ni-mo-mach-ti-aa', null from ct_languages where code = 'nhn';
-- nivel 3 · unidad 3: preguntas sobre otros
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ākin yewātl?', '¿quién es él / ella?', 'aa-kin ye-waatl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlen kichīwa?', '¿qué hace él / ella?', 'tlen ki-chii-wa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kānin chānej?', '¿dónde vive él / ella?', 'kaa-nin chaa-ne''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tekiti', 'trabaja', 'te-ki-ti', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Momachtiā', 'estudia', 'mo-mach-ti-aa', null from ct_languages where code = 'nhn';
-- nivel 3 · unidad 4: dónde está y qué necesito
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikan', 'aquí', 'ni-kan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōmpa', 'allá', 'oom-pa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kānin ka?', '¿dónde está?', 'kaa-nin ka', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikneki', 'quiero / necesito', 'nik-ne-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Moneki', 'se necesita', 'mo-ne-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ātl', 'agua', 'aatl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlen tikneki?', '¿qué quieres?', 'tlen tik-ne-ki', null from ct_languages where code = 'nhn';
-- nivel 3 · unidad 5: respuestas completas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikan ka', 'aquí está', 'ni-kan ka', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōmpa ka', 'allá está', 'oom-pa ka', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikneki ātl', 'quiero agua', 'nik-ne-ki aatl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ajmo nikneki', 'no quiero', 'a''-mo nik-ne-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikmati', 'sé / lo sé', 'nik-ma-ti', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ajmo nikmati', 'no sé', 'a''-mo nik-ma-ti', null from ct_languages where code = 'nhn';
-- nivel 3 · unidad 6: cuántos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ēyi', 'tres', 'ee-yi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nāwi', 'cuatro', 'naa-wi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Mākwīlli', 'cinco', 'maa-kwiil-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kēski tikneki?', '¿cuántos quieres?', 'kees-ki tik-ne-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikneki ōme', 'quiero dos', 'nik-ne-ki oo-me', null from ct_languages where code = 'nhn';
-- nivel 4 · unidad 1: hoy, ayer y mañana
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Āxkān', 'hoy / ahora', 'aash-kaan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yālwa', 'ayer', 'yaal-wa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Wīptla', 'pasado mañana', 'wiip-tla', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tōnalli', 'día / sol', 'too-nal-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yowalli', 'noche', 'yo-wal-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Āxkān nitekiti', 'hoy trabajo', 'aash-kaan ni-te-ki-ti', null from ct_languages where code = 'nhn';
-- nivel 4 · unidad 2: pasado y futuro
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōnitekit', 'trabajé', 'oo-ni-te-kit', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nitekitis', 'trabajaré', 'ni-te-ki-tis', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōtitekit', 'trabajaste', 'oo-ti-te-kit', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Titekitis', 'trabajarás', 'ti-te-ki-tis', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōnikochik', 'dormí', 'oo-ni-ko-chik', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikochis', 'dormiré', 'ni-ko-chis', null from ct_languages where code = 'nhn';
-- nivel 4 · unidad 3: ver y verse
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikitta', 'lo / la veo', 'ni-kit-ta', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōnikittak', 'lo / la vi', 'oo-ni-kit-tak', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikittas', 'lo / la veré', 'ni-kit-tas', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nimitsitta', 'te veo', 'ni-mi-tsit-ta', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōnimitsittak', 'te vi', 'oo-ni-mi-tsit-tak', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yālwa ōnimitsittak', 'ayer te vi', 'yaal-wa oo-ni-mi-tsit-tak', null from ct_languages where code = 'nhn';
-- nivel 4 · unidad 4: comer, beber e ir
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nitlakwā', 'como', 'ni-tla-kwaa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōnitlakwaj', 'comí', 'oo-ni-tla-kwa''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nitlakwās', 'comeré', 'ni-tla-kwaas', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Niātli', 'bebo', 'ni-aa-tli', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Niyaw', 'voy', 'ni-yaw', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ōniya', 'fui', 'oo-ni-ya', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Niyas', 'iré', 'ni-yas', null from ct_languages where code = 'nhn';
-- nivel 4 · unidad 5: cuándo y dónde
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yālwa ōniya ōmpa', 'ayer fui allá', 'yaal-wa oo-ni-ya oom-pa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Mostla niyas', 'mañana iré', 'mos-tla ni-yas', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Āxkān nikan nikaj', 'hoy estoy aquí', 'aash-kaan ni-kan ni-ka''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikaj', 'estoy', 'ni-ka''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tikaj', 'estás', 'ti-ka''', null from ct_languages where code = 'nhn';
-- nivel 4 · unidad 6: contar lo que pasó
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Achto', 'primero', 'ach-to', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Sātepan', 'después', 'saa-te-pan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Niman', 'luego / enseguida', 'ni-man', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Achto nitlakwā', 'primero como', 'ach-to ni-tla-kwaa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Sātepan nitekiti', 'después trabajo', 'saa-te-pan ni-te-ki-ti', null from ct_languages where code = 'nhn';
-- nivel 5 · unidad 1: por la mañana
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nimēwa', 'me levanto', 'ni-mee-wa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nimāltiā', 'me baño', 'ni-maal-ti-aa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikīsa', 'salgo', 'ni-kii-sa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Niwāllaw', 'vengo', 'ni-waal-law', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kwalkān', 'temprano', 'kwal-kaan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlanēsi', 'amanece', 'tla-nee-si', null from ct_languages where code = 'nhn';
-- nivel 5 · unidad 2: dormir y comer
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikochi', 'duermo', 'ni-ko-chi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlaxkalli', 'tortilla', 'tlash-kal-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Etl', 'frijol', 'etl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Chīlli', 'chile', 'chiil-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikkwā tlaxkalli', 'como tortilla', 'nik-kwaa tlash-kal-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikkwā etl', 'como frijol', 'nik-kwaa etl', null from ct_languages where code = 'nhn';
-- nivel 5 · unidad 3: con otras personas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Titlakwāj', 'comemos', 'ti-tla-kwaa''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Titekitij', 'trabajamos', 'ti-te-ki-ti''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nowān', 'conmigo', 'no-waan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Mowān', 'contigo', 'mo-waan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nitlakwā mowān', 'como contigo', 'ni-tla-kwaa mo-waan', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nonān īwān newātl titlakwāj', 'mi mamá y yo comemos', 'no-naan ii-waan ne-waatl ti-tla-kwaa''', null from ct_languages where code = 'nhn';
-- nivel 5 · unidad 4: mañana, tarde y noche
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Teōtlak', 'tarde', 'te-oo-tlak', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlayowa', 'anochece', 'tla-yo-wa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Teōtlak nitekiti', 'en la tarde trabajo', 'te-oo-tlak ni-te-ki-ti', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yowalli nikochi', 'en la noche duermo', 'yo-wal-li ni-ko-chi', null from ct_languages where code = 'nhn';
-- nivel 5 · unidad 5: rutinas en plural
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tikochij', 'dormimos', 'ti-ko-chi''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kochij', 'duermen', 'ko-chi''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlakwāj', 'comen', 'tla-kwaa''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tekitij', 'trabajan', 'te-ki-ti''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tewān tikochij', 'nosotros dormimos', 'te-waan ti-ko-chi''', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Yewān tlakwāj', 'ellos comen', 'ye-waan tla-kwaa''', null from ct_languages where code = 'nhn';
-- nivel 5 · unidad 6: mi día completo
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlanēsi nimēwa', 'amanece y me levanto', 'tla-nee-si ni-mee-wa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Niman nikīsa', 'luego salgo', 'ni-man ni-kii-sa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kwalkān nimāltiā', 'temprano me baño', 'kwal-kaan ni-maal-ti-aa', null from ct_languages where code = 'nhn';
-- nivel 6 · unidad 1: lo que me gusta
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nēchpaktiā', 'me gusta', 'neech-pak-ti-aa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ajmo nēchpaktiā', 'no me gusta', 'a''-mo neech-pak-ti-aa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Mitspaktiā?', '¿te gusta?', 'mits-pak-ti-aa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Senka', 'mucho / muy', 'sen-ka', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Achi', 'un poco', 'a-chi', null from ct_languages where code = 'nhn';
-- nivel 6 · unidad 2: lo que quiero
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tikneki', 'quieres', 'tik-ne-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Kineki', 'quiere', 'ki-ne-ki', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikneki nitlakwās', 'quiero comer', 'nik-ne-ki ni-tla-kwaas', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nikneki nikochis', 'quiero dormir', 'nik-ne-ki ni-ko-chis', null from ct_languages where code = 'nhn';
-- nivel 6 · unidad 3: pedir y ordenar
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Xitlakwā', 'come (tú)', 'shi-tla-kwaa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Xikochi', 'duerme (tú)', 'shi-ko-chi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Xiwālla', 'ven (tú)', 'shi-waal-la', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ximotlāli', 'siéntate', 'shi-mo-tlaa-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nimitstlatlawtiā', 'por favor (lit. te lo pido)', 'ni-mits-tla-tlaw-ti-aa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nimitstlatlawtiā, xiwālla', 'por favor, ven', 'ni-mits-tla-tlaw-ti-aa shi-waal-la', null from ct_languages where code = 'nhn';
-- nivel 6 · unidad 4: más y menos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ok achi', 'más', 'ok a-chi', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ok achi kwalli', 'mejor', 'ok a-chi kwal-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Senka kwalli', 'muy bueno', 'sen-ka kwal-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ajmo kwalli', 'no es bueno', 'a''-mo kwal-li', null from ct_languages where code = 'nhn';
-- nivel 6 · unidad 5: mis gustos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nēchpaktiā ātl', 'me gusta el agua', 'neech-pak-ti-aa aatl', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nēchpaktiā tlaxkalli', 'me gusta la tortilla', 'neech-pak-ti-aa tlash-kal-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Ajmo nēchpaktiā chīlli', 'no me gusta el chile', 'a''-mo neech-pak-ti-aa chiil-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Mitspaktiā etl?', '¿te gusta el frijol?', 'mits-pak-ti-aa etl', null from ct_languages where code = 'nhn';
-- nivel 6 · unidad 6: expresión completa
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Tlen mitspaktiā?', '¿qué te gusta?', 'tlen mits-pak-ti-aa', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nāwatlajtōlli', 'idioma náhuatl', 'naa-wa-tla''-tool-li', null from ct_languages where code = 'nhn';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example)
select id, 'Nēchpaktiā nāwatlajtōlli', 'me gusta el náhuatl', 'neech-pak-ti-aa naa-wa-tla''-tool-li', null from ct_languages where code = 'nhn';

-- ─────────────────────────────────────────────
--  5. rl_unit_vocab — vocabulario por unidad (nuevo + repaso)
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 1
and v.word in ('Kēn tinemi?', 'Kwalli ninemi', 'Īwān tewātl?', 'Ximopanōlti', 'Kwalli', 'Kēn');

-- nivel 1 · unidad 2: despedidas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 2
and v.word in ('Timoittaske', 'Mostla', 'Oksēppa', 'Timoittaske mostla', 'Kwalli');

-- nivel 1 · unidad 3: cómo te llamas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 3
and v.word in ('Kēn motōka?', 'Notōka', 'Motōka', 'Ītōka', 'Newātl', 'Tewātl', 'Yewātl');

-- nivel 1 · unidad 4: agradecer y responder
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 4
and v.word in ('Tlasojkāmati', 'Miak tlasojkāmati', 'Miak', 'Ajmo tlen', 'Ajmo', 'Kēmaj');

-- nivel 1 · unidad 5: cómo me siento
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 5
and v.word in ('Niyōlpāki', 'Tiyōlpāki', 'Yōlpāki', 'Nisiawi', 'Tisiawi', 'Siawi', 'Ninokokoa', 'Kēn tinemi?');

-- nivel 1 · unidad 6: conversación básica
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 6
and v.word in ('Īwān', 'Tlen', 'Kēn tinemi?', 'Kwalli ninemi', 'Īwān tewātl?', 'Kēn motōka?', 'Notōka', 'Tlasojkāmati', 'Timoittaske', 'Niyōlpāki');

-- nivel 2 · unidad 1: pronombres personales
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 1
and v.word in ('Tewān', 'Amewān', 'Yewān', 'Newātl niyōlpāki', 'Tewātl tisiawi', 'Newātl', 'Tewātl', 'Yewātl');

-- nivel 2 · unidad 2: la familia
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 2
and v.word in ('Nonān', 'Notaj', 'Nokonēw', 'Nochān', 'Inin', 'Inin nonān', 'Inin notaj');

-- nivel 2 · unidad 3: cómo es mi familia
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 3
and v.word in ('Chikāwak', 'Wēy', 'Tepitōn', 'Yankwik', 'Notaj chikāwak', 'Nonān kwalli', 'Kwalli', 'Nonān', 'Notaj');

-- nivel 2 · unidad 4: hermanos y amigos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 4
and v.word in ('Noknīw', 'Noāchkāw', 'Noikkāw', 'Telpōchtli', 'Ichpōchtli', 'Inin noknīw', 'Inin');

-- nivel 2 · unidad 5: los abuelos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 5
and v.word in ('Nokōl', 'Nosij', 'Wēwe', 'Ilamatl', 'Tlamatini', 'Nosij tlamatini', 'Nokōl wēwe');

-- nivel 2 · unidad 6: mi familia completa
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 6
and v.word in ('Nikpia', 'Sē', 'Ōme', 'Nokonēwān', 'Nikpia sē noknīw', 'Nikpia ōme nokonēwān', 'Nonān', 'Notaj', 'Īwān');

-- nivel 3 · unidad 1: palabras para preguntar
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 1
and v.word in ('Ākin', 'Kānin', 'Kēmman', 'Tleīka', 'Kēski', 'Tlen', 'Kēn');

-- nivel 3 · unidad 2: preguntas personales
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 2
and v.word in ('Ākin tewātl?', 'Kānin tichānej?', 'Nichānej Tlaxkallān', 'Tlen tikchīwa?', 'Nitekiti', 'Nimomachtiā');

-- nivel 3 · unidad 3: preguntas sobre otros
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 3
and v.word in ('Ākin yewātl?', 'Tlen kichīwa?', 'Kānin chānej?', 'Tekiti', 'Momachtiā', 'Yewātl');

-- nivel 3 · unidad 4: dónde está y qué necesito
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 4
and v.word in ('Nikan', 'Ōmpa', 'Kānin ka?', 'Nikneki', 'Moneki', 'Ātl', 'Tlen tikneki?');

-- nivel 3 · unidad 5: respuestas completas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 5
and v.word in ('Nikan ka', 'Ōmpa ka', 'Nikneki ātl', 'Ajmo nikneki', 'Nikmati', 'Ajmo nikmati', 'Ajmo');

-- nivel 3 · unidad 6: cuántos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 6
and v.word in ('Ēyi', 'Nāwi', 'Mākwīlli', 'Kēski tikneki?', 'Nikneki ōme', 'Kēski', 'Sē', 'Ōme');

-- nivel 4 · unidad 1: hoy, ayer y mañana
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 1
and v.word in ('Āxkān', 'Yālwa', 'Wīptla', 'Tōnalli', 'Yowalli', 'Āxkān nitekiti', 'Mostla');

-- nivel 4 · unidad 2: pasado y futuro
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 2
and v.word in ('Ōnitekit', 'Nitekitis', 'Ōtitekit', 'Titekitis', 'Ōnikochik', 'Nikochis', 'Nitekiti');

-- nivel 4 · unidad 3: ver y verse
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 3
and v.word in ('Nikitta', 'Ōnikittak', 'Nikittas', 'Nimitsitta', 'Ōnimitsittak', 'Yālwa ōnimitsittak', 'Yālwa');

-- nivel 4 · unidad 4: comer, beber e ir
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 4
and v.word in ('Nitlakwā', 'Ōnitlakwaj', 'Nitlakwās', 'Niātli', 'Niyaw', 'Ōniya', 'Niyas');

-- nivel 4 · unidad 5: cuándo y dónde
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 5
and v.word in ('Yālwa ōniya ōmpa', 'Mostla niyas', 'Āxkān nikan nikaj', 'Nikaj', 'Tikaj', 'Ōmpa', 'Nikan', 'Āxkān');

-- nivel 4 · unidad 6: contar lo que pasó
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 6
and v.word in ('Achto', 'Sātepan', 'Niman', 'Achto nitlakwā', 'Sātepan nitekiti', 'Nitlakwā', 'Nitekiti');

-- nivel 5 · unidad 1: por la mañana
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 1
and v.word in ('Nimēwa', 'Nimāltiā', 'Nikīsa', 'Niwāllaw', 'Kwalkān', 'Tlanēsi');

-- nivel 5 · unidad 2: dormir y comer
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 2
and v.word in ('Nikochi', 'Tlaxkalli', 'Etl', 'Chīlli', 'Nikkwā tlaxkalli', 'Nikkwā etl', 'Nitlakwā');

-- nivel 5 · unidad 3: con otras personas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 3
and v.word in ('Titlakwāj', 'Titekitij', 'Nowān', 'Mowān', 'Nitlakwā mowān', 'Nonān īwān newātl titlakwāj', 'Nonān');

-- nivel 5 · unidad 4: mañana, tarde y noche
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 4
and v.word in ('Teōtlak', 'Tlayowa', 'Teōtlak nitekiti', 'Yowalli nikochi', 'Tlanēsi', 'Yowalli', 'Nikochi');

-- nivel 5 · unidad 5: rutinas en plural
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 5
and v.word in ('Tikochij', 'Kochij', 'Tlakwāj', 'Tekitij', 'Tewān tikochij', 'Yewān tlakwāj', 'Tewān', 'Yewān');

-- nivel 5 · unidad 6: mi día completo
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 6
and v.word in ('Tlanēsi nimēwa', 'Niman nikīsa', 'Kwalkān nimāltiā', 'Achto', 'Sātepan', 'Niman', 'Teōtlak nitekiti', 'Yowalli nikochi');

-- nivel 6 · unidad 1: lo que me gusta
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 1
and v.word in ('Nēchpaktiā', 'Ajmo nēchpaktiā', 'Mitspaktiā?', 'Senka', 'Achi');

-- nivel 6 · unidad 2: lo que quiero
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 2
and v.word in ('Tikneki', 'Kineki', 'Nikneki nitlakwās', 'Nikneki nikochis', 'Nikneki', 'Ajmo nikneki');

-- nivel 6 · unidad 3: pedir y ordenar
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 3
and v.word in ('Xitlakwā', 'Xikochi', 'Xiwālla', 'Ximotlāli', 'Nimitstlatlawtiā', 'Nimitstlatlawtiā, xiwālla');

-- nivel 6 · unidad 4: más y menos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 4
and v.word in ('Ok achi', 'Ok achi kwalli', 'Senka kwalli', 'Ajmo kwalli', 'Achi', 'Senka', 'Kwalli');

-- nivel 6 · unidad 5: mis gustos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 5
and v.word in ('Nēchpaktiā ātl', 'Nēchpaktiā tlaxkalli', 'Ajmo nēchpaktiā chīlli', 'Mitspaktiā etl?', 'Ātl', 'Tlaxkalli', 'Chīlli', 'Etl');

-- nivel 6 · unidad 6: expresión completa
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 6
and v.word in ('Tlen mitspaktiā?', 'Nāwatlajtōlli', 'Nēchpaktiā nāwatlajtōlli', 'Nēchpaktiā', 'Nikneki', 'Tlen tikneki?');

-- ─────────────────────────────────────────────
--  6. ejercicios (6 por unidad: 4 opción múltiple + 2 completar)
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo estás?',
       '["Kēn tinemi?"]',
       '["Kēn tinemi?", "Kēn motōka?", "Ximopanōlti", "Timoittaske"]',
       'citlali',
       'Kēn tinemi? pregunta cómo está alguien; literalmente es ¿cómo vives?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy bien',
       '["Kwalli ninemi"]',
       '["Kwalli ninemi", "Īwān tewātl?", "Kēn tinemi?", "Notōka"]',
       'coltzin',
       'Kwalli ninemi responde a Kēn tinemi?: kwalli (bien) + ninemi (yo vivo)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Y tú?',
       '["Īwān tewātl?"]',
       '["Īwān tewātl?", "Kwalli ninemi", "Tlasojkāmati", "Ximopanōlti"]',
       'neza',
       'Īwān (y) + tewātl (tú) devuelve la pregunta',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pase / bienvenido',
       '["Ximopanōlti"]',
       '["Ximopanōlti", "Timoittaske", "Kēn tinemi?", "Kwalli"]',
       'tonatiuh',
       'Ximopanōlti es una invitación respetuosa a pasar',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kēn ______?',
       '["tinemi", "Kēn tinemi?", "Kēn tinemi"]',
       null,
       'xochitl',
       'Ti- marca la segunda persona: tinemi = tú vives',
       20, 'medium',
       '¿Cómo estás?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kwalli ______',
       '["ninemi", "Kwalli ninemi"]',
       null,
       'aquetzalli',
       'Ni- marca la primera persona: ninemi = yo vivo',
       20, 'medium',
       'Estoy bien'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 1;

-- nivel 1 · unidad 2: despedidas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nos vemos',
       '["Timoittaske"]',
       '["Timoittaske", "Ximopanōlti", "Mostla", "Oksēppa"]',
       'yohualli',
       'Timoittaske significa nos veremos o nos vemos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mañana',
       '["Mostla"]',
       '["Mostla", "Oksēppa", "Kwalli", "Kēn"]',
       'citlali',
       'Mostla significa mañana (el día siguiente)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Otra vez',
       '["Oksēppa"]',
       '["Oksēppa", "Mostla", "Miak", "Kēn"]',
       'coltzin',
       'Oksēppa significa otra vez, de nuevo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nos vemos mañana',
       '["Timoittaske mostla"]',
       '["Timoittaske mostla", "Kēn tinemi?", "Kwalli ninemi", "Miak tlasojkāmati"]',
       'neza',
       'Timoittaske (nos vemos) + mostla (mañana)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Timoittaske ______',
       '["mostla", "Timoittaske mostla"]',
       null,
       'tonatiuh',
       'Mostla va después del verbo: timoittaske mostla',
       20, 'medium',
       'Nos vemos mañana'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ mostla',
       '["Timoittaske", "Timoittaske mostla"]',
       null,
       'xochitl',
       'Timoittaske es la despedida para quedar de verse',
       20, 'medium',
       'Nos vemos mañana'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 2;

-- nivel 1 · unidad 3: cómo te llamas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo te llamas?',
       '["Kēn motōka?"]',
       '["Kēn motōka?", "Kēn tinemi?", "Īwān tewātl?", "Notōka"]',
       'aquetzalli',
       'Kēn motōka? pregunta literalmente ¿cómo es tu nombre?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi nombre / me llamo',
       '["Notōka"]',
       '["Notōka", "Motōka", "Ītōka", "Newātl"]',
       'yohualli',
       'No- significa mi: notōka = mi nombre',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tu nombre',
       '["Motōka"]',
       '["Motōka", "Notōka", "Ītōka", "Tewātl"]',
       'citlali',
       'Mo- significa tu: motōka = tu nombre',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo',
       '["Newātl"]',
       '["Newātl", "Tewātl", "Yewātl", "Notōka"]',
       'coltzin',
       'Newātl es el pronombre yo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ Xochitl',
       '["Notōka", "Notōka Xochitl"]',
       null,
       'neza',
       'Para decir tu nombre: notōka + nombre',
       20, 'medium',
       'Me llamo Xochitl'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kēn ______?',
       '["motōka", "Kēn motōka?", "Kēn motōka"]',
       null,
       'tonatiuh',
       'Mo- (tu) + tōka (nombre): motōka',
       20, 'medium',
       '¿Cómo te llamas?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 3;

-- nivel 1 · unidad 4: agradecer y responder
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Gracias',
       '["Tlasojkāmati"]',
       '["Tlasojkāmati", "Timoittaske", "Ximopanōlti", "Ajmo tlen"]',
       'xochitl',
       'Tlasojkāmati es la forma de dar las gracias',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Muchas gracias',
       '["Miak tlasojkāmati"]',
       '["Miak tlasojkāmati", "Ajmo tlen", "Kwalli ninemi", "Tlasojkāmati"]',
       'aquetzalli',
       'Miak (mucho) + tlasojkāmati (gracias)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'De nada',
       '["Ajmo tlen"]',
       '["Ajmo tlen", "Kēmaj", "Miak", "Tlasojkāmati"]',
       'yohualli',
       'Ajmo tlen responde a las gracias; literalmente no es nada',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Sí',
       '["Kēmaj"]',
       '["Kēmaj", "Ajmo", "Kwalli", "Miak"]',
       'citlali',
       'Kēmaj significa sí; la h final es un saltillo (corte de voz)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tlasojkāmati',
       '["Miak", "Miak tlasojkāmati"]',
       null,
       'coltzin',
       'Miak (mucho) va antes de tlasojkāmati',
       20, 'medium',
       'Muchas gracias'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ajmo ______',
       '["tlen", "Ajmo tlen"]',
       null,
       'neza',
       'Ajmo (no) + tlen (qué, nada): ajmo tlen',
       20, 'medium',
       'De nada'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 4;

-- nivel 1 · unidad 5: cómo me siento
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy contento',
       '["Niyōlpāki"]',
       '["Niyōlpāki", "Tiyōlpāki", "Yōlpāki", "Nisiawi"]',
       'tonatiuh',
       'Ni- (yo) + yōlpāki (estar contento)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estás contento',
       '["Tiyōlpāki"]',
       '["Tiyōlpāki", "Niyōlpāki", "Yōlpāki", "Tisiawi"]',
       'xochitl',
       'Ti- (tú) + yōlpāki',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Está cansado (él o ella)',
       '["Siawi"]',
       '["Siawi", "Nisiawi", "Tisiawi", "Yōlpāki"]',
       'aquetzalli',
       'Sin prefijo el verbo habla de él o ella: siawi',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy enfermo',
       '["Ninokokoa"]',
       '["Ninokokoa", "Nisiawi", "Niyōlpāki", "Kwalli ninemi"]',
       'yohualli',
       'Ninokokoa significa estoy enfermo o me siento mal',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______siawi',
       '["Ni", "Nisiawi"]',
       null,
       'citlali',
       'Agrega ni- para hablar de ti mismo: nisiawi',
       20, 'medium',
       'Estoy cansado'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______yōlpāki',
       '["Ti", "Tiyōlpāki"]',
       null,
       'coltzin',
       'Agrega ti- para hablar de la otra persona: tiyōlpāki',
       20, 'medium',
       'Estás contento'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 5;

-- nivel 1 · unidad 6: conversación básica
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Y',
       '["Īwān"]',
       '["Īwān", "Tlen", "Kēn", "Ajmo"]',
       'neza',
       'Īwān une palabras e ideas: y',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Qué',
       '["Tlen"]',
       '["Tlen", "Kēn", "Īwān", "Miak"]',
       'tonatiuh',
       'Tlen pregunta qué',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo estás? Estoy bien, ¿y tú?',
       '["Kēn tinemi? Kwalli ninemi, īwān tewātl?"]',
       '["Kēn tinemi? Kwalli ninemi, īwān tewātl?", "Kēn motōka? Notōka, īwān tewātl?", "Tlasojkāmati, ajmo tlen", "Timoittaske mostla"]',
       'xochitl',
       'Saludo completo: pregunta, respuesta y devolver la pregunta',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me llamo Citlali, estoy contenta',
       '["Notōka Citlali, niyōlpāki"]',
       '["Notōka Citlali, niyōlpāki", "Motōka Citlali, tiyōlpāki", "Ītōka Citlali, yōlpāki", "Notōka Citlali, nisiawi"]',
       'aquetzalli',
       'Notōka (me llamo) + niyōlpāki (estoy contenta)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tlasojkāmati, ______ mostla',
       '["timoittaske", "Tlasojkāmati, timoittaske mostla"]',
       null,
       'yohualli',
       'Despedida completa: tlasojkāmati, timoittaske mostla',
       20, 'medium',
       'Gracias, nos vemos mañana'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kēn ______? Kwalli ninemi',
       '["tinemi", "Kēn tinemi? Kwalli ninemi"]',
       null,
       'citlali',
       'Pregunta con ti- (tú) y respuesta con ni- (yo)',
       20, 'medium',
       '¿Cómo estás? Estoy bien'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 6;

-- nivel 2 · unidad 1: pronombres personales
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nosotros',
       '["Tewān"]',
       '["Newātl", "Yewān", "Yewātl", "Tewān"]',
       'coltzin',
       'Tewān significa nosotros',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ustedes',
       '["Amewān"]',
       '["Nokonēw", "Notaj", "Amewān", "Yewātl"]',
       'neza',
       'Amewān significa ustedes',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ellos',
       '["Yewān"]',
       '["Tewān", "Newātl", "Amewān", "Yewān"]',
       'tonatiuh',
       'Yewān significa ellos / ellas',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo estoy contento(a)',
       '["Newātl niyōlpāki"]',
       '["Newātl niyōlpāki", "Inin noknīw", "Inin notaj", "Nokōl wēwe"]',
       'xochitl',
       'Newātl niyōlpāki significa yo estoy contento(a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ niyōlpāki',
       '["Newātl", "Newātl niyōlpāki"]',
       null,
       'aquetzalli',
       'Newātl niyōlpāki significa yo estoy contento(a)',
       20, 'medium',
       'Yo estoy contento(a)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tewātl ______',
       '["tisiawi", "Tewātl tisiawi"]',
       null,
       'yohualli',
       'Tewātl tisiawi significa tú estás cansado(a)',
       20, 'medium',
       'Tú estás cansado(a)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 1;

-- nivel 2 · unidad 2: la familia
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi mamá',
       '["Nonān"]',
       '["Inin", "Amewān", "Nochān", "Nonān"]',
       'citlali',
       'Nonān significa mi mamá',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi papá',
       '["Notaj"]',
       '["Notaj", "Yewān", "Nokonēw", "Tewān"]',
       'coltzin',
       'Notaj significa mi papá',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hijo(a)',
       '["Nokonēw"]',
       '["Yewān", "Nochān", "Nokonēw", "Amewān"]',
       'neza',
       'Nokonēw significa mi hijo(a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi casa',
       '["Nochān"]',
       '["Yewān", "Inin", "Amewān", "Nochān"]',
       'tonatiuh',
       'Nochān significa mi casa',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ nonān',
       '["Inin", "Inin nonān"]',
       null,
       'xochitl',
       'Inin nonān significa esta es mi mamá',
       20, 'medium',
       'Esta es mi mamá'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Inin ______',
       '["notaj", "Inin notaj"]',
       null,
       'aquetzalli',
       'Inin notaj significa este es mi papá',
       20, 'medium',
       'Este es mi papá'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 2;

-- nivel 2 · unidad 3: cómo es mi familia
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Fuerte',
       '["Chikāwak"]',
       '["Chikāwak", "Kwalli", "Tepitōn", "Nonān"]',
       'yohualli',
       'Chikāwak significa fuerte',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Grande',
       '["Wēy"]',
       '["Tewān", "Kwalli", "Nonān", "Wēy"]',
       'citlali',
       'Wēy significa grande',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pequeño(a)',
       '["Tepitōn"]',
       '["Chikāwak", "Yankwik", "Tewān", "Tepitōn"]',
       'coltzin',
       'Tepitōn significa pequeño(a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nuevo(a)',
       '["Yankwik"]',
       '["Wēy", "Kwalli", "Yankwik", "Amewān"]',
       'neza',
       'Yankwik significa nuevo(a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ chikāwak',
       '["Notaj", "Notaj chikāwak"]',
       null,
       'tonatiuh',
       'Notaj chikāwak significa mi papá es fuerte',
       20, 'medium',
       'Mi papá es fuerte'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nonān ______',
       '["kwalli", "Nonān kwalli"]',
       null,
       'xochitl',
       'Nonān kwalli significa mi mamá es buena',
       20, 'medium',
       'Mi mamá es buena'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 3;

-- nivel 2 · unidad 4: hermanos y amigos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi amigo(a)',
       '["Noknīw"]',
       '["Noknīw", "Yewān", "Inin", "Tewān"]',
       'aquetzalli',
       'Noknīw significa mi amigo(a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hermano mayor',
       '["Noāchkāw"]',
       '["Noāchkāw", "Yewān", "Inin", "Tewān"]',
       'yohualli',
       'Noāchkāw significa mi hermano mayor',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hermano menor',
       '["Noikkāw"]',
       '["Ichpōchtli", "Telpōchtli", "Amewān", "Noikkāw"]',
       'citlali',
       'Noikkāw significa mi hermano menor',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Muchacho',
       '["Telpōchtli"]',
       '["Amewān", "Telpōchtli", "Yewān", "Inin"]',
       'coltzin',
       'Telpōchtli significa muchacho / joven',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ noknīw',
       '["Inin", "Inin noknīw"]',
       null,
       'neza',
       'Inin noknīw significa este es mi amigo',
       20, 'medium',
       'Este es mi amigo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______knīw',
       '["No", "Noknīw"]',
       null,
       'tonatiuh',
       'Noknīw significa mi amigo(a)',
       20, 'medium',
       'Mi amigo(a)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 4;

-- nivel 2 · unidad 5: los abuelos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi abuelo',
       '["Nokōl"]',
       '["Nokōl", "Tewān", "Amewān", "Tlamatini"]',
       'xochitl',
       'Nokōl significa mi abuelo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi abuela',
       '["Nosij"]',
       '["Amewān", "Tewān", "Yewān", "Nosij"]',
       'aquetzalli',
       'Nosij significa mi abuela',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Anciano',
       '["Wēwe"]',
       '["Wēwe", "Nonān", "Yewān", "Nokōl"]',
       'yohualli',
       'Wēwe significa anciano',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Anciana',
       '["Ilamatl"]',
       '["Nosij", "Nonān", "Ilamatl", "Tlamatini"]',
       'citlali',
       'Ilamatl significa anciana',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tlamatini',
       '["Nosij", "Nosij tlamatini"]',
       null,
       'coltzin',
       'Nosij tlamatini significa mi abuela es sabia',
       20, 'medium',
       'Mi abuela es sabia'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nokōl ______',
       '["wēwe", "Nokōl wēwe"]',
       null,
       'neza',
       'Nokōl wēwe significa mi abuelo es anciano',
       20, 'medium',
       'Mi abuelo es anciano'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 5;

-- nivel 2 · unidad 6: mi familia completa
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tengo',
       '["Nikpia"]',
       '["Nikpia", "Sē", "Nokonēwān", "Amewān"]',
       'tonatiuh',
       'Nikpia significa tengo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Uno',
       '["Sē"]',
       '["Nonān", "Nokonēwān", "Nikpia", "Sē"]',
       'xochitl',
       'Sē significa uno',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dos',
       '["Ōme"]',
       '["Amewān", "Notaj", "Ōme", "Sē"]',
       'aquetzalli',
       'Ōme significa dos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mis hijos',
       '["Nokonēwān"]',
       '["Notaj", "Tewān", "Nokonēwān", "Īwān"]',
       'yohualli',
       'Nokonēwān significa mis hijos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ sē noknīw',
       '["Nikpia", "Nikpia sē noknīw"]',
       null,
       'citlali',
       'Nikpia sē noknīw significa tengo un amigo',
       20, 'medium',
       'Tengo un amigo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nikpia ōme ______',
       '["nokonēwān", "Nikpia ōme nokonēwān"]',
       null,
       'coltzin',
       'Nikpia ōme nokonēwān significa tengo dos hijos',
       20, 'medium',
       'Tengo dos hijos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 2 and u.unit_num = 6;

-- nivel 3 · unidad 1: palabras para preguntar
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quién',
       '["Ākin"]',
       '["Kēn", "Ākin", "Nimomachtiā", "Tlen"]',
       'neza',
       'Ākin significa quién',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dónde',
       '["Kānin"]',
       '["Kānin", "Tlen", "Nimomachtiā", "Kēski"]',
       'tonatiuh',
       'Kānin significa dónde',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cuándo',
       '["Kēmman"]',
       '["Kēski", "Kēn", "Kēmman", "Kānin"]',
       'xochitl',
       'Kēmman significa cuándo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Por qué',
       '["Tleīka"]',
       '["Kēski", "Tleīka", "Kānin", "Nitekiti"]',
       'aquetzalli',
       'Tleīka significa por qué',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______kin',
       '["Ā", "Ākin"]',
       null,
       'yohualli',
       'Ākin significa quién',
       20, 'medium',
       'Quién'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ānin',
       '["K", "Kānin"]',
       null,
       'citlali',
       'Kānin significa dónde',
       20, 'medium',
       'Dónde'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 1;

-- nivel 3 · unidad 2: preguntas personales
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajo',
       '["Nitekiti"]',
       '["Nimomachtiā", "Kēmman", "Ākin", "Nitekiti"]',
       'coltzin',
       'Nitekiti significa trabajo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estudio',
       '["Nimomachtiā"]',
       '["Nimomachtiā", "Momachtiā", "Nitekiti", "Tleīka"]',
       'neza',
       'Nimomachtiā significa estudio',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Quién eres tú?',
       '["Ākin tewātl?"]',
       '["Tlen tikchīwa?", "Ākin tewātl?", "Tlen tikneki?", "Kānin tichānej?"]',
       'tonatiuh',
       'Ākin tewātl? significa ¿quién eres tú?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Dónde vives?',
       '["Kānin tichānej?"]',
       '["Kānin tichānej?", "Tlen kichīwa?", "Kānin ka?", "Tlen tikchīwa?"]',
       'xochitl',
       'Kānin tichānej? significa ¿dónde vives?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tewātl?',
       '["Ākin", "Ākin tewātl?"]',
       null,
       'aquetzalli',
       'Ākin tewātl? significa ¿quién eres tú?',
       20, 'medium',
       '¿Quién eres tú?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kānin ______?',
       '["tichānej", "Kānin tichānej?"]',
       null,
       'yohualli',
       'Kānin tichānej? significa ¿dónde vives?',
       20, 'medium',
       '¿Dónde vives?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 2;

-- nivel 3 · unidad 3: preguntas sobre otros
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabaja',
       '["Tekiti"]',
       '["Yewātl", "Nitekiti", "Kēmman", "Tekiti"]',
       'citlali',
       'Tekiti significa trabaja',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estudia',
       '["Momachtiā"]',
       '["Tleīka", "Yewātl", "Momachtiā", "Tekiti"]',
       'coltzin',
       'Momachtiā significa estudia',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Quién es él',
       '["Ākin yewātl?"]',
       '["Kānin ka?", "Ākin yewātl?", "Tlen tikchīwa?", "Tlen tikneki?"]',
       'neza',
       'Ākin yewātl? significa ¿quién es él / ella?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Qué hace él',
       '["Tlen kichīwa?"]',
       '["Nichānej Tlaxkallān", "Tlen kichīwa?", "Tlen tikchīwa?", "Ākin tewātl?"]',
       'tonatiuh',
       'Tlen kichīwa? significa ¿qué hace él / ella?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ yewātl?',
       '["Ākin", "Ākin yewātl?"]',
       null,
       'xochitl',
       'Ākin yewātl? significa ¿quién es él / ella?',
       20, 'medium',
       '¿Quién es él'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tlen ______?',
       '["kichīwa", "Tlen kichīwa?"]',
       null,
       'aquetzalli',
       'Tlen kichīwa? significa ¿qué hace él / ella?',
       20, 'medium',
       '¿Qué hace él'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 3;

-- nivel 3 · unidad 4: dónde está y qué necesito
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Aquí',
       '["Nikan"]',
       '["Nikan", "Kānin", "Moneki", "Nikneki"]',
       'yohualli',
       'Nikan significa aquí',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Allá',
       '["Ōmpa"]',
       '["Tleīka", "Ōmpa", "Kēmman", "Nikan"]',
       'citlali',
       'Ōmpa significa allá',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero',
       '["Nikneki"]',
       '["Nikneki", "Ōmpa", "Kānin", "Moneki"]',
       'coltzin',
       'Nikneki significa quiero / necesito',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Se necesita',
       '["Moneki"]',
       '["Moneki", "Ākin", "Ōmpa", "Ātl"]',
       'neza',
       'Moneki significa se necesita',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ ka?',
       '["Kānin", "Kānin ka?"]',
       null,
       'tonatiuh',
       'Kānin ka? significa ¿dónde está?',
       20, 'medium',
       '¿Dónde está?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tlen ______?',
       '["tikneki", "Tlen tikneki?"]',
       null,
       'xochitl',
       'Tlen tikneki? significa ¿qué quieres?',
       20, 'medium',
       '¿Qué quieres?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 4;

-- nivel 3 · unidad 5: respuestas completas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Sé',
       '["Nikmati"]',
       '["Nimomachtiā", "Tleīka", "Nikmati", "Ajmo"]',
       'aquetzalli',
       'Nikmati significa sé / lo sé',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Aquí está',
       '["Nikan ka"]',
       '["Nikan ka", "Ajmo nikmati", "Ōmpa ka", "Nichānej Tlaxkallān"]',
       'yohualli',
       'Nikan ka significa aquí está',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Allá está',
       '["Ōmpa ka"]',
       '["Ākin tewātl?", "Kānin tichānej?", "Ōmpa ka", "Nichānej Tlaxkallān"]',
       'citlali',
       'Ōmpa ka significa allá está',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero agua',
       '["Nikneki ātl"]',
       '["Tlen tikchīwa?", "Ākin tewātl?", "Nikneki ātl", "Ajmo nikneki"]',
       'coltzin',
       'Nikneki ātl significa quiero agua',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ ka',
       '["Nikan", "Nikan ka"]',
       null,
       'neza',
       'Nikan ka significa aquí está',
       20, 'medium',
       'Aquí está'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ōmpa ______',
       '["ka", "Ōmpa ka"]',
       null,
       'tonatiuh',
       'Ōmpa ka significa allá está',
       20, 'medium',
       'Allá está'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 5;

-- nivel 3 · unidad 6: cuántos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tres',
       '["Ēyi"]',
       '["Sē", "Ēyi", "Kēski", "Ōme"]',
       'xochitl',
       'Ēyi significa tres',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cuatro',
       '["Nāwi"]',
       '["Kānin", "Kēski", "Mākwīlli", "Nāwi"]',
       'aquetzalli',
       'Nāwi significa cuatro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cinco',
       '["Mākwīlli"]',
       '["Nāwi", "Mākwīlli", "Ēyi", "Ākin"]',
       'yohualli',
       'Mākwīlli significa cinco',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cuántos quieres?',
       '["Kēski tikneki?"]',
       '["Ākin tewātl?", "Kēski tikneki?", "Kānin tichānej?", "Tlen tikchīwa?"]',
       'citlali',
       'Kēski tikneki? significa ¿cuántos quieres?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tikneki?',
       '["Kēski", "Kēski tikneki?"]',
       null,
       'coltzin',
       'Kēski tikneki? significa ¿cuántos quieres?',
       20, 'medium',
       '¿Cuántos quieres?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nikneki ______',
       '["ōme", "Nikneki ōme"]',
       null,
       'neza',
       'Nikneki ōme significa quiero dos',
       20, 'medium',
       'Quiero dos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 3 and u.unit_num = 6;

-- nivel 4 · unidad 1: hoy, ayer y mañana
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hoy',
       '["Āxkān"]',
       '["Wīptla", "Āxkān", "Mostla", "Tōnalli"]',
       'tonatiuh',
       'Āxkān significa hoy / ahora',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ayer',
       '["Yālwa"]',
       '["Āxkān", "Yowalli", "Yālwa", "Tōnalli"]',
       'xochitl',
       'Yālwa significa ayer',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pasado mañana',
       '["Wīptla"]',
       '["Yālwa", "Āxkān", "Wīptla", "Ōtitekit"]',
       'aquetzalli',
       'Wīptla significa pasado mañana',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Día',
       '["Tōnalli"]',
       '["Yowalli", "Wīptla", "Ōnitekit", "Tōnalli"]',
       'yohualli',
       'Tōnalli significa día / sol',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ nitekiti',
       '["Āxkān", "Āxkān nitekiti"]',
       null,
       'citlali',
       'Āxkān nitekiti significa hoy trabajo',
       20, 'medium',
       'Hoy trabajo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______xkān',
       '["Ā", "Āxkān"]',
       null,
       'coltzin',
       'Āxkān significa hoy / ahora',
       20, 'medium',
       'Hoy'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 1;

-- nivel 4 · unidad 2: pasado y futuro
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajé',
       '["Ōnitekit"]',
       '["Ōnikochik", "Ōnitekit", "Nikochis", "Yālwa"]',
       'neza',
       'Ōnitekit significa trabajé',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajaré',
       '["Nitekitis"]',
       '["Nitekitis", "Nikochis", "Nitekiti", "Āxkān"]',
       'tonatiuh',
       'Nitekitis significa trabajaré',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajaste',
       '["Ōtitekit"]',
       '["Ōnitekit", "Nitekiti", "Ōtitekit", "Yālwa"]',
       'xochitl',
       'Ōtitekit significa trabajaste',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajarás',
       '["Titekitis"]',
       '["Yālwa", "Ōtitekit", "Nitekiti", "Titekitis"]',
       'aquetzalli',
       'Titekitis significa trabajarás',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______itekit',
       '["Ōn", "Ōnitekit"]',
       null,
       'yohualli',
       'Ōnitekit significa trabajé',
       20, 'medium',
       'Trabajé'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______tekitis',
       '["Ni", "Nitekitis"]',
       null,
       'citlali',
       'Nitekitis significa trabajaré',
       20, 'medium',
       'Trabajaré'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 2;

-- nivel 4 · unidad 3: ver y verse
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lo',
       '["Nikitta"]',
       '["Tōnalli", "Nimitsitta", "Nikitta", "Wīptla"]',
       'coltzin',
       'Nikitta significa lo / la veo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lo',
       '["Ōnikittak"]',
       '["Ōnimitsittak", "Ōnitekit", "Wīptla", "Ōnikittak"]',
       'neza',
       'Ōnikittak significa lo / la vi',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lo',
       '["Nikittas"]',
       '["Ōnitekit", "Yālwa", "Nikittas", "Wīptla"]',
       'tonatiuh',
       'Nikittas significa lo / la veré',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Te veo',
       '["Nimitsitta"]',
       '["Tōnalli", "Nimitsitta", "Nikittas", "Ōnimitsittak"]',
       'xochitl',
       'Nimitsitta significa te veo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ ōnimitsittak',
       '["Yālwa", "Yālwa ōnimitsittak"]',
       null,
       'aquetzalli',
       'Yālwa ōnimitsittak significa ayer te vi',
       20, 'medium',
       'Ayer te vi'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______kitta',
       '["Ni", "Nikitta"]',
       null,
       'yohualli',
       'Nikitta significa lo / la veo',
       20, 'medium',
       'Lo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 3;

-- nivel 4 · unidad 4: comer, beber e ir
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Como',
       '["Nitlakwā"]',
       '["Nitlakwās", "Niyas", "Nitlakwā", "Āxkān"]',
       'citlali',
       'Nitlakwā significa como',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comí',
       '["Ōnitlakwaj"]',
       '["Nitlakwās", "Niātli", "Ōnitlakwaj", "Āxkān"]',
       'coltzin',
       'Ōnitlakwaj significa comí',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comeré',
       '["Nitlakwās"]',
       '["Nitlakwās", "Yālwa", "Ōniya", "Niyaw"]',
       'neza',
       'Nitlakwās significa comeré',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bebo',
       '["Niātli"]',
       '["Nitlakwās", "Niyas", "Ōniya", "Niātli"]',
       'tonatiuh',
       'Niātli significa bebo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______tlakwā',
       '["Ni", "Nitlakwā"]',
       null,
       'xochitl',
       'Nitlakwā significa como',
       20, 'medium',
       'Como'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______itlakwaj',
       '["Ōn", "Ōnitlakwaj"]',
       null,
       'aquetzalli',
       'Ōnitlakwaj significa comí',
       20, 'medium',
       'Comí'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 4;

-- nivel 4 · unidad 5: cuándo y dónde
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy',
       '["Nikaj"]',
       '["Yālwa", "Wīptla", "Nikaj", "Nikan"]',
       'yohualli',
       'Nikaj significa estoy',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estás',
       '["Tikaj"]',
       '["Nikaj", "Tikaj", "Yowalli", "Āxkān"]',
       'citlali',
       'Tikaj significa estás',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ayer fui allá',
       '["Yālwa ōniya ōmpa"]',
       '["Yālwa ōniya ōmpa", "Āxkān nitekiti", "Yālwa ōnimitsittak", "Sātepan nitekiti"]',
       'coltzin',
       'Yālwa ōniya ōmpa significa ayer fui allá',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mañana iré',
       '["Mostla niyas"]',
       '["Mostla niyas", "Sātepan nitekiti", "Āxkān nitekiti", "Āxkān nikan nikaj"]',
       'neza',
       'Mostla niyas significa mañana iré',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ ōniya ōmpa',
       '["Yālwa", "Yālwa ōniya ōmpa"]',
       null,
       'tonatiuh',
       'Yālwa ōniya ōmpa significa ayer fui allá',
       20, 'medium',
       'Ayer fui allá'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mostla ______',
       '["niyas", "Mostla niyas"]',
       null,
       'xochitl',
       'Mostla niyas significa mañana iré',
       20, 'medium',
       'Mañana iré'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 5;

-- nivel 4 · unidad 6: contar lo que pasó
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Primero',
       '["Achto"]',
       '["Tōnalli", "Yālwa", "Achto", "Wīptla"]',
       'aquetzalli',
       'Achto significa primero',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Después',
       '["Sātepan"]',
       '["Nitekiti", "Niman", "Wīptla", "Sātepan"]',
       'yohualli',
       'Sātepan significa después',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Luego',
       '["Niman"]',
       '["Sātepan", "Yālwa", "Achto", "Niman"]',
       'citlali',
       'Niman significa luego / enseguida',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Primero como',
       '["Achto nitlakwā"]',
       '["Mostla niyas", "Yālwa ōnimitsittak", "Āxkān nitekiti", "Achto nitlakwā"]',
       'coltzin',
       'Achto nitlakwā significa primero como',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ nitlakwā',
       '["Achto", "Achto nitlakwā"]',
       null,
       'neza',
       'Achto nitlakwā significa primero como',
       20, 'medium',
       'Primero como'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Sātepan ______',
       '["nitekiti", "Sātepan nitekiti"]',
       null,
       'tonatiuh',
       'Sātepan nitekiti significa después trabajo',
       20, 'medium',
       'Después trabajo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 4 and u.unit_num = 6;

-- nivel 5 · unidad 1: por la mañana
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me levanto',
       '["Nimēwa"]',
       '["Etl", "Nimēwa", "Tlanēsi", "Nimāltiā"]',
       'xochitl',
       'Nimēwa significa me levanto',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me baño',
       '["Nimāltiā"]',
       '["Nimāltiā", "Nimēwa", "Nikīsa", "Etl"]',
       'aquetzalli',
       'Nimāltiā significa me baño',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Salgo',
       '["Nikīsa"]',
       '["Nimēwa", "Nikochi", "Nikīsa", "Tlanēsi"]',
       'yohualli',
       'Nikīsa significa salgo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Vengo',
       '["Niwāllaw"]',
       '["Nikīsa", "Tlanēsi", "Niwāllaw", "Etl"]',
       'citlali',
       'Niwāllaw significa vengo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______mēwa',
       '["Ni", "Nimēwa"]',
       null,
       'coltzin',
       'Nimēwa significa me levanto',
       20, 'medium',
       'Me levanto'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______māltiā',
       '["Ni", "Nimāltiā"]',
       null,
       'neza',
       'Nimāltiā significa me baño',
       20, 'medium',
       'Me baño'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 1;

-- nivel 5 · unidad 2: dormir y comer
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duermo',
       '["Nikochi"]',
       '["Nikīsa", "Nitlakwā", "Nimāltiā", "Nikochi"]',
       'tonatiuh',
       'Nikochi significa duermo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tortilla',
       '["Tlaxkalli"]',
       '["Nimēwa", "Tlaxkalli", "Chīlli", "Nikīsa"]',
       'xochitl',
       'Tlaxkalli significa tortilla',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Frijol',
       '["Etl"]',
       '["Nimēwa", "Niwāllaw", "Etl", "Chīlli"]',
       'aquetzalli',
       'Etl significa frijol',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Chile',
       '["Chīlli"]',
       '["Nimēwa", "Nimāltiā", "Tlaxkalli", "Chīlli"]',
       'yohualli',
       'Chīlli significa chile',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tlaxkalli',
       '["Nikkwā", "Nikkwā tlaxkalli"]',
       null,
       'citlali',
       'Nikkwā tlaxkalli significa como tortilla',
       20, 'medium',
       'Como tortilla'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nikkwā ______',
       '["etl", "Nikkwā etl"]',
       null,
       'coltzin',
       'Nikkwā etl significa como frijol',
       20, 'medium',
       'Como frijol'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 2;

-- nivel 5 · unidad 3: con otras personas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comemos',
       '["Titlakwāj"]',
       '["Nowān", "Titlakwāj", "Mowān", "Nimāltiā"]',
       'neza',
       'Titlakwāj significa comemos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajamos',
       '["Titekitij"]',
       '["Mowān", "Titlakwāj", "Titekitij", "Niwāllaw"]',
       'tonatiuh',
       'Titekitij significa trabajamos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Conmigo',
       '["Nowān"]',
       '["Nikīsa", "Nowān", "Nimēwa", "Mowān"]',
       'xochitl',
       'Nowān significa conmigo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Contigo',
       '["Mowān"]',
       '["Nimāltiā", "Nikīsa", "Nonān", "Mowān"]',
       'aquetzalli',
       'Mowān significa contigo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ mowān',
       '["Nitlakwā", "Nitlakwā mowān"]',
       null,
       'yohualli',
       'Nitlakwā mowān significa como contigo',
       20, 'medium',
       'Como contigo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nonān īwān newātl ______',
       '["titlakwāj", "Nonān īwān newātl titlakwāj"]',
       null,
       'citlali',
       'Nonān īwān newātl titlakwāj significa mi mamá y yo comemos',
       20, 'medium',
       'Mi mamá y yo comemos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 3;

-- nivel 5 · unidad 4: mañana, tarde y noche
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tarde',
       '["Teōtlak"]',
       '["Nimāltiā", "Nikochi", "Teōtlak", "Niwāllaw"]',
       'coltzin',
       'Teōtlak significa tarde',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Anochece',
       '["Tlayowa"]',
       '["Nikochi", "Tlayowa", "Tlanēsi", "Nikīsa"]',
       'neza',
       'Tlayowa significa anochece',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'En la tarde trabajo',
       '["Teōtlak nitekiti"]',
       '["Teōtlak nitekiti", "Nitlakwā mowān", "Nikkwā etl", "Tlanēsi nimēwa"]',
       'tonatiuh',
       'Teōtlak nitekiti significa en la tarde trabajo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'En la noche duermo',
       '["Yowalli nikochi"]',
       '["Nikkwā etl", "Yowalli nikochi", "Nikkwā tlaxkalli", "Yewān tlakwāj"]',
       'xochitl',
       'Yowalli nikochi significa en la noche duermo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ nitekiti',
       '["Teōtlak", "Teōtlak nitekiti"]',
       null,
       'aquetzalli',
       'Teōtlak nitekiti significa en la tarde trabajo',
       20, 'medium',
       'En la tarde trabajo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Yowalli ______',
       '["nikochi", "Yowalli nikochi"]',
       null,
       'yohualli',
       'Yowalli nikochi significa en la noche duermo',
       20, 'medium',
       'En la noche duermo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 4;

-- nivel 5 · unidad 5: rutinas en plural
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dormimos',
       '["Tikochij"]',
       '["Tikochij", "Nimēwa", "Nimāltiā", "Tekitij"]',
       'citlali',
       'Tikochij significa dormimos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duermen',
       '["Kochij"]',
       '["Kochij", "Tlakwāj", "Nikīsa", "Tewān"]',
       'coltzin',
       'Kochij significa duermen',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comen',
       '["Tlakwāj"]',
       '["Tlakwāj", "Tikochij", "Nimēwa", "Nimāltiā"]',
       'neza',
       'Tlakwāj significa comen',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajan',
       '["Tekitij"]',
       '["Nikīsa", "Yewān", "Tekitij", "Kochij"]',
       'tonatiuh',
       'Tekitij significa trabajan',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tikochij',
       '["Tewān", "Tewān tikochij"]',
       null,
       'xochitl',
       'Tewān tikochij significa nosotros dormimos',
       20, 'medium',
       'Nosotros dormimos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Yewān ______',
       '["tlakwāj", "Yewān tlakwāj"]',
       null,
       'aquetzalli',
       'Yewān tlakwāj significa ellos comen',
       20, 'medium',
       'Ellos comen'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 5;

-- nivel 5 · unidad 6: mi día completo
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Amanece y me levanto',
       '["Tlanēsi nimēwa"]',
       '["Tlanēsi nimēwa", "Niman nikīsa", "Teōtlak nitekiti", "Nikkwā tlaxkalli"]',
       'yohualli',
       'Tlanēsi nimēwa significa amanece y me levanto',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Luego salgo',
       '["Niman nikīsa"]',
       '["Niman nikīsa", "Nitlakwā mowān", "Tlanēsi nimēwa", "Yowalli nikochi"]',
       'citlali',
       'Niman nikīsa significa luego salgo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Temprano me baño',
       '["Kwalkān nimāltiā"]',
       '["Nikkwā etl", "Kwalkān nimāltiā", "Tlanēsi nimēwa", "Nonān īwān newātl titlakwāj"]',
       'coltzin',
       'Kwalkān nimāltiā significa temprano me baño',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Primero',
       '["Achto"]',
       '["Niwāllaw", "Kwalkān", "Achto", "Nimēwa"]',
       'neza',
       'Achto significa primero',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ nimēwa',
       '["Tlanēsi", "Tlanēsi nimēwa"]',
       null,
       'tonatiuh',
       'Tlanēsi nimēwa significa amanece y me levanto',
       20, 'medium',
       'Amanece y me levanto'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Niman ______',
       '["nikīsa", "Niman nikīsa"]',
       null,
       'xochitl',
       'Niman nikīsa significa luego salgo',
       20, 'medium',
       'Luego salgo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 5 and u.unit_num = 6;

-- nivel 6 · unidad 1: lo que me gusta
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me gusta',
       '["Nēchpaktiā"]',
       '["Xiwālla", "Achi", "Nēchpaktiā", "Mitspaktiā?"]',
       'aquetzalli',
       'Nēchpaktiā significa me gusta',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Te gusta?',
       '["Mitspaktiā?"]',
       '["Xiwālla", "Mitspaktiā?", "Xikochi", "Tikneki"]',
       'yohualli',
       'Mitspaktiā? significa ¿te gusta?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mucho',
       '["Senka"]',
       '["Mitspaktiā?", "Nēchpaktiā", "Xikochi", "Senka"]',
       'citlali',
       'Senka significa mucho / muy',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Un poco',
       '["Achi"]',
       '["Achi", "Xitlakwā", "Nēchpaktiā", "Mitspaktiā?"]',
       'coltzin',
       'Achi significa un poco',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ nēchpaktiā',
       '["Ajmo", "Ajmo nēchpaktiā"]',
       null,
       'neza',
       'Ajmo nēchpaktiā significa no me gusta',
       20, 'medium',
       'No me gusta'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______chpaktiā',
       '["Nē", "Nēchpaktiā"]',
       null,
       'tonatiuh',
       'Nēchpaktiā significa me gusta',
       20, 'medium',
       'Me gusta'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 1;

-- nivel 6 · unidad 2: lo que quiero
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quieres',
       '["Tikneki"]',
       '["Senka", "Tikneki", "Kineki", "Achi"]',
       'xochitl',
       'Tikneki significa quieres',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiere',
       '["Kineki"]',
       '["Xikochi", "Kineki", "Nēchpaktiā", "Nikneki"]',
       'aquetzalli',
       'Kineki significa quiere',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero comer',
       '["Nikneki nitlakwās"]',
       '["Ajmo kwalli", "Ajmo nēchpaktiā", "Ok achi kwalli", "Nikneki nitlakwās"]',
       'yohualli',
       'Nikneki nitlakwās significa quiero comer',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero dormir',
       '["Nikneki nikochis"]',
       '["Senka kwalli", "Nikneki nikochis", "Ajmo nēchpaktiā", "Nikneki nitlakwās"]',
       'citlali',
       'Nikneki nikochis significa quiero dormir',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ nitlakwās',
       '["Nikneki", "Nikneki nitlakwās"]',
       null,
       'coltzin',
       'Nikneki nitlakwās significa quiero comer',
       20, 'medium',
       'Quiero comer'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nikneki ______',
       '["nikochis", "Nikneki nikochis"]',
       null,
       'neza',
       'Nikneki nikochis significa quiero dormir',
       20, 'medium',
       'Quiero dormir'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 2;

-- nivel 6 · unidad 3: pedir y ordenar
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Come (tú)',
       '["Xitlakwā"]',
       '["Xitlakwā", "Nēchpaktiā", "Mitspaktiā?", "Ximotlāli"]',
       'tonatiuh',
       'Xitlakwā significa come (tú)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duerme (tú)',
       '["Xikochi"]',
       '["Xikochi", "Ximotlāli", "Mitspaktiā?", "Senka"]',
       'xochitl',
       'Xikochi significa duerme (tú)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ven (tú)',
       '["Xiwālla"]',
       '["Ximotlāli", "Mitspaktiā?", "Senka", "Xiwālla"]',
       'aquetzalli',
       'Xiwālla significa ven (tú)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Siéntate',
       '["Ximotlāli"]',
       '["Ximotlāli", "Nimitstlatlawtiā", "Xiwālla", "Xitlakwā"]',
       'yohualli',
       'Ximotlāli significa siéntate',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______, xiwālla',
       '["Nimitstlatlawtiā", "Nimitstlatlawtiā, xiwālla"]',
       null,
       'citlali',
       'Nimitstlatlawtiā, xiwālla significa por favor, ven',
       20, 'medium',
       'Por favor, ven'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______tlakwā',
       '["Xi", "Xitlakwā"]',
       null,
       'coltzin',
       'Xitlakwā significa come (tú)',
       20, 'medium',
       'Come (tú)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 3;

-- nivel 6 · unidad 4: más y menos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Más',
       '["Ok achi"]',
       '["Ajmo kwalli", "Ok achi", "Ajmo nēchpaktiā", "Nimitstlatlawtiā, xiwālla"]',
       'neza',
       'Ok achi significa más',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mejor',
       '["Ok achi kwalli"]',
       '["Ajmo nēchpaktiā", "Ok achi", "Nimitstlatlawtiā, xiwālla", "Ok achi kwalli"]',
       'tonatiuh',
       'Ok achi kwalli significa mejor',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Muy bueno',
       '["Senka kwalli"]',
       '["Senka kwalli", "Ok achi", "Nēchpaktiā ātl", "Nikneki nitlakwās"]',
       'xochitl',
       'Senka kwalli significa muy bueno',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No es bueno',
       '["Ajmo kwalli"]',
       '["Nikneki nikochis", "Ok achi kwalli", "Senka kwalli", "Ajmo kwalli"]',
       'aquetzalli',
       'Ajmo kwalli significa no es bueno',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ achi',
       '["Ok", "Ok achi"]',
       null,
       'yohualli',
       'Ok achi significa más',
       20, 'medium',
       'Más'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ok achi ______',
       '["kwalli", "Ok achi kwalli"]',
       null,
       'citlali',
       'Ok achi kwalli significa mejor',
       20, 'medium',
       'Mejor'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 4;

-- nivel 6 · unidad 5: mis gustos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me gusta el agua',
       '["Nēchpaktiā ātl"]',
       '["Nikneki nitlakwās", "Nēchpaktiā ātl", "Nimitstlatlawtiā, xiwālla", "Ok achi"]',
       'coltzin',
       'Nēchpaktiā ātl significa me gusta el agua',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me gusta la tortilla',
       '["Nēchpaktiā tlaxkalli"]',
       '["Nēchpaktiā ātl", "Ok achi", "Nēchpaktiā tlaxkalli", "Ajmo nēchpaktiā"]',
       'neza',
       'Nēchpaktiā tlaxkalli significa me gusta la tortilla',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No me gusta el chile',
       '["Ajmo nēchpaktiā chīlli"]',
       '["Ajmo nēchpaktiā chīlli", "Mitspaktiā etl?", "Nēchpaktiā tlaxkalli", "Nikneki nitlakwās"]',
       'tonatiuh',
       'Ajmo nēchpaktiā chīlli significa no me gusta el chile',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Te gusta el frijol?',
       '["Mitspaktiā etl?"]',
       '["Mitspaktiā etl?", "Nikneki nikochis", "Ajmo nēchpaktiā chīlli", "Nikneki nitlakwās"]',
       'xochitl',
       'Mitspaktiā etl? significa ¿te gusta el frijol?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ ātl',
       '["Nēchpaktiā", "Nēchpaktiā ātl"]',
       null,
       'aquetzalli',
       'Nēchpaktiā ātl significa me gusta el agua',
       20, 'medium',
       'Me gusta el agua'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nēchpaktiā ______',
       '["tlaxkalli", "Nēchpaktiā tlaxkalli"]',
       null,
       'yohualli',
       'Nēchpaktiā tlaxkalli significa me gusta la tortilla',
       20, 'medium',
       'Me gusta la tortilla'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 5;

-- nivel 6 · unidad 6: expresión completa
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Idioma náhuatl',
       '["Nāwatlajtōlli"]',
       '["Achi", "Nāwatlajtōlli", "Nikneki", "Senka"]',
       'citlali',
       'Nāwatlajtōlli significa idioma náhuatl',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Qué te gusta?',
       '["Tlen mitspaktiā?"]',
       '["Ajmo nēchpaktiā", "Nimitstlatlawtiā, xiwālla", "Ok achi", "Tlen mitspaktiā?"]',
       'coltzin',
       'Tlen mitspaktiā? significa ¿qué te gusta?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me gusta el náhuatl',
       '["Nēchpaktiā nāwatlajtōlli"]',
       '["Ok achi", "Ajmo nēchpaktiā", "Nēchpaktiā nāwatlajtōlli", "Nikneki nikochis"]',
       'neza',
       'Nēchpaktiā nāwatlajtōlli significa me gusta el náhuatl',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me gusta',
       '["Nēchpaktiā"]',
       '["Senka", "Nikneki", "Nēchpaktiā", "Tikneki"]',
       'tonatiuh',
       'Nēchpaktiā significa me gusta',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ mitspaktiā?',
       '["Tlen", "Tlen mitspaktiā?"]',
       null,
       'xochitl',
       'Tlen mitspaktiā? significa ¿qué te gusta?',
       20, 'medium',
       '¿Qué te gusta?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nēchpaktiā ______',
       '["nāwatlajtōlli", "Nēchpaktiā nāwatlajtōlli"]',
       null,
       'aquetzalli',
       'Nēchpaktiā nāwatlajtōlli significa me gusta el náhuatl',
       20, 'medium',
       'Me gusta el náhuatl'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nhn' and l.level_num = 6 and u.unit_num = 6;

-- ─────────────────────────────────────────────
--  7. sistema de escritura
-- ─────────────────────────────────────────────
insert into ct_writing_systems (language_id, system_type, system_name, description, characters, notes)
select id, 'syllabary', 'alfabeto moderno',
       'Ortografía moderna con macrones para la vocal larga. Borrador pendiente de validar con hablantes de la variante.',
       '[
    {
        "type": "vowel",
        "letter": "a",
        "pronunciation": "a",
        "syllables": {
            "a": "a",
            "e": null,
            "i": null,
            "o": null
        },
        "example": "Ajmo"
    },
    {
        "type": "vowel",
        "letter": "e",
        "pronunciation": "e",
        "syllables": {
            "a": null,
            "e": "e",
            "i": null,
            "o": null
        },
        "example": "Etl"
    },
    {
        "type": "vowel",
        "letter": "i",
        "pronunciation": "i",
        "syllables": {
            "a": null,
            "e": null,
            "i": "i",
            "o": null
        },
        "example": "Inin"
    },
    {
        "type": "vowel",
        "letter": "o",
        "pronunciation": "o",
        "syllables": {
            "a": null,
            "e": null,
            "i": null,
            "o": "o"
        },
        "example": "Oksēppa"
    },
    {
        "type": "digraph",
        "letter": "ch",
        "pronunciation": "ch",
        "syllables": {
            "a": "cha",
            "e": "che",
            "i": "chi",
            "o": "cho",
            "u": null
        },
        "example": "Chikāwak"
    },
    {
        "type": "consonant",
        "letter": "j",
        "pronunciation": "h",
        "hint": "Al final de sílaba es un corte de voz o una h suave: tlajtoli",
        "syllables": {},
        "example": "Tlasojkāmati"
    },
    {
        "type": "consonant",
        "letter": "k",
        "pronunciation": "k",
        "syllables": {
            "a": "ka",
            "e": "ke",
            "i": "ki",
            "o": "ko"
        },
        "example": "Kēn"
    },
    {
        "type": "digraph",
        "letter": "kw",
        "pronunciation": "kw",
        "syllables": {
            "a": "kwa",
            "e": "kwe",
            "i": "kwi",
            "o": "kwo",
            "u": null
        },
        "example": "Kwalli"
    },
    {
        "type": "consonant",
        "letter": "l",
        "pronunciation": "l",
        "syllables": {
            "a": "la",
            "e": "le",
            "i": "li",
            "o": "lo"
        },
        "example": "Ximopanōlti"
    },
    {
        "type": "consonant",
        "letter": "m",
        "pronunciation": "m",
        "syllables": {
            "a": "ma",
            "e": "me",
            "i": "mi",
            "o": "mo"
        },
        "example": "Mostla"
    },
    {
        "type": "consonant",
        "letter": "n",
        "pronunciation": "n",
        "syllables": {
            "a": "na",
            "e": "ne",
            "i": "ni",
            "o": "no"
        },
        "example": "Notōka"
    },
    {
        "type": "consonant",
        "letter": "p",
        "pronunciation": "p",
        "syllables": {
            "a": "pa",
            "e": "pe",
            "i": "pi",
            "o": "po"
        },
        "example": "Ximopanōlti"
    },
    {
        "type": "consonant",
        "letter": "s",
        "pronunciation": "s",
        "syllables": {
            "a": "sa",
            "e": "se",
            "i": "si",
            "o": "so"
        },
        "example": "Siawi"
    },
    {
        "type": "consonant",
        "letter": "t",
        "pronunciation": "t",
        "syllables": {
            "a": "ta",
            "e": "te",
            "i": "ti",
            "o": "to"
        },
        "example": "Timoittaske"
    },
    {
        "type": "digraph",
        "letter": "tl",
        "pronunciation": "tl",
        "hint": "Un solo sonido, como en «tlapalería»",
        "syllables": {
            "a": "tla",
            "e": "tle",
            "i": "tli",
            "o": "tlo",
            "u": null
        },
        "example": "Tlasojkāmati"
    },
    {
        "type": "digraph",
        "letter": "ts",
        "pronunciation": "ts",
        "syllables": {
            "a": "tsa",
            "e": "tse",
            "i": "tsi",
            "o": "tso",
            "u": null
        },
        "example": "Nimitsitta"
    },
    {
        "type": "consonant",
        "letter": "w",
        "pronunciation": "w",
        "syllables": {
            "a": "wa",
            "e": "we",
            "i": "wi",
            "o": "wo"
        },
        "example": "Wēy"
    },
    {
        "type": "consonant",
        "letter": "x",
        "pronunciation": "sh",
        "syllables": {
            "a": "xa (sha)",
            "e": "xe (she)",
            "i": "xi (shi)",
            "o": "xo (sho)"
        },
        "example": "Ximopanōlti"
    },
    {
        "type": "consonant",
        "letter": "y",
        "pronunciation": "y",
        "syllables": {
            "a": "ya",
            "e": "ye",
            "i": "yi",
            "o": "yo"
        },
        "example": "Yewātl"
    },
    {
        "type": "longVowel",
        "letter": "ā",
        "pronunciation": "aa",
        "hint": "La a se alarga: aa",
        "syllables": {
            "a": "ā (aa)"
        },
        "example": "Newātl"
    },
    {
        "type": "longVowel",
        "letter": "ē",
        "pronunciation": "ee",
        "hint": "La e se alarga: ee",
        "syllables": {
            "e": "ē (ee)"
        },
        "example": "Kēn"
    },
    {
        "type": "longVowel",
        "letter": "ī",
        "pronunciation": "ii",
        "hint": "La i se alarga: ii",
        "syllables": {
            "i": "ī (ii)"
        },
        "example": "Ītōka"
    },
    {
        "type": "longVowel",
        "letter": "ō",
        "pronunciation": "oo",
        "hint": "La o se alarga: oo",
        "syllables": {
            "o": "ō (oo)"
        },
        "example": "Ximopanōlti"
    }
]',
       '["Ch, tl, ts y kw representan un solo sonido y no se separan al silabear",
         "La tl final se queda en la sílaba anterior: xō-chitl, ne-wātl",
         "El macrón marca la vocal larga: ā, ē, ī, ō (ātl agua, nāwi cuatro, ōme dos)",
         "La j marca el saltillo (corte de voz): tlasojkāmati, kēmaj, ajmo",
         "La x suena como sh: ximopanōlti",
         "La doble l se pronuncia como dos l: kwal-li",
         "No se usan acentos del español"]'
from ct_languages where code = 'nhn';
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
    where la.code = 'nhn' and l.level_num = 1 and u.unit_num = 1
) u
where usr.username = 'tetecuhtli';

-- ─────────────────────────────────────────────
--  9. ta_user_stats — registro inicial para el usuario demo
-- ─────────────────────────────────────────────
insert into ta_user_stats (user_id, language_id, words_learned, lessons_done, perfect_less, days_studied, best_streak, total_mins)
select usr.id, la.id, 0, 0, 0, 0, 0, 0
from ta_users usr
cross join ct_languages la
where usr.username = 'tetecuhtli' and la.code = 'nhn';


-- ─────────────────────────────────────────────
--  10. desglose de palabras (pista al tocar una palabra subrayada)
--      formato: 'parte = significado; parte = significado'. las palabras de una sola pieza llevan
--      una fila con su significado. guiones: prefijo (ni-) y sufijo (-tli). entre paréntesis, la
--      función cuando no hay traducción directa. borrador: validar con hablantes.
-- ─────────────────────────────────────────────
update ct_vocabulary v
   set breakdown = x.breakdown
  from (values
        ('Kēn tinemi?',                 'kēn = cómo; ti- = tú; nemi = vivir'),
        ('Kwalli ninemi',               'kwalli = bien; ni- = yo; nemi = vivir'),
        ('Īwān tewātl?',                'īwān = y; tewātl = tú'),
        ('Ximopanōlti',                 'xi- = (orden, tú); mo- = (respeto); panōl = pasar; -ti = (respeto)'),
        ('Kwalli',                      'kwalli = bien / bueno'),
        ('Kēn',                         'kēn = cómo'),
        ('Timoittaske',                 'ti- = nosotros; mo- = uno al otro; itta = ver; -s = (futuro); -ke = (plural)'),
        ('Mostla',                      'mostla = mañana'),
        ('Oksēppa',                     'ok = aún, otra; sē = uno; -ppa = vez'),
        ('Timoittaske mostla',          'timoittaske = nos vemos; mostla = mañana'),
        ('Kēn motōka?',                 'kēn = cómo; mo- = tu; tōka = nombre'),
        ('Notōka',                      'no- = mi; tōka = nombre'),
        ('Motōka',                      'mo- = tu; tōka = nombre'),
        ('Ītōka',                       'ī- = su (de él o ella); tōka = nombre'),
        ('Newātl',                      'newātl = yo'),
        ('Tewātl',                      'tewātl = tú'),
        ('Yewātl',                      'yewātl = él / ella'),
        ('Tlasojkāmati',                'tlasojkāmati = gracias (de tlasoj- = precioso, querido)'),
        ('Miak tlasojkāmati',           'miak = mucho; tlasojkāmati = gracias'),
        ('Miak',                        'miak = mucho'),
        ('Ajmo tlen',                   'ajmo = no; tlen = qué'),
        ('Ajmo',                        'ajmo = no'),
        ('Kēmaj',                       'kēmaj = sí'),
        ('Niyōlpāki',                   'ni- = yo; yōl- = corazón; pāki = alegrarse'),
        ('Tiyōlpāki',                   'ti- = tú; yōl- = corazón; pāki = alegrarse'),
        ('Yōlpāki',                     'yōl- = corazón; pāki = alegrarse'),
        ('Nisiawi',                     'ni- = yo; siawi = cansarse'),
        ('Tisiawi',                     'ti- = tú; siawi = cansarse'),
        ('Siawi',                       'siawi = está cansado(a)'),
        ('Ninokokoa',                   'ni- = yo; no- = (a mí mismo); kokoa = doler, enfermar'),
        ('Īwān',                        'īwān = y'),
        ('Tlen',                        'tlen = qué'),
        ('Tewān',                       'tewān = nosotros'),
        ('Amewān',                      'amewān = ustedes'),
        ('Yewān',                       'yewān = ellos / ellas'),
        ('Newātl niyōlpāki',            'newātl = yo; ni- = yo; yōl- = corazón; pāki = alegrarse'),
        ('Tewātl tisiawi',              'tewātl = tú; ti- = tú; siawi = cansarse'),
        ('Nonān',                       'no- = mi; nān = mamá'),
        ('Notaj',                       'no- = mi; taj = papá'),
        ('Nokonēw',                     'no- = mi; konē = niño, hijo; -w = (poseído)'),
        ('Nochān',                      'no- = mi; chān = casa'),
        ('Inin',                        'inin = este / esta'),
        ('Inin nonān',                  'inin = este, esta; no- = mi; nān = mamá'),
        ('Inin notaj',                  'inin = este, esta; no- = mi; taj = papá'),
        ('Chikāwak',                    'chikāwak = fuerte'),
        ('Wēy',                         'wēy = grande'),
        ('Tepitōn',                     'tepitōn = pequeño(a)'),
        ('Yankwik',                     'yankwik = nuevo(a)'),
        ('Notaj chikāwak',              'no- = mi; taj = papá; chikāwak = fuerte'),
        ('Nonān kwalli',                'no- = mi; nān = mamá; kwalli = bueno'),
        ('Noknīw',                      'no- = mi; knīw = amigo'),
        ('Noāchkāw',                    'no- = mi; āchkāw = hermano mayor'),
        ('Noikkāw',                     'no- = mi; ikkāw = hermano menor'),
        ('Telpōchtli',                  'telpōch = muchacho; -tli = (terminación de sustantivo)'),
        ('Ichpōchtli',                  'ichpōch = muchacha; -tli = (terminación de sustantivo)'),
        ('Inin noknīw',                 'inin = este; no- = mi; knīw = amigo'),
        ('Nokōl',                       'no- = mi; kōl = abuelo'),
        ('Nosij',                       'no- = mi; sij = abuela'),
        ('Wēwe',                        'wēwe = anciano'),
        ('Ilamatl',                     'ilama = anciana; -tl = (terminación de sustantivo)'),
        ('Tlamatini',                   'tla- = algo, las cosas; mati = saber; -ni = el que (lo hace)'),
        ('Nosij tlamatini',             'no- = mi; sij = abuela; tlamatini = sabia'),
        ('Nokōl wēwe',                  'no- = mi; kōl = abuelo; wēwe = anciano'),
        ('Nikpia',                      'ni- = yo; k- = lo; pia = tener'),
        ('Sē',                          'sē = uno'),
        ('Ōme',                         'ōme = dos'),
        ('Nokonēwān',                   'no- = mi; konē = hijo; -wān = (plural de lo poseído)'),
        ('Nikpia sē noknīw',            'nikpia = tengo; sē = uno; no- = mi; knīw = amigo'),
        ('Nikpia ōme nokonēwān',        'nikpia = tengo; ōme = dos; nokonēwān = mis hijos'),
        ('Ākin',                        'ākin = quién'),
        ('Kānin',                       'kānin = dónde'),
        ('Kēmman',                      'kēmman = cuándo'),
        ('Tleīka',                      'tle = qué; īka = por eso'),
        ('Kēski',                       'kēski = cuántos(as)'),
        ('Ākin tewātl?',                'ākin = quién; tewātl = tú'),
        ('Kānin tichānej?',             'kānin = dónde; ti- = tú; chān = casa; -ej = el que tiene (habitar)'),
        ('Nichānej Tlaxkallān',         'ni- = yo; chān = casa; -ej = el que tiene (habitar); Tlaxkallān = Tlaxcala (lugar de tortillas)'),
        ('Tlen tikchīwa?',              'tlen = qué; ti- = tú; k- = lo; chīwa = hacer'),
        ('Nitekiti',                    'ni- = yo; tekiti = trabajar'),
        ('Nimomachtiā',                 'ni- = yo; mo- = (a sí mismo); machtiā = enseñar'),
        ('Ākin yewātl?',                'ākin = quién; yewātl = él, ella'),
        ('Tlen kichīwa?',               'tlen = qué; ki- = lo; chīwa = hacer'),
        ('Kānin chānej?',               'kānin = dónde; chān = casa; -ej = el que tiene (habitar)'),
        ('Tekiti',                      'tekiti = trabajar (él, ella)'),
        ('Momachtiā',                   'mo- = (a sí mismo); machtiā = enseñar'),
        ('Nikan',                       'nikan = aquí'),
        ('Ōmpa',                        'ōmpa = allá'),
        ('Kānin ka?',                   'kānin = dónde; ka = está'),
        ('Nikneki',                     'ni- = yo; k- = lo; neki = querer'),
        ('Moneki',                      'mo- = (impersonal); neki = querer, necesitar'),
        ('Ātl',                         'ā = agua; -tl = (terminación de sustantivo)'),
        ('Tlen tikneki?',               'tlen = qué; ti- = tú; k- = lo; neki = querer'),
        ('Nikan ka',                    'nikan = aquí; ka = está'),
        ('Ōmpa ka',                     'ōmpa = allá; ka = está'),
        ('Nikneki ātl',                 'ni- = yo; k- = lo; neki = querer; ātl = agua'),
        ('Ajmo nikneki',                'ajmo = no; ni- = yo; k- = lo; neki = querer'),
        ('Nikmati',                     'ni- = yo; k- = lo; mati = saber'),
        ('Ajmo nikmati',                'ajmo = no; ni- = yo; k- = lo; mati = saber'),
        ('Ēyi',                         'ēyi = tres'),
        ('Nāwi',                        'nāwi = cuatro'),
        ('Mākwīlli',                    'mākwīlli = cinco (de mā- = mano)'),
        ('Kēski tikneki?',              'kēski = cuántos; ti- = tú; k- = lo; neki = querer'),
        ('Nikneki ōme',                 'nikneki = quiero; ōme = dos'),
        ('Āxkān',                       'āxkān = hoy / ahora'),
        ('Yālwa',                       'yālwa = ayer'),
        ('Wīptla',                      'wīptla = pasado mañana'),
        ('Tōnalli',                     'tōnal = sol, día; -li = (terminación de sustantivo)'),
        ('Yowalli',                     'yowal = noche; -li = (terminación de sustantivo)'),
        ('Āxkān nitekiti',              'āxkān = hoy; ni- = yo; tekiti = trabajar'),
        ('Ōnitekit',                    'ō- = ya pasó; ni- = yo; tekit = trabajar'),
        ('Nitekitis',                   'ni- = yo; tekiti = trabajar; -s = (futuro)'),
        ('Ōtitekit',                    'ō- = ya pasó; ti- = tú; tekit = trabajar'),
        ('Titekitis',                   'ti- = tú; tekiti = trabajar; -s = (futuro)'),
        ('Ōnikochik',                   'ō- = ya pasó; ni- = yo; kochi = dormir; -k = (pasado)'),
        ('Nikochis',                    'ni- = yo; kochi = dormir; -s = (futuro)'),
        ('Nikitta',                     'ni- = yo; k- = lo, la; itta = ver'),
        ('Ōnikittak',                   'ō- = ya pasó; ni- = yo; k- = lo, la; itta = ver; -k = (pasado)'),
        ('Nikittas',                    'ni- = yo; k- = lo, la; itta = ver; -s = (futuro)'),
        ('Nimitsitta',                  'ni- = yo; mits- = a ti; itta = ver'),
        ('Ōnimitsittak',                'ō- = ya pasó; ni- = yo; mits- = a ti; itta = ver; -k = (pasado)'),
        ('Yālwa ōnimitsittak',          'yālwa = ayer; ō- = ya pasó; ni- = yo; mits- = a ti; itta = ver; -k = (pasado)'),
        ('Nitlakwā',                    'ni- = yo; tla- = algo; kwā = comer'),
        ('Ōnitlakwaj',                  'ō- = ya pasó; ni- = yo; tla- = algo; kwa = comer; -j = (pasado)'),
        ('Nitlakwās',                   'ni- = yo; tla- = algo; kwā = comer; -s = (futuro)'),
        ('Niātli',                      'ni- = yo; ātli = beber'),
        ('Niyaw',                       'ni- = yo; yaw = ir'),
        ('Ōniya',                       'ō- = ya pasó; ni- = yo; ya = ir'),
        ('Niyas',                       'ni- = yo; ya = ir; -s = (futuro)'),
        ('Yālwa ōniya ōmpa',            'yālwa = ayer; ō- = ya pasó; ni- = yo; ya = ir; ōmpa = allá'),
        ('Mostla niyas',                'mostla = mañana; ni- = yo; ya = ir; -s = (futuro)'),
        ('Āxkān nikan nikaj',           'āxkān = hoy; nikan = aquí; ni- = yo; kaj = estar'),
        ('Nikaj',                       'ni- = yo; kaj = estar'),
        ('Tikaj',                       'ti- = tú; kaj = estar'),
        ('Achto',                       'achto = primero'),
        ('Sātepan',                     'sātepan = después'),
        ('Niman',                       'niman = luego / enseguida'),
        ('Achto nitlakwā',              'achto = primero; ni- = yo; tla- = algo; kwā = comer'),
        ('Sātepan nitekiti',            'sātepan = después; ni- = yo; tekiti = trabajar'),
        ('Nimēwa',                      'ni- = yo; mēwa = levantarse'),
        ('Nimāltiā',                    'ni- = yo; māltiā = bañarse'),
        ('Nikīsa',                      'ni- = yo; kīsa = salir'),
        ('Niwāllaw',                    'ni- = yo; wāl- = hacia acá; yaw = ir'),
        ('Kwalkān',                     'kwal- = bueno; -kān = lugar, momento'),
        ('Tlanēsi',                     'tla- = (todo, impersonal); nēsi = aparecer'),
        ('Nikochi',                     'ni- = yo; kochi = dormir'),
        ('Tlaxkalli',                   'tlaxkal = tortilla; -li = (terminación de sustantivo)'),
        ('Etl',                         'e = frijol; -tl = (terminación de sustantivo)'),
        ('Chīlli',                      'chīl = chile; -li = (terminación de sustantivo)'),
        ('Nikkwā tlaxkalli',            'ni- = yo; k- = lo; kwā = comer; tlaxkalli = tortilla'),
        ('Nikkwā etl',                  'ni- = yo; k- = lo; kwā = comer; etl = frijol'),
        ('Titlakwāj',                   'ti- = nosotros; tla- = algo; kwā = comer; -j = (plural)'),
        ('Titekitij',                   'ti- = nosotros; tekiti = trabajar; -j = (plural)'),
        ('Nowān',                       'no- = mí; -wān = con'),
        ('Mowān',                       'mo- = ti; -wān = con'),
        ('Nitlakwā mowān',              'ni- = yo; tla- = algo; kwā = comer; mo- = ti; -wān = con'),
        ('Nonān īwān newātl titlakwāj', 'nonān = mi mamá; īwān = y; newātl = yo; ti- = nosotros; tla- = algo; kwā = comer; -j = (plural)'),
        ('Teōtlak',                     'teōtlak = tarde'),
        ('Tlayowa',                     'tla- = (todo, impersonal); yowa = oscurecer'),
        ('Teōtlak nitekiti',            'teōtlak = tarde; ni- = yo; tekiti = trabajar'),
        ('Yowalli nikochi',             'yowalli = noche; ni- = yo; kochi = dormir'),
        ('Tikochij',                    'ti- = nosotros; kochi = dormir; -j = (plural)'),
        ('Kochij',                      'kochi = dormir; -j = (plural: ellos)'),
        ('Tlakwāj',                     'tla- = algo; kwā = comer; -j = (plural: ellos)'),
        ('Tekitij',                     'tekiti = trabajar; -j = (plural: ellos)'),
        ('Tewān tikochij',              'tewān = nosotros; ti- = nosotros; kochi = dormir; -j = (plural)'),
        ('Yewān tlakwāj',               'yewān = ellos; tla- = algo; kwā = comer; -j = (plural)'),
        ('Tlanēsi nimēwa',              'tlanēsi = amanece; ni- = yo; mēwa = levantarse'),
        ('Niman nikīsa',                'niman = luego; ni- = yo; kīsa = salir'),
        ('Kwalkān nimāltiā',            'kwalkān = temprano; ni- = yo; māltiā = bañarse'),
        ('Nēchpaktiā',                  'nēch- = a mí; paktiā = gustar, alegrar'),
        ('Ajmo nēchpaktiā',             'ajmo = no; nēch- = a mí; paktiā = gustar'),
        ('Mitspaktiā?',                 'mits- = a ti; paktiā = gustar'),
        ('Senka',                       'senka = mucho / muy'),
        ('Achi',                        'achi = un poco'),
        ('Tikneki',                     'ti- = tú; k- = lo; neki = querer'),
        ('Kineki',                      'ki- = lo; neki = querer'),
        ('Nikneki nitlakwās',           'nikneki = quiero; ni- = yo; tla- = algo; kwā = comer; -s = (futuro)'),
        ('Nikneki nikochis',            'nikneki = quiero; ni- = yo; kochi = dormir; -s = (futuro)'),
        ('Xitlakwā',                    'xi- = (orden, tú); tla- = algo; kwā = comer'),
        ('Xikochi',                     'xi- = (orden, tú); kochi = dormir'),
        ('Xiwālla',                     'xi- = (orden, tú); wālla = venir (wāl- = hacia acá)'),
        ('Ximotlāli',                   'xi- = (orden, tú); mo- = (a ti mismo); tlāli = sentar, poner'),
        ('Nimitstlatlawtiā',            'ni- = yo; mits- = a ti; tlatlawtiā = pedir, rogar'),
        ('Nimitstlatlawtiā, xiwālla',   'nimitstlatlawtiā = por favor (te lo pido); xi- = (orden, tú); wālla = venir'),
        ('Ok achi',                     'ok = aún, más; achi = un poco'),
        ('Ok achi kwalli',              'ok achi = más; kwalli = bueno'),
        ('Senka kwalli',                'senka = muy; kwalli = bueno'),
        ('Ajmo kwalli',                 'ajmo = no; kwalli = bueno'),
        ('Nēchpaktiā ātl',              'nēch- = a mí; paktiā = gustar; ātl = agua'),
        ('Nēchpaktiā tlaxkalli',        'nēch- = a mí; paktiā = gustar; tlaxkalli = tortilla'),
        ('Ajmo nēchpaktiā chīlli',      'ajmo = no; nēch- = a mí; paktiā = gustar; chīlli = chile'),
        ('Mitspaktiā etl?',             'mits- = a ti; paktiā = gustar; etl = frijol'),
        ('Tlen mitspaktiā?',            'tlen = qué; mits- = a ti; paktiā = gustar'),
        ('Nāwatlajtōlli',               'nāwa = claro, que suena bien; tlajtōl = palabra, lengua; -li = (terminación de sustantivo)'),
        ('Nēchpaktiā nāwatlajtōlli',    'nēch- = a mí; paktiā = gustar; nāwatlajtōlli = idioma náhuatl')
       ) as x(word, breakdown),
       ct_languages l
 where l.id = v.language_id
   and l.code = 'nhn'
   and v.word = x.word;

commit;

-- ─────────────────────────────────────────────
--  verificación
--  esperado (desglose = vocabulario): ct_levels 6 · ct_units 36 · ct_vocabulary 195 · rl_unit_vocab 254 · ct_exercises 216 · ct_writing_systems 1
-- ─────────────────────────────────────────────
select 'ct_levels' as tabla, count(1) as registros from ct_levels where language_id = (select id from ct_languages where code = 'nhn')
union all
select 'ct_units', count(1) from ct_units where level_id in (select id from ct_levels where language_id = (select id from ct_languages where code = 'nhn'))
union all
select 'ct_vocabulary', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'nhn')
union all
select 'rl_unit_vocab', count(1) from rl_unit_vocab where unit_id in (select u.id from ct_units u join ct_levels l on u.level_id = l.id where l.language_id = (select id from ct_languages where code = 'nhn'))
union all
select 'ct_exercises', count(1) from ct_exercises where unit_id in (select u.id from ct_units u join ct_levels l on u.level_id = l.id where l.language_id = (select id from ct_languages where code = 'nhn'))
union all
select 'ct_writing_systems', count(1) from ct_writing_systems where language_id = (select id from ct_languages where code = 'nhn')
union all
select 'desglose', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'nhn') and breakdown is not null;

-- unidades sin ejercicios (debe devolver 0 filas):
-- select l.level_num, u.unit_num from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
--  where la.code = 'nhn' and not exists (select 1 from ct_exercises e where e.unit_id = u.id);
