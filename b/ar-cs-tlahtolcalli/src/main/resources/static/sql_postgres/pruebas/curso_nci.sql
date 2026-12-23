-- ============================================================
--  seed de prueba — Náhuatl clásico (nci) · curso en pruebas (status = 'draft')
--  tlahtolcalli  [postgresql]
--
--  variante: náhuatl clásico (siglos xvi y xvii, valle de méxico) · iso 639-3: nci
--  ejecutar después de 1.-esquema.sql y 2.-datos_generales.sql.
--
--  contenido (curso completo, mismos niveles y temas que nhn):
--    6 niveles · 36 unidades · 217 palabras y frases (todas con desglose) · 277 asociaciones · 216 ejercicios
--    cada unidad trae sus propias palabras, frases y ejercicios; solo repasa palabras de unidades anteriores.
--    las opciones incorrectas de cada ejercicio salen de la misma unidad o de unidades anteriores.
--
--  tipología: polisintética con procesos aglutinantes. prefijos de sujeto (ni-, ti-), de objeto
--    (c-/qui-, mitz-, nēch-, tla-), reflexivo (no-, mo-), raíz y sufijos de tiempo (-z futuro, ō-… pasado).
--
--  fuentes (solo consulta; no se copió ninguna lista protegida):
--    · alonso de molina, vocabulario en lengua castellana y mexicana (1571), dominio público
--    · horacio carochi, arte de la lengua mexicana (1645), dominio público
--    · gran diccionario náhuatl, unam (gdn.iib.unam.mx)
--    · marc thouvenot, diccionario náhuatl-español basado en molina (unam, 2014)
--    · online nahuatl dictionary, wired humanities (nahuatl.wired-humanities.org)
--    · frances karttunen, an analytical dictionary of nahuatl; j. richard andrews,
--      introduction to classical nahuatl; michel launey, introducción a la lengua náhuatl
--
--  norma ortográfica: la tradicional de molina y carochi, con la notación de andrews, karttunen y launey
--    · c (ca, co) y qu (que, qui) = k; cu / uc = kw; hu / uh = w; z y c (ce, ci) = s; tz = ts; x = sh; ch; tl
--    · macrón = vocal larga: ā ē ī ō (ātl, nāhui, ōme); vocal sin macrón = corta
--    · h = saltillo (corte de voz): quēmah, ahmō, tehhuātl
--    · sin acentos del español; la doble l se pronuncia como dos l (cual-li)
--  guía de pronunciación (generada con la misma regla para todo):
--    vocal larga = vocal doble (aa); x = sh; ' = saltillo; sílabas con guion
--
--  sin hablantes nativos: es una lengua histórica. borrador para revisión con especialistas
--  (p. ej. seminario de cultura náhuatl, unam); el curso debe decir que se basa en fuentes históricas.
--
--  re-ejecutable: borra primero todo lo de 'nci'.
-- ============================================================

begin;

-- ─────────────────────────────────────────────
--  0. limpieza (re-ejecución)
-- ─────────────────────────────────────────────
update ta_users set current_lang = null
 where current_lang = (select id from ct_languages where code = 'nci');
delete from ta_user_stats
 where language_id = (select id from ct_languages where code = 'nci');
delete from ta_study_days
 where language_id = (select id from ct_languages where code = 'nci');
delete from ta_user_achievements where language_tag = 'nci';
delete from ct_languages where code = 'nci';   -- en cascada: niveles, unidades, vocabulario, ejercicios, progreso

-- ─────────────────────────────────────────────
--  1. idioma (en pruebas: solo se ve en el front de desarrollo)
-- ─────────────────────────────────────────────
insert into ct_languages (code, lang_name, native_name, color, flag, family, writing_system, status)
values ('nci', 'Náhuatl clásico', 'Mēxihcatlahtōlli', null, '📜', 'uto-aztec', 'alphabet', 'draft');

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

-- ─────────────────────────────────────────────
--  2. niveles
-- ─────────────────────────────────────────────
insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 1, 'Saluda y preséntate', 'Quēn tinemi?', null, 6, 'Ninguno - Nivel inicial', 1
from ct_languages where code = 'nci';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 2, 'Descríbete y describe a tu familia', 'Nonān īhuān notah', null, 6, 'Completar Nivel 1', 0
from ct_languages where code = 'nci';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 3, 'Pide y da información', 'Tleh, āquin, cān?', null, 6, 'Completar Nivel 2', 0
from ct_languages where code = 'nci';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 4, 'Habla en tiempos (ayer/hoy/mañana)', 'Yālhua, āxcān, mōztla', null, 6, 'Completar Nivel 3', 0
from ct_languages where code = 'nci';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 5, 'Describe un día normal', 'Tlanēci, tlayohua', null, 6, 'Completar Nivel 4', 0
from ct_languages where code = 'nci';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 6, 'Describe y expresa preferencias', 'Tleh mitzpāctia?', null, 6, 'Completar Nivel 5', 0
from ct_languages where code = 'nci';

-- ─────────────────────────────────────────────
--  3.1 unidades — nivel 1: saluda y preséntate
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Saludos', null,
       'Saludar y preguntar cómo está la otra persona',
       'Quēn tinemi? / Cualli ninemi: el verbo nemi (vivir, andar) con ni- (yo) y ti- (tú). Auh in tehhuātl? = ¿y tú?', 1, null
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Despedidas', null,
       'Despedirse y quedar de verse',
       'Mā timottacān (que nos veamos): mā + verbo pide un deseo; -cān marca el plural. Palabras de tiempo: mōztla, occeppa', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Cómo te llamas', null,
       'Preguntar y decir el nombre',
       'Posesivos no- (mi), mo- (tu), ī- (su) con tōcā (nombre); pronombres nehhuātl, tehhuātl, yehhuātl', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Agradecer y responder', null,
       'Dar las gracias, responder y decir sí o no',
       'Nimitztlazohcāmati (ni- yo, mitz- te: te lo agradezco); cenca = mucho; ahtleh = de nada; quēmah / ahmō', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Cómo me siento', null,
       'Decir cómo te sientes y preguntar a otros',
       'Prefijos de sujeto: ni- (yo), ti- (tú), sin prefijo (él/ella): niyōlpāqui, tiyōlpāqui, yōlpāqui', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Conversación básica', null,
       'Unir saludo, nombre, estado y despedida en una conversación',
       'Īhuān une nombres (nehhuātl īhuān tehhuātl); auh une oraciones (auh in tehhuātl?). Tleh = qué. Repaso de la unidad 1 a la 5', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1;

-- ─────────────────────────────────────────────
--  3.2 unidades — nivel 2: descríbete y describe a tu familia
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Pronombres personales', null,
       'Conocer los pronombres en singular y plural',
       'Nehhuātl, tehhuātl, yehhuātl (singular) y tehhuān, amehhuān, yehhuān (plural)', 0, 'Completar Nivel 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'La familia', null,
       'Nombrar a los miembros de la familia',
       'Posesivo no- (mi) con nombres de parentesco: nāntli → nonān, tahtli → notah, conētl → noconēuh; al poseerlos pierden -tli / -tl. Inin = este, esta', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Cómo es mi familia', null,
       'Describir a la familia con adjetivos',
       'El adjetivo va después del nombre y no necesita verbo «ser»: notah chicāhuac (mi papá es fuerte)', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Hermanos y amigos', null,
       'Hablar de hermanos y amigos',
       'Nocnīuh (mi amigo), noāchcāuh (mi hermano mayor), noiccāuh (mi hermano menor)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Los abuelos', null,
       'Hablar de los abuelos y de las personas mayores',
       'Nocōl (mi abuelo), nocih (mi abuela); huēhueh, ilamatl, tlamatini (el que sabe las cosas)', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Mi familia completa', null,
       'Describir tu familia con oraciones completas',
       'Nicpia (tengo) y los números cē (uno) y ōme (dos); plural posesivo -huān: noconēhuān (mis hijos)', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2;

-- ─────────────────────────────────────────────
--  3.3 unidades — nivel 3: pide y da información
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Palabras para preguntar', null,
       'Conocer las palabras para hacer preguntas',
       'Tleh (qué), āquin (quién), cān (dónde), quēmman (cuándo), tleīca (por qué), quēn (cómo), quēzqui (cuántos)', 0, 'Completar Nivel 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Preguntas personales', null,
       'Preguntar y responder sobre uno mismo',
       'Āquin tehhuātl?, Cān tichāneh?, Tleh ticchīhua?: la palabra de pregunta va al inicio', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Preguntas sobre otros', null,
       'Preguntar por otras personas',
       'Sin prefijo para él o ella: tequiti (trabaja), momachtia (estudia), chāneh (vive); qui- = lo (quichīhua, lo hace)', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Dónde está y qué necesito', null,
       'Preguntar por lugares y necesidades',
       'Nicān (aquí), ōmpa (allá), cah (estar en un lugar); nicnequi (quiero), monequi (se necesita)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Respuestas completas', null,
       'Responder con oraciones completas',
       'Nicān cah (aquí está), nicnequi ātl (quiero agua), ahmō nicmati (no sé): ahmō va antes del verbo', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Cuántos', null,
       'Preguntar cantidades y contar del uno al cinco',
       'Quēzqui (cuántos) y los números cē, ōme, ēyi, nāhui, mācuīlli', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3;

-- ─────────────────────────────────────────────
--  3.4 unidades — nivel 4: habla en tiempos (ayer/hoy/mañana)
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Hoy, ayer y mañana', null,
       'Ubicar las acciones en el tiempo',
       'Āxcān (hoy, ahora), yālhua (ayer), mōztla (mañana), huīptla (pasado mañana)', 0, 'Completar Nivel 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Pasado y futuro', null,
       'Conjugar en pasado y futuro',
       'Pasado con ō- al inicio (el verbo se acorta): ōnitequit (trabajé); futuro con -z al final: nitequitiz (trabajaré)', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Ver y verse', null,
       'Usar un verbo con objeto en distintos tiempos',
       'Niquitta (lo veo), ōniquittac (lo vi), niquittaz (lo veré); nimitzitta (te veo): el objeto va después del sujeto', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Comer, beber e ir', null,
       'Hablar de actividades diarias en tres tiempos',
       'Nitlacuā (como), ōnitlacuah (comí), nitlacuāz (comeré); niyauh (voy), ōniyah (fui), niyāz (iré)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Cuándo y dónde', null,
       'Combinar tiempo y lugar en una oración',
       'Primero el tiempo, luego el verbo y al final el lugar: yālhua ōniyah ōmpa', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Contar lo que pasó', null,
       'Contar una secuencia de acciones',
       'Achtopa (primero), zātepan (después), niman (luego)', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4;

-- ─────────────────────────────────────────────
--  3.5 unidades — nivel 5: describe un día normal
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Por la mañana', null,
       'Describir cómo empieza el día',
       'Verbos reflexivos: ni- + no- (a mí mismo); ante vocal no- se vuelve n-: ninēhua (me levanto), nināltia (me baño)', 0, 'Completar Nivel 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Dormir y comer', null,
       'Hablar de la comida y el descanso',
       'Nicqua (lo como) lleva objeto: nicqua tlaxcalli; nitlacuā (como) no lo lleva (tla- = algo)', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Con otras personas', null,
       'Decir qué haces con otras personas',
       'Plural nosotros: ti- ... -h: titlacuah (comemos), titequitih (trabajamos); nohuān (conmigo), mohuān (contigo)', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Mañana, tarde y noche', null,
       'Ubicar la rutina en las partes del día',
       'Teōtlac (tarde), yohualli (noche), yohualtica (en la noche), tlayohua (anochece)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Rutinas en plural', null,
       'Describir lo que hacen varias personas',
       'Plural ellos: sin prefijo y con -h al final: cochih (duermen), tlacuah (comen)', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Mi día completo', null,
       'Describir un día de principio a fin',
       'Repaso de rutina, tiempo y orden: tlanēci, ninēhua, achtopa, zātepan, niman', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5;

-- ─────────────────────────────────────────────
--  3.6 unidades — nivel 6: describe y expresa preferencias
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Lo que me gusta', null,
       'Decir qué te gusta y qué no',
       'Nēchpāctia (me gusta, lit. me alegra), mitzpāctia (te gusta); ahmō nēchpāctia (no me gusta)', 0, 'Completar Nivel 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Lo que quiero', null,
       'Expresar deseos y necesidades',
       'Querer hacer algo se dice en una sola palabra: verbo + -z + nequi: nitlacuāznequi (quiero comer), nicochiznequi (quiero dormir)', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Pedir y ordenar', null,
       'Pedir algo con respeto y dar indicaciones',
       'Orden con xi-: xitlacuā (come), xihuāllauh (ven); nimitztlātlauhtia (por favor, te lo ruego)', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Más y menos', null,
       'Comparar y valorar',
       'Oc achi (más), oc achi cualli (mejor), cenca cualli (muy bueno), ahmō cualli (no es bueno)', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Mis gustos', null,
       'Hablar de tus gustos con comida y bebida',
       'Nēchpāctia + nombre: nēchpāctia ātl (me gusta el agua)', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Expresión completa', null,
       'Conversar sobre gustos, deseos y peticiones',
       'Repaso del nivel: preguntas con tleh, gustos con nēchpāctia y deseos con nicnequi', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6;

-- ─────────────────────────────────────────────
--  4. vocabulario (con desglose: pista al tocar una palabra subrayada)
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quēn tinemi?', '¿cómo estás? (lit. ¿cómo vives?)', 'keen ti-ne-mi', null, 'quēn = cómo; ti- = tú; nemi = vivir' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cualli ninemi', 'estoy bien (lit. vivo bien)', 'kwal-li ni-ne-mi', null, 'cualli = bien; ni- = yo; nemi = vivir' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Auh in tehhuātl?', '¿y tú?', 'aw in te''-waatl', null, 'auh = y (une oraciones); in = (marca lo que sigue); tehhuātl = tú' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ximopanōlti', 'pase / bienvenido(a)', 'shi-mo-pa-nool-ti', null, 'xi- = (orden, tú); mo- = (respeto); panōl = pasar; -ti = (respeto)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cualli', 'bien / bueno', 'kwal-li', null, 'cualli = bien, bueno' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quēn', 'cómo', 'keen', null, 'quēn = cómo' from ct_languages where code = 'nci';

-- nivel 1 · unidad 2: despedidas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mā timottacān', 'nos vemos (lit. que nos veamos)', 'maa ti-mot-ta-kaan', null, 'mā = ojalá, que; ti- = nosotros; m- = uno al otro; itta = ver; -cān = (plural)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mōztla', 'mañana', 'moos-tla', null, 'mōztla = mañana' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Occeppa', 'otra vez', 'ok-sep-pa', null, 'oc = aún, otra; cē = uno; -ppa = vez' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mā timottacān mōztla', 'nos vemos mañana', 'maa ti-mot-ta-kaan moos-tla', null, 'mā timottacān = nos vemos; mōztla = mañana' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mā occeppa timottacān', 'nos vemos otra vez', 'maa ok-sep-pa ti-mot-ta-kaan', null, 'mā = que; occeppa = otra vez; timottacān = nos veamos' from ct_languages where code = 'nci';

-- nivel 1 · unidad 3: cómo te llamas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quēn motōcā?', '¿cómo te llamas? (lit. ¿cómo es tu nombre?)', 'keen mo-too-kaa', null, 'quēn = cómo; mo- = tu; tōcā = nombre' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Notōcā', 'mi nombre / me llamo', 'no-too-kaa', null, 'no- = mi; tōcā = nombre' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Motōcā', 'tu nombre', 'mo-too-kaa', null, 'mo- = tu; tōcā = nombre' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ītōcā', 'su nombre (de él o ella)', 'ii-too-kaa', null, 'ī- = su; tōcā = nombre' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nehhuātl', 'yo', 'ne''-waatl', null, 'nehhuātl = yo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tehhuātl', 'tú', 'te''-waatl', null, 'tehhuātl = tú' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yehhuātl', 'él / ella', 'ye''-waatl', null, 'yehhuātl = él, ella' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Notōcā Xōchitl', 'me llamo Xóchitl', 'no-too-kaa shoo-chitl', null, 'notōcā = mi nombre; Xōchitl = flor (nombre de persona)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quēn ītōcā?', '¿cómo se llama él / ella?', 'keen ii-too-kaa', null, 'quēn = cómo; ī- = su; tōcā = nombre' from ct_languages where code = 'nci';

-- nivel 1 · unidad 4: agradecer y responder
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nimitztlazohcāmati', 'gracias (lit. te lo agradezco)', 'ni-mits-tla-so''-kaa-ma-ti', null, 'ni- = yo; mitz- = te; tlazohcāmati = agradecer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cenca nimitztlazohcāmati', 'muchas gracias', 'sen-ka ni-mits-tla-so''-kaa-ma-ti', null, 'cenca = mucho; nimitztlazohcāmati = te lo agradezco' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cenca', 'mucho / muy', 'sen-ka', null, 'cenca = mucho, muy' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ahtleh', 'de nada (lit. nada)', 'a''-tle''', null, 'ah- = no; tleh = qué, algo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ahmō', 'no', 'a''-moo', null, 'ahmō = no' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quēmah', 'sí', 'kee-ma''', null, 'quēmah = sí' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quēmah, nimitztlazohcāmati', 'sí, gracias', 'kee-ma'' ni-mits-tla-so''-kaa-ma-ti', null, 'quēmah = sí; nimitztlazohcāmati = gracias' from ct_languages where code = 'nci';

-- nivel 1 · unidad 5: cómo me siento
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Niyōlpāqui', 'estoy contento(a)', 'ni-yool-paa-ki', null, 'ni- = yo; yōl = corazón; pāqui = alegrarse' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tiyōlpāqui', 'estás contento(a)', 'ti-yool-paa-ki', null, 'ti- = tú; yōl = corazón; pāqui = alegrarse' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yōlpāqui', 'está contento(a)', 'yool-paa-ki', null, 'yōl = corazón; pāqui = alegrarse (sin prefijo: él o ella)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Niciyahui', 'estoy cansado(a)', 'ni-si-ya-wi', null, 'ni- = yo; ciyahui = cansarse' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ticiyahui', 'estás cansado(a)', 'ti-si-ya-wi', null, 'ti- = tú; ciyahui = cansarse' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ciyahui', 'está cansado(a)', 'si-ya-wi', null, 'ciyahui = cansarse (sin prefijo: él o ella)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ninococoa', 'estoy enfermo(a)', 'ni-no-ko-ko-a', null, 'ni- = yo; no- = a mí mismo; cocoa = doler, enfermar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cenca niyōlpāqui', 'estoy muy contento(a)', 'sen-ka ni-yool-paa-ki', null, 'cenca = muy; niyōlpāqui = estoy contento(a)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ahmō niciyahui', 'no estoy cansado(a)', 'a''-moo ni-si-ya-wi', null, 'ahmō = no; niciyahui = estoy cansado(a)' from ct_languages where code = 'nci';

-- nivel 1 · unidad 6: conversación básica
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Īhuān', 'y (une nombres)', 'ii-waan', null, 'ī- = su; huān = con, junto a' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tleh', 'qué', 'tle''', null, 'tleh = qué' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nehhuātl īhuān tehhuātl', 'yo y tú', 'ne''-waatl ii-waan te''-waatl', null, 'nehhuātl = yo; īhuān = y; tehhuātl = tú' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cualli ninemi, auh in tehhuātl?', 'estoy bien, ¿y tú?', 'kwal-li ni-ne-mi aw in te''-waatl', null, 'cualli ninemi = estoy bien; auh in tehhuātl = ¿y tú?' from ct_languages where code = 'nci';

-- nivel 2 · unidad 1: pronombres personales
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tehhuān', 'nosotros', 'te''-waan', null, 'tehhuān = nosotros' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Amehhuān', 'ustedes', 'a-me''-waan', null, 'amehhuān = ustedes' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yehhuān', 'ellos / ellas', 'ye''-waan', null, 'yehhuān = ellos, ellas' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nehhuātl niyōlpāqui', 'yo estoy contento(a)', 'ne''-waatl ni-yool-paa-ki', null, 'nehhuātl = yo; niyōlpāqui = estoy contento(a)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tehhuātl ticiyahui', 'tú estás cansado(a)', 'te''-waatl ti-si-ya-wi', null, 'tehhuātl = tú; ticiyahui = estás cansado(a)' from ct_languages where code = 'nci';

-- nivel 2 · unidad 2: la familia
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nonān', 'mi mamá', 'no-naan', null, 'no- = mi; nān = madre' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Notah', 'mi papá', 'no-ta''', null, 'no- = mi; tah = padre' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Noconēuh', 'mi hijo(a)', 'no-ko-neew', null, 'no- = mi; conēuh = hijo(a) (de conētl, niño)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nochān', 'mi casa', 'no-chaan', null, 'no- = mi; chān = casa, hogar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Inin', 'este / esta', 'i-nin', null, 'inin = este, esta' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Inin nonān', 'esta es mi mamá', 'i-nin no-naan', null, 'inin = esta; nonān = mi mamá' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Inin notah', 'este es mi papá', 'i-nin no-ta''', null, 'inin = este; notah = mi papá' from ct_languages where code = 'nci';

-- nivel 2 · unidad 3: cómo es mi familia
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chicāhuac', 'fuerte', 'chi-kaa-wak', null, 'chicāhuac = fuerte' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Huēyi', 'grande', 'wee-yi', null, 'huēyi = grande' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tepitōn', 'pequeño(a)', 'te-pi-toon', null, 'tepitōn = pequeño' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yancuic', 'nuevo(a)', 'yan-kwik', null, 'yancuic = nuevo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Notah chicāhuac', 'mi papá es fuerte', 'no-ta'' chi-kaa-wak', null, 'notah = mi papá; chicāhuac = fuerte' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nonān cualli', 'mi mamá es buena', 'no-naan kwal-li', null, 'nonān = mi mamá; cualli = buena' from ct_languages where code = 'nci';

-- nivel 2 · unidad 4: hermanos y amigos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nocnīuh', 'mi amigo(a)', 'nok-niiw', null, 'no- = mi; cnīuh = amigo, compañero (de icnīuhtli)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Noāchcāuh', 'mi hermano mayor', 'no-aach-kaaw', null, 'no- = mi; āchcāuh = hermano mayor' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Noiccāuh', 'mi hermano menor', 'no-ik-kaaw', null, 'no- = mi; iccāuh = hermano menor' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Telpōchtli', 'muchacho / joven', 'tel-pooch-tli', null, 'telpōchtli = muchacho, joven' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ichpōchtli', 'muchacha / joven', 'ich-pooch-tli', null, 'ichpōchtli = muchacha, joven' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Inin nocnīuh', 'este es mi amigo', 'i-nin nok-niiw', null, 'inin = este; nocnīuh = mi amigo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Inin noiccāuh', 'este es mi hermano menor', 'i-nin no-ik-kaaw', null, 'inin = este; noiccāuh = mi hermano menor' from ct_languages where code = 'nci';

-- nivel 2 · unidad 5: los abuelos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nocōl', 'mi abuelo', 'no-kool', null, 'no- = mi; cōl = abuelo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nocih', 'mi abuela', 'no-si''', null, 'no- = mi; cih = abuela' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Huēhueh', 'anciano', 'wee-we''', null, 'huēhueh = anciano, viejo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ilamatl', 'anciana', 'i-la-matl', null, 'ilamatl = anciana' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlamatini', 'sabio(a)', 'tla-ma-ti-ni', null, 'tla- = algo, las cosas; mati = saber; -ni = el que (lo hace)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nocih tlamatini', 'mi abuela es sabia', 'no-si'' tla-ma-ti-ni', null, 'nocih = mi abuela; tlamatini = sabia' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nocōl huēhueh', 'mi abuelo es anciano', 'no-kool wee-we''', null, 'nocōl = mi abuelo; huēhueh = anciano' from ct_languages where code = 'nci';

-- nivel 2 · unidad 6: mi familia completa
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicpia', 'tengo', 'nik-pi-a', null, 'ni- = yo; c- = lo; pia = tener, guardar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cē', 'uno', 'see', null, 'cē = uno' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōme', 'dos', 'oo-me', null, 'ōme = dos' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Noconēhuān', 'mis hijos', 'no-ko-nee-waan', null, 'no- = mi; conē = hijo; -huān = (plural de lo que se tiene)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicpia cē nocnīuh', 'tengo un amigo', 'nik-pi-a see nok-niiw', null, 'nicpia = tengo; cē = uno; nocnīuh = mi amigo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicpia ōme noconēhuān', 'tengo dos hijos', 'nik-pi-a oo-me no-ko-nee-waan', null, 'nicpia = tengo; ōme = dos; noconēhuān = mis hijos' from ct_languages where code = 'nci';

-- nivel 3 · unidad 1: palabras para preguntar
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Āquin', 'quién', 'aa-kin', null, 'āquin = quién' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cān', 'dónde', 'kaan', null, 'cān = dónde' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quēmman', 'cuándo', 'keem-man', null, 'quēmman = cuándo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tleīca', 'por qué', 'tle-ii-ka', null, 'tle = qué; īca = con él, por él' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quēzqui', 'cuántos(as)', 'kees-ki', null, 'quēzqui = cuántos' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tleh inin?', '¿qué es esto?', 'tle'' i-nin', null, 'tleh = qué; inin = esto' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Āquin inin?', '¿quién es este / esta?', 'aa-kin i-nin', null, 'āquin = quién; inin = este, esta' from ct_languages where code = 'nci';

-- nivel 3 · unidad 2: preguntas personales
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Āquin tehhuātl?', '¿quién eres tú?', 'aa-kin te''-waatl', null, 'āquin = quién; tehhuātl = tú' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cān tichāneh?', '¿dónde vives?', 'kaan ti-chaa-ne''', null, 'cān = dónde; ti- = tú; chāneh = vivir en (lit. ser dueño de casa)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nichāneh Tlaxcallān', 'vivo en Tlaxcala', 'ni-chaa-ne'' tlash-kal-laan', null, 'ni- = yo; chāneh = vivir en; Tlaxcallān = Tlaxcala (lugar de tortillas)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tleh ticchīhua?', '¿qué haces?', 'tle'' tik-chii-wa', null, 'tleh = qué; ti- = tú; c- = lo; chīhua = hacer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nitequiti', 'trabajo', 'ni-te-ki-ti', null, 'ni- = yo; tequiti = trabajar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ninomachtia', 'estudio', 'ni-no-mach-ti-a', null, 'ni- = yo; no- = a mí mismo; machtia = enseñar (enseñarse = estudiar)' from ct_languages where code = 'nci';

-- nivel 3 · unidad 3: preguntas sobre otros
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Āquin yehhuātl?', '¿quién es él / ella?', 'aa-kin ye''-waatl', null, 'āquin = quién; yehhuātl = él, ella' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tleh quichīhua?', '¿qué hace él / ella?', 'tle'' ki-chii-wa', null, 'tleh = qué; qui- = lo; chīhua = hacer (sin prefijo: él o ella)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cān chāneh?', '¿dónde vive él / ella?', 'kaan chaa-ne''', null, 'cān = dónde; chāneh = vivir en (sin prefijo: él o ella)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tequiti', 'trabaja', 'te-ki-ti', null, 'tequiti = trabajar (sin prefijo: él o ella)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Momachtia', 'estudia', 'mo-mach-ti-a', null, 'mo- = a sí mismo; machtia = enseñar (sin prefijo: él o ella)' from ct_languages where code = 'nci';

-- nivel 3 · unidad 4: dónde está y qué necesito
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicān', 'aquí', 'ni-kaan', null, 'nicān = aquí' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōmpa', 'allá', 'oom-pa', null, 'ōmpa = allá' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cān cah?', '¿dónde está?', 'kaan ka''', null, 'cān = dónde; cah = estar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicnequi', 'quiero / necesito', 'nik-ne-ki', null, 'ni- = yo; c- = lo; nequi = querer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Monequi', 'se necesita', 'mo-ne-ki', null, 'mo- = (se); nequi = querer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ātl', 'agua', 'aatl', null, 'ātl = agua' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tleh ticnequi?', '¿qué quieres?', 'tle'' tik-ne-ki', null, 'tleh = qué; ti- = tú; c- = lo; nequi = querer' from ct_languages where code = 'nci';

-- nivel 3 · unidad 5: respuestas completas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicān cah', 'aquí está', 'ni-kaan ka''', null, 'nicān = aquí; cah = estar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōmpa cah', 'allá está', 'oom-pa ka''', null, 'ōmpa = allá; cah = estar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicnequi ātl', 'quiero agua', 'nik-ne-ki aatl', null, 'nicnequi = quiero; ātl = agua' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ahmō nicnequi', 'no quiero', 'a''-moo nik-ne-ki', null, 'ahmō = no; nicnequi = quiero' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicmati', 'sé / lo sé', 'nik-ma-ti', null, 'ni- = yo; c- = lo; mati = saber' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ahmō nicmati', 'no sé', 'a''-moo nik-ma-ti', null, 'ahmō = no; nicmati = lo sé' from ct_languages where code = 'nci';

-- nivel 3 · unidad 6: cuántos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ēyi', 'tres', 'ee-yi', null, 'ēyi = tres' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nāhui', 'cuatro', 'naa-wi', null, 'nāhui = cuatro' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mācuīlli', 'cinco', 'maa-kwiil-li', null, 'mā = mano; cuīlli = tomar (lo que cabe en una mano)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quēzqui ticnequi?', '¿cuántos quieres?', 'kees-ki tik-ne-ki', null, 'quēzqui = cuántos; ti- = tú; c- = lo; nequi = querer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicnequi ōme', 'quiero dos', 'nik-ne-ki oo-me', null, 'nicnequi = quiero; ōme = dos' from ct_languages where code = 'nci';

-- nivel 4 · unidad 1: hoy, ayer y mañana
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Āxcān', 'hoy / ahora', 'aash-kaan', null, 'āxcān = hoy, ahora' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yālhua', 'ayer', 'yaal-wa', null, 'yālhua = ayer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Huīptla', 'pasado mañana', 'wiip-tla', null, 'huīptla = pasado mañana' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tōnalli', 'día / sol', 'too-nal-li', null, 'tōnalli = día, calor del sol' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yohualli', 'noche', 'yo-wal-li', null, 'yohualli = noche' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Āxcān nitequiti', 'hoy trabajo', 'aash-kaan ni-te-ki-ti', null, 'āxcān = hoy; nitequiti = trabajo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cualli tōnalli', 'buen día', 'kwal-li too-nal-li', null, 'cualli = bueno; tōnalli = día' from ct_languages where code = 'nci';

-- nivel 4 · unidad 2: pasado y futuro
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōnitequit', 'trabajé', 'oo-ni-te-kit', null, 'ō- = (pasado); ni- = yo; tequit = trabajar (forma del pasado)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nitequitiz', 'trabajaré', 'ni-te-ki-tis', null, 'ni- = yo; tequiti = trabajar; -z = (futuro)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōtitequit', 'trabajaste', 'oo-ti-te-kit', null, 'ō- = (pasado); ti- = tú; tequit = trabajar (forma del pasado)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Titequitiz', 'trabajarás', 'ti-te-ki-tis', null, 'ti- = tú; tequiti = trabajar; -z = (futuro)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōnicoch', 'dormí', 'oo-ni-koch', null, 'ō- = (pasado); ni- = yo; coch = dormir (forma del pasado)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicochiz', 'dormiré', 'ni-ko-chis', null, 'ni- = yo; cochi = dormir; -z = (futuro)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yālhua ōnitequit', 'ayer trabajé', 'yaal-wa oo-ni-te-kit', null, 'yālhua = ayer; ōnitequit = trabajé' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mōztla nitequitiz', 'mañana trabajaré', 'moos-tla ni-te-ki-tis', null, 'mōztla = mañana; nitequitiz = trabajaré' from ct_languages where code = 'nci';

-- nivel 4 · unidad 3: ver y verse
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Niquitta', 'lo / la veo', 'ni-kit-ta', null, 'ni- = yo; qu- = lo, la; itta = ver' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōniquittac', 'lo / la vi', 'oo-ni-kit-tak', null, 'ō- = (pasado); ni- = yo; qu- = lo, la; itta = ver; -c = (pasado)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Niquittaz', 'lo / la veré', 'ni-kit-tas', null, 'ni- = yo; qu- = lo, la; itta = ver; -z = (futuro)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nimitzitta', 'te veo', 'ni-mi-tsit-ta', null, 'ni- = yo; mitz- = te; itta = ver' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōnimitzittac', 'te vi', 'oo-ni-mi-tsit-tak', null, 'ō- = (pasado); ni- = yo; mitz- = te; itta = ver; -c = (pasado)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yālhua ōnimitzittac', 'ayer te vi', 'yaal-wa oo-ni-mi-tsit-tak', null, 'yālhua = ayer; ōnimitzittac = te vi' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mōztla niquittaz', 'mañana lo / la veré', 'moos-tla ni-kit-tas', null, 'mōztla = mañana; niquittaz = lo / la veré' from ct_languages where code = 'nci';

-- nivel 4 · unidad 4: comer, beber e ir
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nitlacuā', 'como', 'ni-tla-kwaa', null, 'ni- = yo; tla- = algo; cuā = comer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōnitlacuah', 'comí', 'oo-ni-tla-kwa''', null, 'ō- = (pasado); ni- = yo; tla- = algo; cuah = comer (forma del pasado)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nitlacuāz', 'comeré', 'ni-tla-kwaas', null, 'ni- = yo; tla- = algo; cuā = comer; -z = (futuro)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nātli', 'bebo', 'naa-tli', null, 'n- = yo; ātli = beber (de ātl, agua)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Niyauh', 'voy', 'ni-yaw', null, 'ni- = yo; yauh = ir' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ōniyah', 'fui', 'oo-ni-ya''', null, 'ō- = (pasado); ni- = yo; yah = ir (forma del pasado)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Niyāz', 'iré', 'ni-yaas', null, 'ni- = yo; yā = ir; -z = (futuro)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Āxcān nitlacuā', 'hoy como', 'aash-kaan ni-tla-kwaa', null, 'āxcān = hoy; nitlacuā = como' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yālhua ōniyah', 'ayer fui', 'yaal-wa oo-ni-ya''', null, 'yālhua = ayer; ōniyah = fui' from ct_languages where code = 'nci';

-- nivel 4 · unidad 5: cuándo y dónde
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yālhua ōniyah ōmpa', 'ayer fui allá', 'yaal-wa oo-ni-ya'' oom-pa', null, 'yālhua = ayer; ōniyah = fui; ōmpa = allá' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mōztla niyāz', 'mañana iré', 'moos-tla ni-yaas', null, 'mōztla = mañana; niyāz = iré' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Āxcān nicān nicah', 'hoy estoy aquí', 'aash-kaan ni-kaan ni-ka''', null, 'āxcān = hoy; nicān = aquí; ni- = yo; cah = estar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicah', 'estoy', 'ni-ka''', null, 'ni- = yo; cah = estar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ticah', 'estás', 'ti-ka''', null, 'ti- = tú; cah = estar' from ct_languages where code = 'nci';

-- nivel 4 · unidad 6: contar lo que pasó
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Achtopa', 'primero', 'ach-to-pa', null, 'achtopa = primero, antes que nada' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Zātepan', 'después', 'saa-te-pan', null, 'zātepan = después' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Niman', 'luego / enseguida', 'ni-man', null, 'niman = luego, enseguida' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Achtopa nitlacuā', 'primero como', 'ach-to-pa ni-tla-kwaa', null, 'achtopa = primero; nitlacuā = como' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Zātepan nitequiti', 'después trabajo', 'saa-te-pan ni-te-ki-ti', null, 'zātepan = después; nitequiti = trabajo' from ct_languages where code = 'nci';

-- nivel 5 · unidad 1: por la mañana
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ninēhua', 'me levanto', 'ni-nee-wa', null, 'ni- = yo; n- = a mí mismo; ēhua = levantarse, partir' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nināltia', 'me baño', 'ni-naal-ti-a', null, 'ni- = yo; n- = a mí mismo; āltia = bañar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Niquīza', 'salgo', 'ni-kii-sa', null, 'ni- = yo; quīza = salir' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nihuāllauh', 'vengo', 'ni-waal-law', null, 'ni- = yo; huāl- = hacia acá; lauh = ir (venir)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cualcān', 'temprano', 'kwal-kaan', null, 'cual = bueno; -cān = lugar, momento (el buen momento)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlanēci', 'amanece', 'tla-nee-si', null, 'tla- = (todo, el mundo); nēci = aparecer, verse' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cualcān ninēhua', 'me levanto temprano', 'kwal-kaan ni-nee-wa', null, 'cualcān = temprano; ninēhua = me levanto' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nihuāllauh nicān', 'vengo aquí', 'ni-waal-law ni-kaan', null, 'nihuāllauh = vengo; nicān = aquí' from ct_languages where code = 'nci';

-- nivel 5 · unidad 2: dormir y comer
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicochi', 'duermo', 'ni-ko-chi', null, 'ni- = yo; cochi = dormir' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlaxcalli', 'tortilla', 'tlash-kal-li', null, 'tlaxcalli = tortilla' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Etl', 'frijol', 'etl', null, 'etl = frijol' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chīlli', 'chile', 'chiil-li', null, 'chīlli = chile' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicqua tlaxcalli', 'como tortilla', 'nik-kwa tlash-kal-li', null, 'ni- = yo; c- = la; qua = comer (cua); tlaxcalli = tortilla' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicqua etl', 'como frijol', 'nik-kwa etl', null, 'ni- = yo; c- = lo; qua = comer (cua); etl = frijol' from ct_languages where code = 'nci';

-- nivel 5 · unidad 3: con otras personas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Titlacuah', 'comemos', 'ti-tla-kwa''', null, 'ti- = nosotros; tla- = algo; cuah = comer; -h = (plural)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Titequitih', 'trabajamos', 'ti-te-ki-ti''', null, 'ti- = nosotros; tequiti = trabajar; -h = (plural)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nohuān', 'conmigo', 'no-waan', null, 'no- = mi; huān = con' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mohuān', 'contigo', 'mo-waan', null, 'mo- = tu; huān = con' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nitlacuā mohuān', 'como contigo', 'ni-tla-kwaa mo-waan', null, 'nitlacuā = como; mohuān = contigo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nonān īhuān nehhuātl titlacuah', 'mi mamá y yo comemos', 'no-naan ii-waan ne''-waatl ti-tla-kwa''', null, 'nonān = mi mamá; īhuān = y; nehhuātl = yo; titlacuah = comemos' from ct_languages where code = 'nci';

-- nivel 5 · unidad 4: mañana, tarde y noche
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Teōtlac', 'tarde', 'te-oo-tlak', null, 'teōtlac = tarde' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlayohua', 'anochece', 'tla-yo-wa', null, 'tla- = (todo, el mundo); yohua = oscurecer, hacerse de noche' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yohualtica', 'en la noche', 'yo-wal-ti-ka', null, 'yohual = noche; -tica = con, durante' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Teōtlac nitequiti', 'en la tarde trabajo', 'te-oo-tlak ni-te-ki-ti', null, 'teōtlac = tarde; nitequiti = trabajo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yohualtica nicochi', 'en la noche duermo', 'yo-wal-ti-ka ni-ko-chi', null, 'yohualtica = en la noche; nicochi = duermo' from ct_languages where code = 'nci';

-- nivel 5 · unidad 5: rutinas en plural
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ticochih', 'dormimos', 'ti-ko-chi''', null, 'ti- = nosotros; cochi = dormir; -h = (plural)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cochih', 'duermen', 'ko-chi''', null, 'cochi = dormir; -h = (plural, sin prefijo: ellos)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlacuah', 'comen', 'tla-kwa''', null, 'tla- = algo; cuah = comer; -h = (plural, sin prefijo: ellos)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tequitih', 'trabajan', 'te-ki-ti''', null, 'tequiti = trabajar; -h = (plural, sin prefijo: ellos)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tehhuān ticochih', 'nosotros dormimos', 'te''-waan ti-ko-chi''', null, 'tehhuān = nosotros; ticochih = dormimos' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yehhuān tlacuah', 'ellos comen', 'ye''-waan tla-kwa''', null, 'yehhuān = ellos; tlacuah = comen' from ct_languages where code = 'nci';

-- nivel 5 · unidad 6: mi día completo
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlanēci, ninēhua', 'amanece y me levanto', 'tla-nee-si ni-nee-wa', null, 'tlanēci = amanece; ninēhua = me levanto' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Niman niquīza', 'luego salgo', 'ni-man ni-kii-sa', null, 'niman = luego; niquīza = salgo' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cualcān nināltia', 'temprano me baño', 'kwal-kaan ni-naal-ti-a', null, 'cualcān = temprano; nināltia = me baño' from ct_languages where code = 'nci';

-- nivel 6 · unidad 1: lo que me gusta
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nēchpāctia', 'me gusta (lit. me alegra)', 'neech-paak-ti-a', null, 'nēch- = me; pāctia = alegrar, dar gusto' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ahmō nēchpāctia', 'no me gusta', 'a''-moo neech-paak-ti-a', null, 'ahmō = no; nēchpāctia = me gusta' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mitzpāctia?', '¿te gusta?', 'mits-paak-ti-a', null, 'mitz- = te; pāctia = alegrar, dar gusto' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Achi', 'un poco', 'a-chi', null, 'achi = un poco' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cenca nēchpāctia', 'me gusta mucho', 'sen-ka neech-paak-ti-a', null, 'cenca = mucho; nēchpāctia = me gusta' from ct_languages where code = 'nci';

-- nivel 6 · unidad 2: lo que quiero
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ticnequi', 'quieres', 'tik-ne-ki', null, 'ti- = tú; c- = lo; nequi = querer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Quinequi', 'quiere', 'ki-ne-ki', null, 'qui- = lo; nequi = querer (sin prefijo: él o ella)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nitlacuāznequi', 'quiero comer', 'ni-tla-kwaas-ne-ki', null, 'ni- = yo; tla- = algo; cuā = comer; -z = (futuro); nequi = querer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nicochiznequi', 'quiero dormir', 'ni-ko-chis-ne-ki', null, 'ni- = yo; cochi = dormir; -z = (futuro); nequi = querer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ahmō nicochiznequi', 'no quiero dormir', 'a''-moo ni-ko-chis-ne-ki', null, 'ahmō = no; nicochiznequi = quiero dormir' from ct_languages where code = 'nci';

-- nivel 6 · unidad 3: pedir y ordenar
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xitlacuā', 'come (tú)', 'shi-tla-kwaa', null, 'xi- = (orden, tú); tla- = algo; cuā = comer' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xicochi', 'duerme (tú)', 'shi-ko-chi', null, 'xi- = (orden, tú); cochi = dormir' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xihuāllauh', 'ven (tú)', 'shi-waal-law', null, 'xi- = (orden, tú); huāl- = hacia acá; lauh = ir (venir)' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ximotlāli', 'siéntate', 'shi-mo-tlaa-li', null, 'xi- = (orden, tú); mo- = a ti mismo; tlāli = poner, sentar' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nimitztlātlauhtia', 'por favor (lit. te lo ruego)', 'ni-mits-tlaa-tlaw-ti-a', null, 'ni- = yo; mitz- = te; tlātlauhtia = rogar, pedir' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nimitztlātlauhtia, xihuāllauh', 'por favor, ven', 'ni-mits-tlaa-tlaw-ti-a shi-waal-law', null, 'nimitztlātlauhtia = por favor; xihuāllauh = ven' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nimitztlātlauhtia, ximotlāli', 'por favor, siéntate', 'ni-mits-tlaa-tlaw-ti-a shi-mo-tlaa-li', null, 'nimitztlātlauhtia = por favor; ximotlāli = siéntate' from ct_languages where code = 'nci';

-- nivel 6 · unidad 4: más y menos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Oc achi', 'más', 'ok a-chi', null, 'oc = aún, todavía; achi = un poco' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Oc achi cualli', 'mejor', 'ok a-chi kwal-li', null, 'oc achi = más; cualli = bueno' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Cenca cualli', 'muy bueno', 'sen-ka kwal-li', null, 'cenca = muy; cualli = bueno' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ahmō cualli', 'no es bueno', 'a''-moo kwal-li', null, 'ahmō = no; cualli = bueno' from ct_languages where code = 'nci';

-- nivel 6 · unidad 5: mis gustos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nēchpāctia ātl', 'me gusta el agua', 'neech-paak-ti-a aatl', null, 'nēchpāctia = me gusta; ātl = agua' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nēchpāctia tlaxcalli', 'me gusta la tortilla', 'neech-paak-ti-a tlash-kal-li', null, 'nēchpāctia = me gusta; tlaxcalli = tortilla' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ahmō nēchpāctia chīlli', 'no me gusta el chile', 'a''-moo neech-paak-ti-a chiil-li', null, 'ahmō = no; nēchpāctia = me gusta; chīlli = chile' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mitzpāctia etl?', '¿te gusta el frijol?', 'mits-paak-ti-a etl', null, 'mitzpāctia = te gusta; etl = frijol' from ct_languages where code = 'nci';

-- nivel 6 · unidad 6: expresión completa
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tleh mitzpāctia?', '¿qué te gusta?', 'tle'' mits-paak-ti-a', null, 'tleh = qué; mitzpāctia = te gusta' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nāhuatlahtōlli', 'idioma náhuatl', 'naa-wa-tla''-tool-li', null, 'nāhua = claro, que se entiende; tlahtōlli = palabra, idioma' from ct_languages where code = 'nci';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nēchpāctia nāhuatlahtōlli', 'me gusta el náhuatl', 'neech-paak-ti-a naa-wa-tla''-tool-li', null, 'nēchpāctia = me gusta; nāhuatlahtōlli = idioma náhuatl' from ct_languages where code = 'nci';

-- ─────────────────────────────────────────────
--  5. rl_unit_vocab — vocabulario por unidad
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 1
and v.word in ('Quēn tinemi?', 'Cualli ninemi', 'Auh in tehhuātl?', 'Ximopanōlti', 'Cualli', 'Quēn');

-- nivel 1 · unidad 2: despedidas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 2
and v.word in ('Cualli', 'Mā timottacān', 'Mōztla', 'Occeppa', 'Mā timottacān mōztla', 'Mā occeppa timottacān');

-- nivel 1 · unidad 3: cómo te llamas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 3
and v.word in ('Quēn motōcā?', 'Notōcā', 'Motōcā', 'Ītōcā', 'Nehhuātl', 'Tehhuātl', 'Yehhuātl', 'Notōcā Xōchitl', 'Quēn ītōcā?');

-- nivel 1 · unidad 4: agradecer y responder
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 4
and v.word in ('Nimitztlazohcāmati', 'Cenca nimitztlazohcāmati', 'Cenca', 'Ahtleh', 'Ahmō', 'Quēmah', 'Quēmah, nimitztlazohcāmati');

-- nivel 1 · unidad 5: cómo me siento
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 5
and v.word in ('Quēn tinemi?', 'Niyōlpāqui', 'Tiyōlpāqui', 'Yōlpāqui', 'Niciyahui', 'Ticiyahui', 'Ciyahui', 'Ninococoa', 'Cenca niyōlpāqui', 'Ahmō niciyahui');

-- nivel 1 · unidad 6: conversación básica
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 6
and v.word in ('Quēn tinemi?', 'Cualli ninemi', 'Auh in tehhuātl?', 'Mā timottacān', 'Quēn motōcā?', 'Notōcā', 'Nimitztlazohcāmati', 'Niyōlpāqui', 'Īhuān', 'Tleh', 'Nehhuātl īhuān tehhuātl', 'Cualli ninemi, auh in tehhuātl?');

-- nivel 2 · unidad 1: pronombres personales
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 1
and v.word in ('Nehhuātl', 'Tehhuātl', 'Yehhuātl', 'Tehhuān', 'Amehhuān', 'Yehhuān', 'Nehhuātl niyōlpāqui', 'Tehhuātl ticiyahui');

-- nivel 2 · unidad 2: la familia
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 2
and v.word in ('Nonān', 'Notah', 'Noconēuh', 'Nochān', 'Inin', 'Inin nonān', 'Inin notah');

-- nivel 2 · unidad 3: cómo es mi familia
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 3
and v.word in ('Cualli', 'Nonān', 'Notah', 'Chicāhuac', 'Huēyi', 'Tepitōn', 'Yancuic', 'Notah chicāhuac', 'Nonān cualli');

-- nivel 2 · unidad 4: hermanos y amigos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 4
and v.word in ('Inin', 'Nocnīuh', 'Noāchcāuh', 'Noiccāuh', 'Telpōchtli', 'Ichpōchtli', 'Inin nocnīuh', 'Inin noiccāuh');

-- nivel 2 · unidad 5: los abuelos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 5
and v.word in ('Nocōl', 'Nocih', 'Huēhueh', 'Ilamatl', 'Tlamatini', 'Nocih tlamatini', 'Nocōl huēhueh');

-- nivel 2 · unidad 6: mi familia completa
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 6
and v.word in ('Īhuān', 'Nonān', 'Notah', 'Nicpia', 'Cē', 'Ōme', 'Noconēhuān', 'Nicpia cē nocnīuh', 'Nicpia ōme noconēhuān');

-- nivel 3 · unidad 1: palabras para preguntar
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 1
and v.word in ('Quēn', 'Tleh', 'Āquin', 'Cān', 'Quēmman', 'Tleīca', 'Quēzqui', 'Tleh inin?', 'Āquin inin?');

-- nivel 3 · unidad 2: preguntas personales
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 2
and v.word in ('Āquin tehhuātl?', 'Cān tichāneh?', 'Nichāneh Tlaxcallān', 'Tleh ticchīhua?', 'Nitequiti', 'Ninomachtia');

-- nivel 3 · unidad 3: preguntas sobre otros
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 3
and v.word in ('Yehhuātl', 'Āquin yehhuātl?', 'Tleh quichīhua?', 'Cān chāneh?', 'Tequiti', 'Momachtia');

-- nivel 3 · unidad 4: dónde está y qué necesito
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 4
and v.word in ('Nicān', 'Ōmpa', 'Cān cah?', 'Nicnequi', 'Monequi', 'Ātl', 'Tleh ticnequi?');

-- nivel 3 · unidad 5: respuestas completas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 5
and v.word in ('Ahmō', 'Nicān cah', 'Ōmpa cah', 'Nicnequi ātl', 'Ahmō nicnequi', 'Nicmati', 'Ahmō nicmati');

-- nivel 3 · unidad 6: cuántos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 6
and v.word in ('Cē', 'Ōme', 'Quēzqui', 'Ēyi', 'Nāhui', 'Mācuīlli', 'Quēzqui ticnequi?', 'Nicnequi ōme');

-- nivel 4 · unidad 1: hoy, ayer y mañana
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 1
and v.word in ('Mōztla', 'Āxcān', 'Yālhua', 'Huīptla', 'Tōnalli', 'Yohualli', 'Āxcān nitequiti', 'Cualli tōnalli');

-- nivel 4 · unidad 2: pasado y futuro
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 2
and v.word in ('Nitequiti', 'Ōnitequit', 'Nitequitiz', 'Ōtitequit', 'Titequitiz', 'Ōnicoch', 'Nicochiz', 'Yālhua ōnitequit', 'Mōztla nitequitiz');

-- nivel 4 · unidad 3: ver y verse
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 3
and v.word in ('Yālhua', 'Niquitta', 'Ōniquittac', 'Niquittaz', 'Nimitzitta', 'Ōnimitzittac', 'Yālhua ōnimitzittac', 'Mōztla niquittaz');

-- nivel 4 · unidad 4: comer, beber e ir
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 4
and v.word in ('Nitlacuā', 'Ōnitlacuah', 'Nitlacuāz', 'Nātli', 'Niyauh', 'Ōniyah', 'Niyāz', 'Āxcān nitlacuā', 'Yālhua ōniyah');

-- nivel 4 · unidad 5: cuándo y dónde
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 5
and v.word in ('Nicān', 'Ōmpa', 'Āxcān', 'Yālhua ōniyah ōmpa', 'Mōztla niyāz', 'Āxcān nicān nicah', 'Nicah', 'Ticah');

-- nivel 4 · unidad 6: contar lo que pasó
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 6
and v.word in ('Nitequiti', 'Nitlacuā', 'Achtopa', 'Zātepan', 'Niman', 'Achtopa nitlacuā', 'Zātepan nitequiti');

-- nivel 5 · unidad 1: por la mañana
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 1
and v.word in ('Ninēhua', 'Nināltia', 'Niquīza', 'Nihuāllauh', 'Cualcān', 'Tlanēci', 'Cualcān ninēhua', 'Nihuāllauh nicān');

-- nivel 5 · unidad 2: dormir y comer
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 2
and v.word in ('Nitlacuā', 'Nicochi', 'Tlaxcalli', 'Etl', 'Chīlli', 'Nicqua tlaxcalli', 'Nicqua etl');

-- nivel 5 · unidad 3: con otras personas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 3
and v.word in ('Nonān', 'Titlacuah', 'Titequitih', 'Nohuān', 'Mohuān', 'Nitlacuā mohuān', 'Nonān īhuān nehhuātl titlacuah');

-- nivel 5 · unidad 4: mañana, tarde y noche
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 4
and v.word in ('Yohualli', 'Tlanēci', 'Nicochi', 'Teōtlac', 'Tlayohua', 'Yohualtica', 'Teōtlac nitequiti', 'Yohualtica nicochi');

-- nivel 5 · unidad 5: rutinas en plural
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 5
and v.word in ('Tehhuān', 'Yehhuān', 'Ticochih', 'Cochih', 'Tlacuah', 'Tequitih', 'Tehhuān ticochih', 'Yehhuān tlacuah');

-- nivel 5 · unidad 6: mi día completo
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 6
and v.word in ('Achtopa', 'Zātepan', 'Niman', 'Teōtlac nitequiti', 'Yohualtica nicochi', 'Tlanēci, ninēhua', 'Niman niquīza', 'Cualcān nināltia');

-- nivel 6 · unidad 1: lo que me gusta
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 1
and v.word in ('Nēchpāctia', 'Ahmō nēchpāctia', 'Mitzpāctia?', 'Cenca', 'Achi', 'Cenca nēchpāctia');

-- nivel 6 · unidad 2: lo que quiero
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 2
and v.word in ('Nicnequi', 'Ahmō nicnequi', 'Ticnequi', 'Quinequi', 'Nitlacuāznequi', 'Nicochiznequi', 'Ahmō nicochiznequi');

-- nivel 6 · unidad 3: pedir y ordenar
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 3
and v.word in ('Xitlacuā', 'Xicochi', 'Xihuāllauh', 'Ximotlāli', 'Nimitztlātlauhtia', 'Nimitztlātlauhtia, xihuāllauh', 'Nimitztlātlauhtia, ximotlāli');

-- nivel 6 · unidad 4: más y menos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 4
and v.word in ('Cualli', 'Cenca', 'Achi', 'Oc achi', 'Oc achi cualli', 'Cenca cualli', 'Ahmō cualli');

-- nivel 6 · unidad 5: mis gustos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 5
and v.word in ('Ātl', 'Tlaxcalli', 'Etl', 'Chīlli', 'Nēchpāctia ātl', 'Nēchpāctia tlaxcalli', 'Ahmō nēchpāctia chīlli', 'Mitzpāctia etl?');

-- nivel 6 · unidad 6: expresión completa
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 6
and v.word in ('Nicnequi', 'Tleh ticnequi?', 'Nēchpāctia', 'Tleh mitzpāctia?', 'Nāhuatlahtōlli', 'Nēchpāctia nāhuatlahtōlli');

-- ─────────────────────────────────────────────
--  6. ejercicios (6 por unidad: 4 opción múltiple + 2 completar)
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Y tú?',
       '["Auh in tehhuātl?"]',
       '["Quēn", "Auh in tehhuātl?", "Ximopanōlti", "Quēn tinemi?"]',
       'citlali',
       'Auh in tehhuātl?: auh (y (une oraciones)) + in (marca lo que sigue) + tehhuātl (tú)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pase / bienvenido(a)',
       '["Ximopanōlti"]',
       '["Cualli ninemi", "Cualli", "Quēn", "Ximopanōlti"]',
       'coltzin',
       'Ximopanōlti: xi- (orden, tú) + mo- (respeto) + panōl (pasar) + -ti (respeto)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bien / bueno',
       '["Cualli"]',
       '["Cualli ninemi", "Auh in tehhuātl?", "Cualli", "Quēn"]',
       'neza',
       'Cualli significa bien / bueno',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cómo',
       '["Quēn"]',
       '["Cualli", "Cualli ninemi", "Quēn", "Auh in tehhuātl?"]',
       'tonatiuh',
       'Quēn significa cómo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Quēn ______?',
       '["tinemi", "Quēn tinemi?", "Quēn tinemi"]',
       null,
       'xochitl',
       'Quēn tinemi?: quēn (cómo) + ti- (tú) + nemi (vivir)',
       20, 'medium',
       '¿Cómo estás? (lit. ¿cómo vives?)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cualli ______',
       '["ninemi", "Cualli ninemi"]',
       null,
       'aquetzalli',
       'Cualli ninemi: cualli (bien) + ni- (yo) + nemi (vivir)',
       20, 'medium',
       'Estoy bien (lit. vivo bien)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 1;

-- nivel 1 · unidad 2: despedidas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mañana',
       '["Mōztla"]',
       '["Mōztla", "Mā timottacān mōztla", "Mā timottacān", "Cualli"]',
       'yohualli',
       'Mōztla significa mañana',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Otra vez',
       '["Occeppa"]',
       '["Cualli", "Mā timottacān", "Mā timottacān mōztla", "Occeppa"]',
       'citlali',
       'Occeppa: oc (aún, otra) + cē (uno) + -ppa (vez)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nos vemos otra vez',
       '["Mā occeppa timottacān"]',
       '["Cualli", "Mōztla", "Mā timottacān mōztla", "Mā occeppa timottacān"]',
       'coltzin',
       'Mā occeppa timottacān: mā (que) + occeppa (otra vez) + timottacān (nos veamos)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bien / bueno',
       '["Cualli"]',
       '["Cualli", "Mā occeppa timottacān", "Occeppa", "Mā timottacān"]',
       'neza',
       'Cualli significa bien / bueno',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mā ______',
       '["timottacān", "Mā timottacān"]',
       null,
       'tonatiuh',
       'Mā timottacān: mā (ojalá, que) + ti- (nosotros) + m- (uno al otro) + itta (ver) + -cān (plural)',
       20, 'medium',
       'Nos vemos (lit. que nos veamos)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mā timottacān ______',
       '["mōztla", "Mā timottacān mōztla"]',
       null,
       'xochitl',
       'mōztla = mañana',
       20, 'medium',
       'Nos vemos mañana'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 2;

-- nivel 1 · unidad 3: cómo te llamas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi nombre / me llamo',
       '["Notōcā"]',
       '["Motōcā", "Ītōcā", "Yehhuātl", "Notōcā"]',
       'aquetzalli',
       'Notōcā: no- (mi) + tōcā (nombre)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tu nombre',
       '["Motōcā"]',
       '["Notōcā", "Motōcā", "Nehhuātl", "Notōcā Xōchitl"]',
       'yohualli',
       'Motōcā: mo- (tu) + tōcā (nombre)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Su nombre (de él o ella)',
       '["Ītōcā"]',
       '["Yehhuātl", "Quēn motōcā?", "Ītōcā", "Notōcā"]',
       'citlali',
       'Ītōcā: ī- (su) + tōcā (nombre)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo',
       '["Nehhuātl"]',
       '["Notōcā Xōchitl", "Notōcā", "Nehhuātl", "Quēn ītōcā?"]',
       'coltzin',
       'Nehhuātl significa yo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Quēn ______?',
       '["motōcā", "Quēn motōcā?", "Quēn motōcā"]',
       null,
       'neza',
       'Quēn motōcā?: quēn (cómo) + mo- (tu) + tōcā (nombre)',
       20, 'medium',
       '¿Cómo te llamas? (lit. ¿cómo es tu nombre?)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Notōcā ______',
       '["Xōchitl", "Notōcā Xōchitl"]',
       null,
       'tonatiuh',
       'Xōchitl = flor (nombre de persona)',
       20, 'medium',
       'Me llamo Xóchitl'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 3;

-- nivel 1 · unidad 4: agradecer y responder
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Gracias (lit. te lo agradezco)',
       '["Nimitztlazohcāmati"]',
       '["Ahmō", "Ahtleh", "Nimitztlazohcāmati", "Cenca nimitztlazohcāmati"]',
       'xochitl',
       'Nimitztlazohcāmati: ni- (yo) + mitz- (te) + tlazohcāmati (agradecer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mucho / muy',
       '["Cenca"]',
       '["Cenca", "Ahmō", "Ahtleh", "Cenca nimitztlazohcāmati"]',
       'aquetzalli',
       'Cenca significa mucho / muy',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'De nada (lit. nada)',
       '["Ahtleh"]',
       '["Cenca", "Cenca nimitztlazohcāmati", "Ahtleh", "Quēmah, nimitztlazohcāmati"]',
       'yohualli',
       'Ahtleh: ah- (no) + tleh (qué, algo)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No',
       '["Ahmō"]',
       '["Quēmah, nimitztlazohcāmati", "Ahmō", "Nimitztlazohcāmati", "Cenca"]',
       'citlali',
       'Ahmō significa no',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cenca ______',
       '["nimitztlazohcāmati", "Cenca nimitztlazohcāmati"]',
       null,
       'coltzin',
       'nimitztlazohcāmati = te lo agradezco',
       20, 'medium',
       'Muchas gracias'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Quēmah, ______',
       '["nimitztlazohcāmati", "Quēmah, nimitztlazohcāmati"]',
       null,
       'neza',
       'nimitztlazohcāmati = gracias',
       20, 'medium',
       'Sí, gracias'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 4;

-- nivel 1 · unidad 5: cómo me siento
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy contento(a)',
       '["Niyōlpāqui"]',
       '["Niyōlpāqui", "Ciyahui", "Ticiyahui", "Ahmō niciyahui"]',
       'tonatiuh',
       'Niyōlpāqui: ni- (yo) + yōl (corazón) + pāqui (alegrarse)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estás contento(a)',
       '["Tiyōlpāqui"]',
       '["Tiyōlpāqui", "Niciyahui", "Ticiyahui", "Ahmō niciyahui"]',
       'xochitl',
       'Tiyōlpāqui: ti- (tú) + yōl (corazón) + pāqui (alegrarse)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Está contento(a)',
       '["Yōlpāqui"]',
       '["Yōlpāqui", "Niyōlpāqui", "Quēn tinemi?", "Ahmō niciyahui"]',
       'aquetzalli',
       'Yōlpāqui: yōl (corazón) + pāqui (alegrarse (sin prefijo: él o ella))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy cansado(a)',
       '["Niciyahui"]',
       '["Tiyōlpāqui", "Cenca niyōlpāqui", "Niciyahui", "Quēn tinemi?"]',
       'yohualli',
       'Niciyahui: ni- (yo) + ciyahui (cansarse)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cenca ______',
       '["niyōlpāqui", "Cenca niyōlpāqui"]',
       null,
       'citlali',
       'niyōlpāqui = estoy contento(a)',
       20, 'medium',
       'Estoy muy contento(a)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ahmō ______',
       '["niciyahui", "Ahmō niciyahui"]',
       null,
       'coltzin',
       'niciyahui = estoy cansado(a)',
       20, 'medium',
       'No estoy cansado(a)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 5;

-- nivel 1 · unidad 6: conversación básica
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Y (une nombres)',
       '["Īhuān"]',
       '["Quēn tinemi?", "Nehhuātl īhuān tehhuātl", "Īhuān", "Nimitztlazohcāmati"]',
       'neza',
       'Īhuān: ī- (su) + huān (con, junto a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Qué',
       '["Tleh"]',
       '["Quēn motōcā?", "Īhuān", "Tleh", "Notōcā"]',
       'tonatiuh',
       'Tleh significa qué',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cómo estás? (lit. ¿cómo vives?)',
       '["Quēn tinemi?"]',
       '["Cualli ninemi, auh in tehhuātl?", "Tleh", "Nimitztlazohcāmati", "Quēn tinemi?"]',
       'xochitl',
       'Quēn tinemi?: quēn (cómo) + ti- (tú) + nemi (vivir)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy bien (lit. vivo bien)',
       '["Cualli ninemi"]',
       '["Nehhuātl īhuān tehhuātl", "Quēn motōcā?", "Notōcā", "Cualli ninemi"]',
       'aquetzalli',
       'Cualli ninemi: cualli (bien) + ni- (yo) + nemi (vivir)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nehhuātl īhuān ______',
       '["tehhuātl", "Nehhuātl īhuān tehhuātl"]',
       null,
       'yohualli',
       'tehhuātl = tú',
       20, 'medium',
       'Yo y tú'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cualli ninemi, auh in ______?',
       '["tehhuātl", "Cualli ninemi, auh in tehhuātl?", "Cualli ninemi, auh in tehhuātl"]',
       null,
       'citlali',
       'Cualli ninemi, auh in tehhuātl?: cualli ninemi (estoy bien) + auh in tehhuātl (¿y tú?)',
       20, 'medium',
       'Estoy bien, ¿y tú?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 1 and u.unit_num = 6;

-- nivel 2 · unidad 1: pronombres personales
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nosotros',
       '["Tehhuān"]',
       '["Nehhuātl niyōlpāqui", "Tehhuān", "Yehhuātl", "Nehhuātl"]',
       'coltzin',
       'Tehhuān significa nosotros',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ustedes',
       '["Amehhuān"]',
       '["Nehhuātl niyōlpāqui", "Yehhuātl", "Yehhuān", "Amehhuān"]',
       'neza',
       'Amehhuān significa ustedes',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ellos / ellas',
       '["Yehhuān"]',
       '["Nehhuātl", "Yehhuān", "Tehhuātl", "Tehhuān"]',
       'tonatiuh',
       'Yehhuān significa ellos / ellas',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo',
       '["Nehhuātl"]',
       '["Nehhuātl", "Tehhuātl ticiyahui", "Amehhuān", "Tehhuān"]',
       'xochitl',
       'Nehhuātl significa yo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nehhuātl ______',
       '["niyōlpāqui", "Nehhuātl niyōlpāqui"]',
       null,
       'aquetzalli',
       'niyōlpāqui = estoy contento(a)',
       20, 'medium',
       'Yo estoy contento(a)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tehhuātl ______',
       '["ticiyahui", "Tehhuātl ticiyahui"]',
       null,
       'yohualli',
       'ticiyahui = estás cansado(a)',
       20, 'medium',
       'Tú estás cansado(a)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 1;

-- nivel 2 · unidad 2: la familia
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi mamá',
       '["Nonān"]',
       '["Inin", "Nochān", "Inin nonān", "Nonān"]',
       'citlali',
       'Nonān: no- (mi) + nān (madre)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi papá',
       '["Notah"]',
       '["Notah", "Inin notah", "Inin", "Inin nonān"]',
       'coltzin',
       'Notah: no- (mi) + tah (padre)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hijo(a)',
       '["Noconēuh"]',
       '["Noconēuh", "Notah", "Nochān", "Nonān"]',
       'neza',
       'Noconēuh: no- (mi) + conēuh (hijo(a) (de conētl, niño))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi casa',
       '["Nochān"]',
       '["Nochān", "Inin nonān", "Notah", "Inin"]',
       'tonatiuh',
       'Nochān: no- (mi) + chān (casa, hogar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Inin ______',
       '["nonān", "Inin nonān"]',
       null,
       'xochitl',
       'nonān = mi mamá',
       20, 'medium',
       'Esta es mi mamá'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Inin ______',
       '["notah", "Inin notah"]',
       null,
       'aquetzalli',
       'notah = mi papá',
       20, 'medium',
       'Este es mi papá'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 2;

-- nivel 2 · unidad 3: cómo es mi familia
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Fuerte',
       '["Chicāhuac"]',
       '["Notah chicāhuac", "Notah", "Huēyi", "Chicāhuac"]',
       'yohualli',
       'Chicāhuac significa fuerte',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Grande',
       '["Huēyi"]',
       '["Nonān cualli", "Huēyi", "Notah chicāhuac", "Tepitōn"]',
       'citlali',
       'Huēyi significa grande',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pequeño(a)',
       '["Tepitōn"]',
       '["Notah", "Nonān cualli", "Nonān", "Tepitōn"]',
       'coltzin',
       'Tepitōn significa pequeño(a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nuevo(a)',
       '["Yancuic"]',
       '["Chicāhuac", "Yancuic", "Notah chicāhuac", "Nonān cualli"]',
       'neza',
       'Yancuic significa nuevo(a)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Notah ______',
       '["chicāhuac", "Notah chicāhuac"]',
       null,
       'tonatiuh',
       'chicāhuac = fuerte',
       20, 'medium',
       'Mi papá es fuerte'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nonān ______',
       '["cualli", "Nonān cualli"]',
       null,
       'xochitl',
       'cualli = buena',
       20, 'medium',
       'Mi mamá es buena'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 3;

-- nivel 2 · unidad 4: hermanos y amigos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi amigo(a)',
       '["Nocnīuh"]',
       '["Inin nocnīuh", "Ichpōchtli", "Inin", "Nocnīuh"]',
       'aquetzalli',
       'Nocnīuh: no- (mi) + cnīuh (amigo, compañero (de icnīuhtli))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hermano mayor',
       '["Noāchcāuh"]',
       '["Noiccāuh", "Telpōchtli", "Noāchcāuh", "Ichpōchtli"]',
       'yohualli',
       'Noāchcāuh: no- (mi) + āchcāuh (hermano mayor)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hermano menor',
       '["Noiccāuh"]',
       '["Noiccāuh", "Telpōchtli", "Inin nocnīuh", "Ichpōchtli"]',
       'citlali',
       'Noiccāuh: no- (mi) + iccāuh (hermano menor)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Muchacho / joven',
       '["Telpōchtli"]',
       '["Inin noiccāuh", "Inin", "Telpōchtli", "Noiccāuh"]',
       'coltzin',
       'Telpōchtli significa muchacho / joven',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Inin ______',
       '["nocnīuh", "Inin nocnīuh"]',
       null,
       'neza',
       'nocnīuh = mi amigo',
       20, 'medium',
       'Este es mi amigo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Inin ______',
       '["noiccāuh", "Inin noiccāuh"]',
       null,
       'tonatiuh',
       'noiccāuh = mi hermano menor',
       20, 'medium',
       'Este es mi hermano menor'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 4;

-- nivel 2 · unidad 5: los abuelos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi abuelo',
       '["Nocōl"]',
       '["Ilamatl", "Nocih tlamatini", "Nocōl", "Nocōl huēhueh"]',
       'xochitl',
       'Nocōl: no- (mi) + cōl (abuelo)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi abuela',
       '["Nocih"]',
       '["Huēhueh", "Ilamatl", "Nocōl huēhueh", "Nocih"]',
       'aquetzalli',
       'Nocih: no- (mi) + cih (abuela)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Anciano',
       '["Huēhueh"]',
       '["Ilamatl", "Huēhueh", "Nocih", "Nocōl huēhueh"]',
       'yohualli',
       'Huēhueh significa anciano',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Anciana',
       '["Ilamatl"]',
       '["Nocōl", "Nocih tlamatini", "Nocōl huēhueh", "Ilamatl"]',
       'citlali',
       'Ilamatl significa anciana',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nocih ______',
       '["tlamatini", "Nocih tlamatini"]',
       null,
       'coltzin',
       'tlamatini = sabia',
       20, 'medium',
       'Mi abuela es sabia'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nocōl ______',
       '["huēhueh", "Nocōl huēhueh"]',
       null,
       'neza',
       'huēhueh = anciano',
       20, 'medium',
       'Mi abuelo es anciano'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 5;

-- nivel 2 · unidad 6: mi familia completa
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tengo',
       '["Nicpia"]',
       '["Nicpia", "Īhuān", "Noconēhuān", "Nicpia ōme noconēhuān"]',
       'tonatiuh',
       'Nicpia: ni- (yo) + c- (lo) + pia (tener, guardar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Uno',
       '["Cē"]',
       '["Nicpia cē nocnīuh", "Cē", "Nonān", "Īhuān"]',
       'xochitl',
       'Cē significa uno',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dos',
       '["Ōme"]',
       '["Cē", "Ōme", "Īhuān", "Nonān"]',
       'aquetzalli',
       'Ōme significa dos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mis hijos',
       '["Noconēhuān"]',
       '["Nonān", "Ōme", "Noconēhuān", "Cē"]',
       'yohualli',
       'Noconēhuān: no- (mi) + conē (hijo) + -huān (plural de lo que se tiene)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nicpia cē ______',
       '["nocnīuh", "Nicpia cē nocnīuh"]',
       null,
       'citlali',
       'nocnīuh = mi amigo',
       20, 'medium',
       'Tengo un amigo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nicpia ōme ______',
       '["noconēhuān", "Nicpia ōme noconēhuān"]',
       null,
       'coltzin',
       'noconēhuān = mis hijos',
       20, 'medium',
       'Tengo dos hijos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 2 and u.unit_num = 6;

-- nivel 3 · unidad 1: palabras para preguntar
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quién',
       '["Āquin"]',
       '["Āquin inin?", "Quēmman", "Āquin", "Cān"]',
       'neza',
       'Āquin significa quién',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dónde',
       '["Cān"]',
       '["Quēn", "Tleh", "Cān", "Quēmman"]',
       'tonatiuh',
       'Cān significa dónde',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cuándo',
       '["Quēmman"]',
       '["Tleīca", "Tleh", "Quēmman", "Quēn"]',
       'xochitl',
       'Quēmman significa cuándo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Por qué',
       '["Tleīca"]',
       '["Tleh inin?", "Quēzqui", "Āquin", "Tleīca"]',
       'aquetzalli',
       'Tleīca: tle (qué) + īca (con él, por él)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tleh ______?',
       '["inin", "Tleh inin?", "Tleh inin"]',
       null,
       'yohualli',
       'inin = esto',
       20, 'medium',
       '¿Qué es esto?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Āquin ______?',
       '["inin", "Āquin inin?", "Āquin inin"]',
       null,
       'citlali',
       'inin = este, esta',
       20, 'medium',
       '¿Quién es este / esta?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 1;

-- nivel 3 · unidad 2: preguntas personales
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Vivo en Tlaxcala',
       '["Nichāneh Tlaxcallān"]',
       '["Nichāneh Tlaxcallān", "Tleh ticchīhua?", "Āquin tehhuātl?", "Cān tichāneh?"]',
       'coltzin',
       'Nichāneh Tlaxcallān: ni- (yo) + chāneh (vivir en) + Tlaxcallān (Tlaxcala (lugar de tortillas))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Qué haces?',
       '["Tleh ticchīhua?"]',
       '["Cān tichāneh?", "Tleh ticchīhua?", "Ninomachtia", "Āquin tehhuātl?"]',
       'neza',
       'Tleh ticchīhua?: tleh (qué) + ti- (tú) + c- (lo) + chīhua (hacer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajo',
       '["Nitequiti"]',
       '["Nitequiti", "Ninomachtia", "Nichāneh Tlaxcallān", "Āquin tehhuātl?"]',
       'tonatiuh',
       'Nitequiti: ni- (yo) + tequiti (trabajar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estudio',
       '["Ninomachtia"]',
       '["Ninomachtia", "Āquin tehhuātl?", "Cān tichāneh?", "Tleh ticchīhua?"]',
       'xochitl',
       'Ninomachtia: ni- (yo) + no- (a mí mismo) + machtia (enseñar (enseñarse = estudiar))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Āquin ______?',
       '["tehhuātl", "Āquin tehhuātl?", "Āquin tehhuātl"]',
       null,
       'aquetzalli',
       'tehhuātl = tú',
       20, 'medium',
       '¿Quién eres tú?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cān ______?',
       '["tichāneh", "Cān tichāneh?", "Cān tichāneh"]',
       null,
       'yohualli',
       'Cān tichāneh?: cān (dónde) + ti- (tú) + chāneh (vivir en (lit. ser dueño de casa))',
       20, 'medium',
       '¿Dónde vives?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 2;

-- nivel 3 · unidad 3: preguntas sobre otros
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Dónde vive él / ella?',
       '["Cān chāneh?"]',
       '["Yehhuātl", "Tequiti", "Tleh quichīhua?", "Cān chāneh?"]',
       'citlali',
       'Cān chāneh?: cān (dónde) + chāneh (vivir en (sin prefijo: él o ella))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabaja',
       '["Tequiti"]',
       '["Tleh quichīhua?", "Cān chāneh?", "Tequiti", "Āquin yehhuātl?"]',
       'coltzin',
       'Tequiti significa trabaja',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estudia',
       '["Momachtia"]',
       '["Āquin yehhuātl?", "Tleh quichīhua?", "Cān chāneh?", "Momachtia"]',
       'neza',
       'Momachtia: mo- (a sí mismo) + machtia (enseñar (sin prefijo: él o ella))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Él / ella',
       '["Yehhuātl"]',
       '["Momachtia", "Yehhuātl", "Tleh quichīhua?", "Āquin yehhuātl?"]',
       'tonatiuh',
       'Yehhuātl significa él / ella',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Āquin ______?',
       '["yehhuātl", "Āquin yehhuātl?", "Āquin yehhuātl"]',
       null,
       'xochitl',
       'yehhuātl = él, ella',
       20, 'medium',
       '¿Quién es él / ella?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tleh ______?',
       '["quichīhua", "Tleh quichīhua?", "Tleh quichīhua"]',
       null,
       'aquetzalli',
       'Tleh quichīhua?: tleh (qué) + qui- (lo) + chīhua (hacer (sin prefijo: él o ella))',
       20, 'medium',
       '¿Qué hace él / ella?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 3;

-- nivel 3 · unidad 4: dónde está y qué necesito
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Aquí',
       '["Nicān"]',
       '["Monequi", "Ōmpa", "Nicān", "Tleh ticnequi?"]',
       'yohualli',
       'Nicān significa aquí',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Allá',
       '["Ōmpa"]',
       '["Ātl", "Nicnequi", "Ōmpa", "Monequi"]',
       'citlali',
       'Ōmpa significa allá',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero / necesito',
       '["Nicnequi"]',
       '["Ōmpa", "Nicnequi", "Tleh ticnequi?", "Nicān"]',
       'coltzin',
       'Nicnequi: ni- (yo) + c- (lo) + nequi (querer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Se necesita',
       '["Monequi"]',
       '["Cān cah?", "Nicnequi", "Tleh ticnequi?", "Monequi"]',
       'neza',
       'Monequi: mo- (se) + nequi (querer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cān ______?',
       '["cah", "Cān cah?", "Cān cah"]',
       null,
       'tonatiuh',
       'cah = estar',
       20, 'medium',
       '¿Dónde está?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tleh ______?',
       '["ticnequi", "Tleh ticnequi?", "Tleh ticnequi"]',
       null,
       'xochitl',
       'Tleh ticnequi?: tleh (qué) + ti- (tú) + c- (lo) + nequi (querer)',
       20, 'medium',
       '¿Qué quieres?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 4;

-- nivel 3 · unidad 5: respuestas completas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero agua',
       '["Nicnequi ātl"]',
       '["Ahmō nicnequi", "Ahmō nicmati", "Nicnequi ātl", "Nicān cah"]',
       'aquetzalli',
       'Nicnequi ātl: nicnequi (quiero) + ātl (agua)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No quiero',
       '["Ahmō nicnequi"]',
       '["Nicnequi ātl", "Ahmō nicnequi", "Ōmpa cah", "Nicmati"]',
       'yohualli',
       'Ahmō nicnequi: ahmō (no) + nicnequi (quiero)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Sé / lo sé',
       '["Nicmati"]',
       '["Ahmō nicnequi", "Nicmati", "Ahmō nicmati", "Ōmpa cah"]',
       'citlali',
       'Nicmati: ni- (yo) + c- (lo) + mati (saber)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No sé',
       '["Ahmō nicmati"]',
       '["Ahmō", "Ōmpa cah", "Ahmō nicnequi", "Ahmō nicmati"]',
       'coltzin',
       'Ahmō nicmati: ahmō (no) + nicmati (lo sé)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nicān ______',
       '["cah", "Nicān cah"]',
       null,
       'neza',
       'cah = estar',
       20, 'medium',
       'Aquí está'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ōmpa ______',
       '["cah", "Ōmpa cah"]',
       null,
       'tonatiuh',
       'cah = estar',
       20, 'medium',
       'Allá está'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 5;

-- nivel 3 · unidad 6: cuántos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tres',
       '["Ēyi"]',
       '["Cē", "Ēyi", "Ōme", "Nicnequi ōme"]',
       'xochitl',
       'Ēyi significa tres',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cuatro',
       '["Nāhui"]',
       '["Mācuīlli", "Ōme", "Nāhui", "Quēzqui"]',
       'aquetzalli',
       'Nāhui significa cuatro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cinco',
       '["Mācuīlli"]',
       '["Cē", "Mācuīlli", "Quēzqui ticnequi?", "Nāhui"]',
       'yohualli',
       'Mācuīlli: mā (mano) + cuīlli (tomar (lo que cabe en una mano))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Uno',
       '["Cē"]',
       '["Mācuīlli", "Ōme", "Ēyi", "Cē"]',
       'citlali',
       'Cē significa uno',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Quēzqui ______?',
       '["ticnequi", "Quēzqui ticnequi?", "Quēzqui ticnequi"]',
       null,
       'coltzin',
       'Quēzqui ticnequi?: quēzqui (cuántos) + ti- (tú) + c- (lo) + nequi (querer)',
       20, 'medium',
       '¿Cuántos quieres?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nicnequi ______',
       '["ōme", "Nicnequi ōme"]',
       null,
       'neza',
       'ōme = dos',
       20, 'medium',
       'Quiero dos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 3 and u.unit_num = 6;

-- nivel 4 · unidad 1: hoy, ayer y mañana
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hoy / ahora',
       '["Āxcān"]',
       '["Tōnalli", "Mōztla", "Āxcān nitequiti", "Āxcān"]',
       'tonatiuh',
       'Āxcān significa hoy / ahora',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ayer',
       '["Yālhua"]',
       '["Tōnalli", "Yālhua", "Āxcān nitequiti", "Āxcān"]',
       'xochitl',
       'Yālhua significa ayer',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pasado mañana',
       '["Huīptla"]',
       '["Huīptla", "Āxcān", "Mōztla", "Tōnalli"]',
       'aquetzalli',
       'Huīptla significa pasado mañana',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Día / sol',
       '["Tōnalli"]',
       '["Huīptla", "Cualli tōnalli", "Tōnalli", "Yālhua"]',
       'yohualli',
       'Tōnalli significa día / sol',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Āxcān ______',
       '["nitequiti", "Āxcān nitequiti"]',
       null,
       'citlali',
       'nitequiti = trabajo',
       20, 'medium',
       'Hoy trabajo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cualli ______',
       '["tōnalli", "Cualli tōnalli"]',
       null,
       'coltzin',
       'tōnalli = día',
       20, 'medium',
       'Buen día'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 1;

-- nivel 4 · unidad 2: pasado y futuro
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajé',
       '["Ōnitequit"]',
       '["Ōnitequit", "Titequitiz", "Mōztla nitequitiz", "Nitequitiz"]',
       'neza',
       'Ōnitequit: ō- (pasado) + ni- (yo) + tequit (trabajar (forma del pasado))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajaré',
       '["Nitequitiz"]',
       '["Yālhua ōnitequit", "Nicochiz", "Nitequitiz", "Nitequiti"]',
       'tonatiuh',
       'Nitequitiz: ni- (yo) + tequiti (trabajar) + -z (futuro)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajaste',
       '["Ōtitequit"]',
       '["Ōnicoch", "Ōnitequit", "Ōtitequit", "Yālhua ōnitequit"]',
       'xochitl',
       'Ōtitequit: ō- (pasado) + ti- (tú) + tequit (trabajar (forma del pasado))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajarás',
       '["Titequitiz"]',
       '["Mōztla nitequitiz", "Yālhua ōnitequit", "Nitequitiz", "Titequitiz"]',
       'aquetzalli',
       'Titequitiz: ti- (tú) + tequiti (trabajar) + -z (futuro)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Yālhua ______',
       '["ōnitequit", "Yālhua ōnitequit"]',
       null,
       'yohualli',
       'ōnitequit = trabajé',
       20, 'medium',
       'Ayer trabajé'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mōztla ______',
       '["nitequitiz", "Mōztla nitequitiz"]',
       null,
       'citlali',
       'nitequitiz = trabajaré',
       20, 'medium',
       'Mañana trabajaré'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 2;

-- nivel 4 · unidad 3: ver y verse
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lo / la veo',
       '["Niquitta"]',
       '["Yālhua", "Niquittaz", "Ōnimitzittac", "Niquitta"]',
       'coltzin',
       'Niquitta: ni- (yo) + qu- (lo, la) + itta (ver)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lo / la vi',
       '["Ōniquittac"]',
       '["Niquitta", "Mōztla niquittaz", "Ōniquittac", "Nimitzitta"]',
       'neza',
       'Ōniquittac: ō- (pasado) + ni- (yo) + qu- (lo, la) + itta (ver) + -c (pasado)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lo / la veré',
       '["Niquittaz"]',
       '["Niquittaz", "Nimitzitta", "Yālhua ōnimitzittac", "Mōztla niquittaz"]',
       'tonatiuh',
       'Niquittaz: ni- (yo) + qu- (lo, la) + itta (ver) + -z (futuro)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Te veo',
       '["Nimitzitta"]',
       '["Nimitzitta", "Ōnimitzittac", "Mōztla niquittaz", "Ōniquittac"]',
       'xochitl',
       'Nimitzitta: ni- (yo) + mitz- (te) + itta (ver)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Yālhua ______',
       '["ōnimitzittac", "Yālhua ōnimitzittac"]',
       null,
       'aquetzalli',
       'ōnimitzittac = te vi',
       20, 'medium',
       'Ayer te vi'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mōztla ______',
       '["niquittaz", "Mōztla niquittaz"]',
       null,
       'yohualli',
       'niquittaz = lo / la veré',
       20, 'medium',
       'Mañana lo / la veré'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 3;

-- nivel 4 · unidad 4: comer, beber e ir
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Como',
       '["Nitlacuā"]',
       '["Ōnitlacuah", "Niyauh", "Nitlacuā", "Āxcān nitlacuā"]',
       'citlali',
       'Nitlacuā: ni- (yo) + tla- (algo) + cuā (comer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comí',
       '["Ōnitlacuah"]',
       '["Nitlacuā", "Niyāz", "Āxcān nitlacuā", "Ōnitlacuah"]',
       'coltzin',
       'Ōnitlacuah: ō- (pasado) + ni- (yo) + tla- (algo) + cuah (comer (forma del pasado))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comeré',
       '["Nitlacuāz"]',
       '["Niyauh", "Ōnitlacuah", "Nitlacuāz", "Nitlacuā"]',
       'neza',
       'Nitlacuāz: ni- (yo) + tla- (algo) + cuā (comer) + -z (futuro)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bebo',
       '["Nātli"]',
       '["Ōnitlacuah", "Yālhua ōniyah", "Nātli", "Niyauh"]',
       'tonatiuh',
       'Nātli: n- (yo) + ātli (beber (de ātl, agua))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Āxcān ______',
       '["nitlacuā", "Āxcān nitlacuā"]',
       null,
       'xochitl',
       'nitlacuā = como',
       20, 'medium',
       'Hoy como'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Yālhua ______',
       '["ōniyah", "Yālhua ōniyah"]',
       null,
       'aquetzalli',
       'ōniyah = fui',
       20, 'medium',
       'Ayer fui'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 4;

-- nivel 4 · unidad 5: cuándo y dónde
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hoy estoy aquí',
       '["Āxcān nicān nicah"]',
       '["Ōmpa", "Āxcān nicān nicah", "Nicān", "Nicah"]',
       'yohualli',
       'Āxcān nicān nicah: āxcān (hoy) + nicān (aquí) + ni- (yo) + cah (estar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy',
       '["Nicah"]',
       '["Āxcān nicān nicah", "Āxcān", "Nicah", "Nicān"]',
       'citlali',
       'Nicah: ni- (yo) + cah (estar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estás',
       '["Ticah"]',
       '["Ticah", "Nicān", "Yālhua ōniyah ōmpa", "Mōztla niyāz"]',
       'coltzin',
       'Ticah: ti- (tú) + cah (estar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Aquí',
       '["Nicān"]',
       '["Ōmpa", "Nicān", "Nicah", "Āxcān nicān nicah"]',
       'neza',
       'Nicān significa aquí',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Yālhua ōniyah ______',
       '["ōmpa", "Yālhua ōniyah ōmpa"]',
       null,
       'tonatiuh',
       'ōmpa = allá',
       20, 'medium',
       'Ayer fui allá'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mōztla ______',
       '["niyāz", "Mōztla niyāz"]',
       null,
       'xochitl',
       'niyāz = iré',
       20, 'medium',
       'Mañana iré'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 5;

-- nivel 4 · unidad 6: contar lo que pasó
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Primero',
       '["Achtopa"]',
       '["Niman", "Achtopa", "Zātepan nitequiti", "Nitequiti"]',
       'aquetzalli',
       'Achtopa significa primero',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Después',
       '["Zātepan"]',
       '["Zātepan", "Niman", "Nitlacuā", "Zātepan nitequiti"]',
       'yohualli',
       'Zātepan significa después',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Luego / enseguida',
       '["Niman"]',
       '["Achtopa", "Nitequiti", "Zātepan", "Niman"]',
       'citlali',
       'Niman significa luego / enseguida',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajo',
       '["Nitequiti"]',
       '["Niman", "Nitequiti", "Zātepan", "Achtopa"]',
       'coltzin',
       'Nitequiti: ni- (yo) + tequiti (trabajar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Achtopa ______',
       '["nitlacuā", "Achtopa nitlacuā"]',
       null,
       'neza',
       'nitlacuā = como',
       20, 'medium',
       'Primero como'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Zātepan ______',
       '["nitequiti", "Zātepan nitequiti"]',
       null,
       'tonatiuh',
       'nitequiti = trabajo',
       20, 'medium',
       'Después trabajo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 4 and u.unit_num = 6;

-- nivel 5 · unidad 1: por la mañana
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me levanto',
       '["Ninēhua"]',
       '["Niquīza", "Tlanēci", "Ninēhua", "Nināltia"]',
       'xochitl',
       'Ninēhua: ni- (yo) + n- (a mí mismo) + ēhua (levantarse, partir)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me baño',
       '["Nināltia"]',
       '["Tlanēci", "Nihuāllauh", "Ninēhua", "Nināltia"]',
       'aquetzalli',
       'Nināltia: ni- (yo) + n- (a mí mismo) + āltia (bañar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Salgo',
       '["Niquīza"]',
       '["Nihuāllauh", "Niquīza", "Nihuāllauh nicān", "Nināltia"]',
       'yohualli',
       'Niquīza: ni- (yo) + quīza (salir)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Vengo',
       '["Nihuāllauh"]',
       '["Nihuāllauh", "Ninēhua", "Nihuāllauh nicān", "Niquīza"]',
       'citlali',
       'Nihuāllauh: ni- (yo) + huāl- (hacia acá) + lauh (ir (venir))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cualcān ______',
       '["ninēhua", "Cualcān ninēhua"]',
       null,
       'coltzin',
       'ninēhua = me levanto',
       20, 'medium',
       'Me levanto temprano'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nihuāllauh ______',
       '["nicān", "Nihuāllauh nicān"]',
       null,
       'neza',
       'nicān = aquí',
       20, 'medium',
       'Vengo aquí'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 1;

-- nivel 5 · unidad 2: dormir y comer
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duermo',
       '["Nicochi"]',
       '["Nicochi", "Nicqua tlaxcalli", "Nicqua etl", "Tlaxcalli"]',
       'tonatiuh',
       'Nicochi: ni- (yo) + cochi (dormir)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tortilla',
       '["Tlaxcalli"]',
       '["Nicochi", "Etl", "Nicqua etl", "Tlaxcalli"]',
       'xochitl',
       'Tlaxcalli significa tortilla',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Frijol',
       '["Etl"]',
       '["Etl", "Nicochi", "Nicqua tlaxcalli", "Nicqua etl"]',
       'aquetzalli',
       'Etl significa frijol',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Chile',
       '["Chīlli"]',
       '["Nicochi", "Etl", "Chīlli", "Tlaxcalli"]',
       'yohualli',
       'Chīlli significa chile',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nicqua ______',
       '["tlaxcalli", "Nicqua tlaxcalli"]',
       null,
       'citlali',
       'tlaxcalli = tortilla',
       20, 'medium',
       'Como tortilla'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nicqua ______',
       '["etl", "Nicqua etl"]',
       null,
       'coltzin',
       'etl = frijol',
       20, 'medium',
       'Como frijol'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 2;

-- nivel 5 · unidad 3: con otras personas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comemos',
       '["Titlacuah"]',
       '["Mohuān", "Titlacuah", "Nitlacuā mohuān", "Titequitih"]',
       'neza',
       'Titlacuah: ti- (nosotros) + tla- (algo) + cuah (comer) + -h (plural)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajamos',
       '["Titequitih"]',
       '["Titlacuah", "Nonān īhuān nehhuātl titlacuah", "Titequitih", "Nitlacuā mohuān"]',
       'tonatiuh',
       'Titequitih: ti- (nosotros) + tequiti (trabajar) + -h (plural)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Conmigo',
       '["Nohuān"]',
       '["Nonān īhuān nehhuātl titlacuah", "Nonān", "Mohuān", "Nohuān"]',
       'xochitl',
       'Nohuān: no- (mi) + huān (con)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Contigo',
       '["Mohuān"]',
       '["Mohuān", "Titlacuah", "Nonān", "Titequitih"]',
       'aquetzalli',
       'Mohuān: mo- (tu) + huān (con)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nitlacuā ______',
       '["mohuān", "Nitlacuā mohuān"]',
       null,
       'yohualli',
       'mohuān = contigo',
       20, 'medium',
       'Como contigo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nonān īhuān nehhuātl ______',
       '["titlacuah", "Nonān īhuān nehhuātl titlacuah"]',
       null,
       'citlali',
       'titlacuah = comemos',
       20, 'medium',
       'Mi mamá y yo comemos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 3;

-- nivel 5 · unidad 4: mañana, tarde y noche
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tarde',
       '["Teōtlac"]',
       '["Tlanēci", "Nicochi", "Teōtlac", "Teōtlac nitequiti"]',
       'coltzin',
       'Teōtlac significa tarde',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Anochece',
       '["Tlayohua"]',
       '["Tlayohua", "Yohualtica nicochi", "Yohualli", "Teōtlac"]',
       'neza',
       'Tlayohua: tla- (todo, el mundo) + yohua (oscurecer, hacerse de noche)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'En la noche',
       '["Yohualtica"]',
       '["Yohualtica nicochi", "Yohualtica", "Tlayohua", "Teōtlac"]',
       'tonatiuh',
       'Yohualtica: yohual (noche) + -tica (con, durante)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Noche',
       '["Yohualli"]',
       '["Yohualli", "Yohualtica", "Teōtlac", "Yohualtica nicochi"]',
       'xochitl',
       'Yohualli significa noche',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Teōtlac ______',
       '["nitequiti", "Teōtlac nitequiti"]',
       null,
       'aquetzalli',
       'nitequiti = trabajo',
       20, 'medium',
       'En la tarde trabajo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Yohualtica ______',
       '["nicochi", "Yohualtica nicochi"]',
       null,
       'yohualli',
       'nicochi = duermo',
       20, 'medium',
       'En la noche duermo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 4;

-- nivel 5 · unidad 5: rutinas en plural
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dormimos',
       '["Ticochih"]',
       '["Tehhuān ticochih", "Tehhuān", "Ticochih", "Tequitih"]',
       'citlali',
       'Ticochih: ti- (nosotros) + cochi (dormir) + -h (plural)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duermen',
       '["Cochih"]',
       '["Tlacuah", "Tehhuān ticochih", "Cochih", "Tehhuān"]',
       'coltzin',
       'Cochih: cochi (dormir) + -h (plural, sin prefijo: ellos)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comen',
       '["Tlacuah"]',
       '["Yehhuān", "Cochih", "Tlacuah", "Yehhuān tlacuah"]',
       'neza',
       'Tlacuah: tla- (algo) + cuah (comer) + -h (plural, sin prefijo: ellos)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajan',
       '["Tequitih"]',
       '["Yehhuān", "Tehhuān ticochih", "Ticochih", "Tequitih"]',
       'tonatiuh',
       'Tequitih: tequiti (trabajar) + -h (plural, sin prefijo: ellos)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tehhuān ______',
       '["ticochih", "Tehhuān ticochih"]',
       null,
       'xochitl',
       'ticochih = dormimos',
       20, 'medium',
       'Nosotros dormimos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Yehhuān ______',
       '["tlacuah", "Yehhuān tlacuah"]',
       null,
       'aquetzalli',
       'tlacuah = comen',
       20, 'medium',
       'Ellos comen'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 5;

-- nivel 5 · unidad 6: mi día completo
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Temprano me baño',
       '["Cualcān nināltia"]',
       '["Achtopa", "Tlanēci, ninēhua", "Cualcān nināltia", "Niman niquīza"]',
       'yohualli',
       'Cualcān nināltia: cualcān (temprano) + nināltia (me baño)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Primero',
       '["Achtopa"]',
       '["Zātepan", "Yohualtica nicochi", "Cualcān nināltia", "Achtopa"]',
       'citlali',
       'Achtopa significa primero',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Después',
       '["Zātepan"]',
       '["Achtopa", "Niman niquīza", "Niman", "Zātepan"]',
       'coltzin',
       'Zātepan significa después',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Luego / enseguida',
       '["Niman"]',
       '["Niman", "Tlanēci, ninēhua", "Cualcān nināltia", "Zātepan"]',
       'neza',
       'Niman significa luego / enseguida',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tlanēci, ______',
       '["ninēhua", "Tlanēci, ninēhua"]',
       null,
       'tonatiuh',
       'ninēhua = me levanto',
       20, 'medium',
       'Amanece y me levanto'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Niman ______',
       '["niquīza", "Niman niquīza"]',
       null,
       'xochitl',
       'niquīza = salgo',
       20, 'medium',
       'Luego salgo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 5 and u.unit_num = 6;

-- nivel 6 · unidad 1: lo que me gusta
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me gusta (lit. me alegra)',
       '["Nēchpāctia"]',
       '["Cenca nēchpāctia", "Achi", "Nēchpāctia", "Cenca"]',
       'aquetzalli',
       'Nēchpāctia: nēch- (me) + pāctia (alegrar, dar gusto)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Te gusta?',
       '["Mitzpāctia?"]',
       '["Nēchpāctia", "Mitzpāctia?", "Cenca nēchpāctia", "Ahmō nēchpāctia"]',
       'yohualli',
       'Mitzpāctia?: mitz- (te) + pāctia (alegrar, dar gusto)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Un poco',
       '["Achi"]',
       '["Mitzpāctia?", "Achi", "Nēchpāctia", "Ahmō nēchpāctia"]',
       'citlali',
       'Achi significa un poco',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mucho / muy',
       '["Cenca"]',
       '["Ahmō nēchpāctia", "Cenca", "Achi", "Mitzpāctia?"]',
       'coltzin',
       'Cenca significa mucho / muy',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ahmō ______',
       '["nēchpāctia", "Ahmō nēchpāctia"]',
       null,
       'neza',
       'nēchpāctia = me gusta',
       20, 'medium',
       'No me gusta'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Cenca ______',
       '["nēchpāctia", "Cenca nēchpāctia"]',
       null,
       'tonatiuh',
       'nēchpāctia = me gusta',
       20, 'medium',
       'Me gusta mucho'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 1;

-- nivel 6 · unidad 2: lo que quiero
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quieres',
       '["Ticnequi"]',
       '["Nicochiznequi", "Nitlacuāznequi", "Ticnequi", "Nicnequi"]',
       'xochitl',
       'Ticnequi: ti- (tú) + c- (lo) + nequi (querer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiere',
       '["Quinequi"]',
       '["Nicnequi", "Ticnequi", "Quinequi", "Nitlacuāznequi"]',
       'aquetzalli',
       'Quinequi: qui- (lo) + nequi (querer (sin prefijo: él o ella))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero comer',
       '["Nitlacuāznequi"]',
       '["Nitlacuāznequi", "Nicnequi", "Quinequi", "Nicochiznequi"]',
       'yohualli',
       'Nitlacuāznequi: ni- (yo) + tla- (algo) + cuā (comer) + -z (futuro) + nequi (querer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero dormir',
       '["Nicochiznequi"]',
       '["Nicochiznequi", "Ahmō nicnequi", "Ticnequi", "Nicnequi"]',
       'citlali',
       'Nicochiznequi: ni- (yo) + cochi (dormir) + -z (futuro) + nequi (querer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ahmō ______',
       '["nicochiznequi", "Ahmō nicochiznequi"]',
       null,
       'coltzin',
       'nicochiznequi = quiero dormir',
       20, 'medium',
       'No quiero dormir'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ahmō ______',
       '["nicnequi", "Ahmō nicnequi"]',
       null,
       'neza',
       'nicnequi = quiero',
       20, 'medium',
       'No quiero'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 2;

-- nivel 6 · unidad 3: pedir y ordenar
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Come (tú)',
       '["Xitlacuā"]',
       '["Nimitztlātlauhtia", "Nimitztlātlauhtia, xihuāllauh", "Nimitztlātlauhtia, ximotlāli", "Xitlacuā"]',
       'tonatiuh',
       'Xitlacuā: xi- (orden, tú) + tla- (algo) + cuā (comer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duerme (tú)',
       '["Xicochi"]',
       '["Xitlacuā", "Xicochi", "Nimitztlātlauhtia, ximotlāli", "Ximotlāli"]',
       'xochitl',
       'Xicochi: xi- (orden, tú) + cochi (dormir)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ven (tú)',
       '["Xihuāllauh"]',
       '["Ximotlāli", "Xicochi", "Nimitztlātlauhtia, xihuāllauh", "Xihuāllauh"]',
       'aquetzalli',
       'Xihuāllauh: xi- (orden, tú) + huāl- (hacia acá) + lauh (ir (venir))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Siéntate',
       '["Ximotlāli"]',
       '["Xihuāllauh", "Xicochi", "Ximotlāli", "Xitlacuā"]',
       'yohualli',
       'Ximotlāli: xi- (orden, tú) + mo- (a ti mismo) + tlāli (poner, sentar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nimitztlātlauhtia, ______',
       '["xihuāllauh", "Nimitztlātlauhtia, xihuāllauh"]',
       null,
       'citlali',
       'xihuāllauh = ven',
       20, 'medium',
       'Por favor, ven'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nimitztlātlauhtia, ______',
       '["ximotlāli", "Nimitztlātlauhtia, ximotlāli"]',
       null,
       'coltzin',
       'ximotlāli = siéntate',
       20, 'medium',
       'Por favor, siéntate'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 3;

-- nivel 6 · unidad 4: más y menos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Muy bueno',
       '["Cenca cualli"]',
       '["Cenca", "Ahmō cualli", "Cenca cualli", "Achi"]',
       'neza',
       'Cenca cualli: cenca (muy) + cualli (bueno)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No es bueno',
       '["Ahmō cualli"]',
       '["Cenca", "Oc achi cualli", "Achi", "Ahmō cualli"]',
       'tonatiuh',
       'Ahmō cualli: ahmō (no) + cualli (bueno)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bien / bueno',
       '["Cualli"]',
       '["Cualli", "Oc achi", "Cenca", "Oc achi cualli"]',
       'xochitl',
       'Cualli significa bien / bueno',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mucho / muy',
       '["Cenca"]',
       '["Cenca cualli", "Cualli", "Cenca", "Ahmō cualli"]',
       'aquetzalli',
       'Cenca significa mucho / muy',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Oc ______',
       '["achi", "Oc achi"]',
       null,
       'yohualli',
       'achi = un poco',
       20, 'medium',
       'Más'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Oc achi ______',
       '["cualli", "Oc achi cualli"]',
       null,
       'citlali',
       'cualli = bueno',
       20, 'medium',
       'Mejor'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 4;

-- nivel 6 · unidad 5: mis gustos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No me gusta el chile',
       '["Ahmō nēchpāctia chīlli"]',
       '["Tlaxcalli", "Mitzpāctia etl?", "Ahmō nēchpāctia chīlli", "Nēchpāctia ātl"]',
       'coltzin',
       'Ahmō nēchpāctia chīlli: ahmō (no) + nēchpāctia (me gusta) + chīlli (chile)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Te gusta el frijol?',
       '["Mitzpāctia etl?"]',
       '["Etl", "Chīlli", "Nēchpāctia tlaxcalli", "Mitzpāctia etl?"]',
       'neza',
       'Mitzpāctia etl?: mitzpāctia (te gusta) + etl (frijol)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Agua',
       '["Ātl"]',
       '["Tlaxcalli", "Ātl", "Etl", "Nēchpāctia tlaxcalli"]',
       'tonatiuh',
       'Ātl significa agua',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tortilla',
       '["Tlaxcalli"]',
       '["Mitzpāctia etl?", "Tlaxcalli", "Chīlli", "Ātl"]',
       'xochitl',
       'Tlaxcalli significa tortilla',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nēchpāctia ______',
       '["ātl", "Nēchpāctia ātl"]',
       null,
       'aquetzalli',
       'ātl = agua',
       20, 'medium',
       'Me gusta el agua'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nēchpāctia ______',
       '["tlaxcalli", "Nēchpāctia tlaxcalli"]',
       null,
       'yohualli',
       'tlaxcalli = tortilla',
       20, 'medium',
       'Me gusta la tortilla'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 5;

-- nivel 6 · unidad 6: expresión completa
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Idioma náhuatl',
       '["Nāhuatlahtōlli"]',
       '["Nēchpāctia", "Nicnequi", "Tleh ticnequi?", "Nāhuatlahtōlli"]',
       'citlali',
       'Nāhuatlahtōlli: nāhua (claro, que se entiende) + tlahtōlli (palabra, idioma)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero / necesito',
       '["Nicnequi"]',
       '["Tleh mitzpāctia?", "Nicnequi", "Nēchpāctia nāhuatlahtōlli", "Nāhuatlahtōlli"]',
       'coltzin',
       'Nicnequi: ni- (yo) + c- (lo) + nequi (querer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Qué quieres?',
       '["Tleh ticnequi?"]',
       '["Nāhuatlahtōlli", "Nicnequi", "Tleh ticnequi?", "Nēchpāctia nāhuatlahtōlli"]',
       'neza',
       'Tleh ticnequi?: tleh (qué) + ti- (tú) + c- (lo) + nequi (querer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me gusta (lit. me alegra)',
       '["Nēchpāctia"]',
       '["Tleh mitzpāctia?", "Nēchpāctia", "Tleh ticnequi?", "Nāhuatlahtōlli"]',
       'tonatiuh',
       'Nēchpāctia: nēch- (me) + pāctia (alegrar, dar gusto)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tleh ______?',
       '["mitzpāctia", "Tleh mitzpāctia?", "Tleh mitzpāctia"]',
       null,
       'xochitl',
       'mitzpāctia = te gusta',
       20, 'medium',
       '¿Qué te gusta?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nēchpāctia ______',
       '["nāhuatlahtōlli", "Nēchpāctia nāhuatlahtōlli"]',
       null,
       'aquetzalli',
       'nāhuatlahtōlli = idioma náhuatl',
       20, 'medium',
       'Me gusta el náhuatl'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'nci' and l.level_num = 6 and u.unit_num = 6;

-- ─────────────────────────────────────────────
--  7. sistema de escritura
-- ─────────────────────────────────────────────
insert into ct_writing_systems (language_id, system_type, system_name, description, characters, notes)
select id, 'syllabary', 'alfabeto clásico',
       'Ortografía tradicional del náhuatl clásico (Molina, Carochi) con macrón para la vocal larga y h para el saltillo. Borrador pendiente de revisar con especialistas.',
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
        "example": "Ahmō"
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
        "example": "Occeppa"
    },
    {
        "type": "consonant",
        "letter": "c",
        "pronunciation": "k / s",
        "syllables": {
            "a": "ca (ka)",
            "e": "ce (se)",
            "i": "ci (si)",
            "o": "co (ko)"
        },
        "example": "Cenca"
    },
    {
        "type": "consonant",
        "letter": "h",
        "pronunciation": "saltillo",
        "syllables": {
            "a": "ah (a'')",
            "e": "eh (e'')",
            "i": "ih (i'')",
            "o": "oh (o'')"
        },
        "example": "Ahmō"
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
        "example": "Ilamatl"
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
        "example": "Mōztla"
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
        "example": "Nonān"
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
        "example": "Tepitōn"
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
        "example": "Tōnalli"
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
        "example": "Xōchitl"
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
        "example": "Yohualli"
    },
    {
        "type": "consonant",
        "letter": "z",
        "pronunciation": "s",
        "syllables": {
            "a": "za (sa)",
            "e": null,
            "i": null,
            "o": "zo (so)"
        },
        "example": "Mōztla"
    },
    {
        "type": "digraph",
        "letter": "qu",
        "pronunciation": "k",
        "syllables": {
            "a": null,
            "e": "que (ke)",
            "i": "qui (ki)",
            "o": null
        },
        "example": "Quēmah"
    },
    {
        "type": "digraph",
        "letter": "ch",
        "pronunciation": "ch",
        "syllables": {
            "a": "cha",
            "e": "che",
            "i": "chi",
            "o": "cho"
        },
        "example": "Chicāhuac"
    },
    {
        "type": "digraph",
        "letter": "cu",
        "pronunciation": "kw",
        "syllables": {
            "a": "cua (kwa)",
            "e": "cue (kwe)",
            "i": "cui (kwi)",
            "o": null
        },
        "example": "Cualli"
    },
    {
        "type": "digraph",
        "letter": "uc",
        "pronunciation": "kw",
        "syllables": {
            "a": null,
            "e": null,
            "i": null,
            "o": null
        },
        "example": "Yancuic"
    },
    {
        "type": "digraph",
        "letter": "hu",
        "pronunciation": "w",
        "syllables": {
            "a": "hua (wa)",
            "e": "hue (we)",
            "i": "hui (wi)",
            "o": "huo (wo)"
        },
        "example": "Huēyi"
    },
    {
        "type": "digraph",
        "letter": "uh",
        "pronunciation": "w",
        "syllables": {
            "a": null,
            "e": null,
            "i": null,
            "o": null
        },
        "example": "Nocnīuh"
    },
    {
        "type": "digraph",
        "letter": "tz",
        "pronunciation": "ts",
        "syllables": {
            "a": "tza (tsa)",
            "e": "tze (tse)",
            "i": "tzi (tsi)",
            "o": "tzo (tso)"
        },
        "example": "Nimitzitta"
    },
    {
        "type": "digraph",
        "letter": "tl",
        "pronunciation": "tl",
        "syllables": {
            "a": "tla",
            "e": "tle",
            "i": "tli",
            "o": "tlo"
        },
        "example": "Tlaxcalli"
    },
    {
        "type": "longVowel",
        "letter": "ā",
        "pronunciation": "aa",
        "syllables": {
            "a": "ā (aa)"
        },
        "example": "Ātl"
    },
    {
        "type": "longVowel",
        "letter": "ē",
        "pronunciation": "ee",
        "syllables": {
            "e": "ē (ee)"
        },
        "example": "Ēyi"
    },
    {
        "type": "longVowel",
        "letter": "ī",
        "pronunciation": "ii",
        "syllables": {
            "i": "ī (ii)"
        },
        "example": "Īhuān"
    },
    {
        "type": "longVowel",
        "letter": "ō",
        "pronunciation": "oo",
        "syllables": {
            "o": "ō (oo)"
        },
        "example": "Ōme"
    }
]',
       '["Ortografía tradicional de Molina y Carochi, con macrón para la vocal larga y h para el saltillo", "C antes de a y o, y qu antes de e e i, suenan k: calli, quēmah", "C antes de e e i, y la z, suenan s: cenca, mōztla", "Cu y uc suenan kw: cualli, yancuic; hu y uh suenan w: huēyi, nocnīuh", "Ch, tl, tz, cu y hu representan un solo sonido y no se separan al silabear", "El macrón marca la vocal larga: ā, ē, ī, ō (ātl agua, nāhui cuatro, ōme dos)", "La h marca el saltillo (corte de voz): quēmah, ahmō, tehhuātl", "La x suena como sh: xōchitl", "No se usan acentos del español"]'
from ct_languages where code = 'nci';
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
    where la.code = 'nci' and l.level_num = 1 and u.unit_num = 1
) u
where usr.username = 'tetecuhtli';

-- ─────────────────────────────────────────────
--  9. ta_user_stats — registro inicial para el usuario demo
-- ─────────────────────────────────────────────
insert into ta_user_stats (user_id, language_id, words_learned, lessons_done, perfect_less, days_studied, best_streak, total_mins)
select usr.id, la.id, 0, 0, 0, 0, 0, 0
from ta_users usr
cross join ct_languages la
where usr.username = 'tetecuhtli' and la.code = 'nci';

commit;

-- ─────────────────────────────────────────────
--  verificación
--  esperado: ct_levels 6 · ct_units 36 · ct_vocabulary 217 · rl_unit_vocab 277 · ct_exercises 216 · desglose 217 · status 1 (draft)
-- ─────────────────────────────────────────────
select 'ct_levels' as tabla, count(1) as registros from ct_levels where language_id = (select id from ct_languages where code = 'nci')
union all
select 'ct_units', count(1) from ct_units where level_id in (select id from ct_levels where language_id = (select id from ct_languages where code = 'nci'))
union all
select 'ct_vocabulary', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'nci')
union all
select 'rl_unit_vocab', count(1) from rl_unit_vocab where unit_id in (select u.id from ct_units u join ct_levels l on u.level_id = l.id where l.language_id = (select id from ct_languages where code = 'nci'))
union all
select 'ct_exercises', count(1) from ct_exercises where unit_id in (select u.id from ct_units u join ct_levels l on u.level_id = l.id where l.language_id = (select id from ct_languages where code = 'nci'))
union all
select 'desglose', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'nci') and breakdown is not null
union all
select 'status', case when status = 'draft' then 1 else 0 end from ct_languages where code = 'nci';
