-- ============================================================
--  curso — Me'phaa de San Luis Acatlán (tcf, tlapaneco central bajo) · en pruebas (status = 'draft')
--  tlahtolcalli  [postgresql]
--
--  variante: me'phaa xkua ixi ridií <tlapaneco central bajo> del catálogo del INALI (2008), que se habla en
--    San Luis Acatlán, Malinaltepec e Iliatenco (Mè'phàà Mañuwiín) · iso 639-3: tcf.
--    en San Luis Acatlán la hablan Yoloxóchitl, Pajarito Grande, Tuxtepec, Arroyo Cumiapa, entre otras.
--    (Cerro Gavilán y Filo Largo hablan la variante del suroeste, que no es la de este curso.)
--  ejecutar después de 1.-esquema.sql y 2.-datos_generales.sql.
--
--  contenido (mismos niveles que los demás cursos):
--    6 niveles · 36 unidades · 294 palabras y frases (todas con desglose) · 216 ejercicios
--
--  tipología: tonal (tres tonos), con sílabas abiertas y terminaciones de persona en verbos, nombres y adjetivos.
--    animado / inanimado (no hay masculino ni femenino); dos «nosotros»: -ló' (con el que escucha) y -xo_' (sin él).
--    prefijos de tiempo: na- (ahora), ni- (pasado), ma- (futuro); negación tsí-, tá-, ma_xá-.
--
--  ortografía: norma de escritura del me'phaa (INALI 2006), como la presenta el Programa de Lengua Me'phaa (SEP 2018)
--    · tono alto = acento agudo (á); tono medio = sin marca (a); tono bajo = rayita debajo (a̱, U+0331)
--    · vocal doble = vocal larga: ñuu (mecate), yáá (miel)
--    · n al final de la raíz = vocal nasal: xu̱wán (perro)
--    · ' = saltillo (corte de la voz): a'ma (avispa), i'di (sangre)
--    · kh, ph, th = consonante con soplo de aire; x suena como sh; dx = d palatal (como dy)
--    · en las respuestas escritas se acepta también el acento grave (à) en lugar de la rayita (a̱)
--
--  fuentes (solo consulta; palabras y frases copiadas tal cual, sin armar frases nuevas):
--    · APLT (Carrasco Zúñiga y Weathers) 1988, Xó- nitháán me̱'pha̱a̱: Cómo se escribe el tlapaneco. Malinaltepec.
--      gramática y vocabulario: casi todo el curso. se pasó a la norma de 2006 así:
--        - la rayita suelta después de una vocal con acento (tono que baja, ej. dxí_yo_', rí_ge_') se quitó,
--          como la escribe la SEP: dxíyo̱', ríge̱', xúge̱', tsíge̱', najrámu̱'
--        - la ñ de 1988 se dejó como ñ; la norma de 2006 escribe algunas como ŋ. solo se cambió a̱ŋa̱' (venado),
--          que la SEP da así. revisar con hablante qué otras palabras llevan ŋ.
--    · SEP 2018, Programa de Lengua Me'phaa (con maestros de San Luis Acatlán): alfabeto, saludos
--      (watsa ló', wakha̱' ló', wakhiá ló', despedidas), ru̱dú', anu̱', mu̱jmu̱', a̱ŋa̱' y la frase del mercado.
--    · Suárez 1989, Tlapaneco de Malinaltepec (Colmex), pasado de transcripción fonética (1 = alto, 2 = medio,
--      3 = bajo): mbiyu' Pedro, na'ne mika, na'ne ngúwán, na̱xnú ru'wa, naríya̱ a̱kha̱', na'kho idxu̱', gú'daa mbáa xu̱wán.
--
--  glosas por confirmar (la fuente da la palabra pero no su traducción exacta; se dedujo del contexto):
--    · saludos y despedidas del nivel 1 (la SEP los da como saludos «de acuerdo al tiempo», sin traducir):
--      watsa ló', watsaa', watsa la', wakha̱' ló', wakhiáa', mba̱ya̱a̱' gátsíí mi'cha̱, mu̱'da mijnáa ló' …
--    · mbiyu' (Suárez lo escribe sin saltillo después de mbi; el APLT da mbi'yaa' y mbi'yuu).
--
--  borrador para pruebas: curso armado a partir de investigación, sin hablantes. palabras, tonos,
--  traducciones y pronunciaciones deben validarse con hablantes de San Luis Acatlán antes de publicar.
--
--  re-ejecutable: borra primero todo lo de 'tcf'.
-- ============================================================

begin;

-- ─────────────────────────────────────────────
--  0. limpieza (re-ejecución)
-- ─────────────────────────────────────────────
update ta_users set current_lang = null
 where current_lang = (select id from ct_languages where code = 'tcf');
delete from ta_user_stats
 where language_id = (select id from ct_languages where code = 'tcf');
delete from ta_study_days
 where language_id = (select id from ct_languages where code = 'tcf');
delete from ta_user_achievements where language_tag = 'tcf';
delete from ct_languages where code = 'tcf';   -- en cascada: niveles, unidades, vocabulario, ejercicios, progreso

-- ─────────────────────────────────────────────
--  1. idioma (en pruebas: solo se ve en el front de desarrollo)
-- ─────────────────────────────────────────────
insert into ct_languages (code, lang_name, native_name, color, flag, family, writing_system, status)
values ('tcf', 'Tlapaneco', 'Me̱''pha̱a̱', null, '⛰️', 'otomangue', 'alphabet', 'draft');

insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Variante tcf de San Luis Acatlán (tlapaneco central bajo), con la norma de escritura del INALI. Creado a partir de investigación, sin revisión de hablantes.', 'San Luis Acatlán'),
       ('en', null, 'Variant tcf from San Luis Acatlán (Lower Central Tlapanec), with INALI''s writing standard. Built from research, without review by speakers.', 'San Luis Acatlán'),
       ('pt', null, 'Variante tcf de San Luis Acatlán (tlapaneco central baixo), com a norma de escrita do INALI. Criado a partir de pesquisa, sem revisão de falantes.', 'San Luis Acatlán')
       ) as x (locale, name, description, variant)
 where l.code = 'tcf'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;

-- ─────────────────────────────────────────────
--  2. niveles
-- ─────────────────────────────────────────────
insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 1, 'Saluda y preséntate', 'Watsa ló''', null, 6, 'Ninguno - Nivel inicial', 1
from ct_languages where code = 'tcf';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 2, 'Descríbete y describe a tu familia', 'Ru̱dú'', anu̱''', null, 6, 'Completar Nivel 1', 0
from ct_languages where code = 'tcf';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 3, 'Pide y da información', 'Ndíne, tsáa, náá', null, 6, 'Completar Nivel 2', 0
from ct_languages where code = 'tcf';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 4, 'Habla en tiempos (ayer/hoy/mañana)', 'Ri̱xi̱í, xúge̱'', gátsíí', null, 6, 'Completar Nivel 3', 0
from ct_languages where code = 'tcf';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 5, 'Describe un día normal', 'Tsetse', null, 6, 'Completar Nivel 4', 0
from ct_languages where code = 'tcf';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 6, 'Describe y expresa preferencias', 'Nando''', null, 6, 'Completar Nivel 5', 0
from ct_languages where code = 'tcf';

-- ─────────────────────────────────────────────
--  3.1 unidades — nivel 1: saluda y preséntate
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Saludos', null,
       'Saludar según la hora del día y preguntar por la salud',
       'El saludo cambia con la hora: watsa (al amanecer), wakha̱'' (con el sol arriba), wakhiá (en la tarde). Ló'' = nosotros (incluye al que escucha); -aa'' = tú; la'' = ustedes.', 1, null
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Despedidas', null,
       'Despedirse y quedar de verse',
       'Gátsíí = mañana (el día siguiente); mi''cha̱ = temprano; wakhíí = tarde. Mu̱''da mijnáa ló'' sirve para despedirse y quedar de verse.', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, '¿Quién eres?', null,
       'Decir tu nombre y conocer los pronombres',
       'Ikhúún'' (yo), ikháán'' (tú), ikhaa̱ (él, ella). -'' = mi, -aa'' = tu: mbiyu'' = mi nombre, mbi''yaa'' = tu nombre. Ró'' cierra la pregunta cuando no sabes nada de la respuesta.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Agradecer y responder', null,
       'Dar las gracias, pedir permiso y decir sí o no',
       'Dínuma̱a'' = gracias; con -la'' se agradece a varios. Aan y eei̱ = sí; jó''o̱n = no. Ma̱nújngo'' inaa'' (pasaré ante ti) es la forma de pedir permiso.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Cómo me siento', null,
       'Decir cómo te sientes y preguntar a otros',
       'El saltillo final (-'') marca «yo»: najáñu'' = estoy enfermo; najáñuu = está enfermo. Mé'' al final indica que lo sabes porque te lo dijeron.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Conversación básica', null,
       'Preguntar dónde vive alguien y nombrar la lengua',
       'Náá = dónde; ná- = en. Rá y ró'' van al final de la pregunta. Me̱''pha̱a̱ es el nombre del pueblo y de su lengua; xtílo̱o̱ es el español.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1;

-- ─────────────────────────────────────────────
--  3.2 unidades — nivel 2: descríbete y describe a tu familia
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Pronombres personales', null,
       'Conocer los pronombres en singular y plural',
       'Hay dos «nosotros»: ikháa̱-n''ló'' incluye al que escucha e ikháa̱-n''xo̱'' lo deja fuera. No hay masculino ni femenino: ikhaa̱ es él o ella.', 0, 'Completar Nivel 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'La familia', null,
       'Nombrar a los miembros de la familia',
       '-'' = mi: ru̱dú'' (mi madre), anu̱'' (mi padre). -aa'' = tu: a''diáa'' (tu hijo). Ga̱jma̱á = con.', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Los abuelos y los hermanos', null,
       'Nombrar a los abuelos y a los hermanos',
       'Xi̱''ñú = abuelo, anciano; xíñu = abuela, anciana. Dxíyo̱'' = mi hermano; ge̱''the̱'' = mi hermano menor. Phú = muy.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Cómo es', null,
       'Describir cosas y personas',
       'El adjetivo va después del nombre: xu̱wán mba̱a̱ = perro grande. Si va antes, dice «es»: máján ixí = el maíz es bueno.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Los colores', null,
       'Nombrar los colores',
       'El color va después del nombre: itsí mi''xá = piedra blanca. Con más de una cosa no cambia: atsú itsí mi''xá = tres piedras blancas.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Contar del uno al cinco', null,
       'Contar del uno al cinco',
       'Hay números para cosas (mbá, a̱jma̱, atsú…) y para seres vivos (mbáa, a̱jmi̱i, atsúun…). El número va antes: a̱jma̱ guma = dos tortillas.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2;

-- ─────────────────────────────────────────────
--  3.3 unidades — nivel 3: pide y da información
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Palabras para preguntar', null,
       'Hacer preguntas sencillas',
       'Á al inicio convierte la frase en pregunta. Ndíne (qué), tsáa (quién), náá (dónde), nguáná (cuándo), nguátha̱ (cuánto), xáne (cómo). Rá o dxe̱'' cierran la pregunta.', 0, 'Completar Nivel 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Mi casa y mi comunidad', null,
       'Hablar de la casa y del pueblo',
       'Con una vocal alta al final se dice «en»: gu''wá (casa) → gu''wáá (en la casa). -'' = mi: go''ó'' (mi casa), xuajiun'' (mi pueblo).', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Contar del seis al diez', null,
       'Contar del seis al diez',
       'Majon (6), juwan (7), migiñu (8), mijnagu̱wa̱'' (9), gu̱wa̱'' (10); mbáskíñú = veinte. El número va antes del nombre.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Lugares y cosas', null,
       'Nombrar lugares y cosas del entorno',
       'Ríga̱ = hay. Júba̱ (cerro) → júba̱á (en el cerro, al cerro).', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Cerca y lejos', null,
       'Decir si algo está cerca o lejos',
       'Ríge̱'' (este), rú''khue̱n (ese) son para cosas; para personas y animales se dice tsíge̱'' y tsú''khue̱n. Ge̱jio = aquí, a̱''khue̱n = allí, ñú''ún = allá.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Preguntas útiles', null,
       'Pedir cosas y decir que no sabes',
       'Araxnú'' = dame (a- = mandato; -'' = a mí). Rí = lo que. Nda''yóo = hace falta.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3;

-- ─────────────────────────────────────────────
--  3.4 unidades — nivel 4: habla en tiempos (ayer/hoy/mañana)
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Hoy, ayer y mañana', null,
       'Decir cuándo pasa algo',
       'Ni- marca lo que ya pasó (ni̱''kha̱ = vino). Xúge̱'' = hoy, ahora; ri̱xi̱í = ayer; gátsíí = mañana.', 0, 'Completar Nivel 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'La naturaleza', null,
       'Nombrar elementos de la naturaleza',
       'Para el clima se usa na''ne (hace): na''ne mika = hace calor. Mikhu (cielo) → mikhuíí (en el cielo).', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Lo que hago', null,
       'Decir lo que haces de costumbre',
       'Na- marca lo que pasa ahora o de costumbre: nakho (como), nagú (duermo), na̱ne̱ (hago). Tsetse = cada día.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Lo que pasó', null,
       'Contar lo que ya pasó',
       'Ni- = ya pasó: ni̱ne̱ (hice), ni̱tha̱n (hablé). Para negar el pasado se usa tá-: tá''thée̱n = no habló.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Ahora y después', null,
       'Decir lo que harás',
       'Ma- = futuro: ma̱ne̱ (haré), ma̱tha̱n (hablaré). Para negar el futuro: ma̱xá- (ma̱xá''gá = no iré). -má'' = ya.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Repaso del tiempo', null,
       'Hablar del día y de la noche',
       'Mbro''on = noche. Xóó = todavía; rí = de, por; mangaa = también.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4;

-- ─────────────────────────────────────────────
--  3.5 unidades — nivel 5: describe un día normal
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'La comida', null,
       'Nombrar la comida de todos los días',
       'Máján antes del verbo dice cómo se hace: máján nakue''tso = come bien. Atsolá = procura comer (-lá = recomendación).', 0, 'Completar Nivel 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Frutas y plantas', null,
       'Nombrar frutas y plantas',
       'Mba''a = muchos (cosas): mba''a ixe̱ = muchos árboles. Tsu̱du̱u̱ = detrás de (su espalda).', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'En la cocina', null,
       'Nombrar cosas de la cocina',
       'Los adjetivos pequeño y grande cambian en plural: guma lájuíin (tortilla chica), witsu guma laka (cinco tortillas chicas).', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Acciones del día', null,
       'Decir lo que se hace durante el día',
       'Phú = muy, mucho; siempre va antes de la palabra: phú nagáyuu = corre mucho.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Trabajos de la casa', null,
       'Hablar de los quehaceres',
       'Na- marca lo que se hace ahora (na''ni̱i̱ = edifica); ni- lo que ya pasó (ni''xmíi̱ = cosió). I̱mba̱ = otro.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Caliente y frío', null,
       'Decir si algo está caliente o frío',
       'Na''ne (hace) + mika (caliente) = hace calor; na''ne ngúwán = hace frío. Maphú = muchísimo.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5;

-- ─────────────────────────────────────────────
--  3.6 unidades — nivel 6: describe y expresa preferencias
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Animales del monte', null,
       'Nombrar animales del monte',
       'Xu̱kú = animal. Los números para seres vivos terminan distinto: timbáa xu̱kú = el primer animal.', 0, 'Completar Nivel 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Animales de la casa', null,
       'Nombrar animales de la casa',
       'Los números para seres vivos: juwiin xu̱kú = siete animales. -'' = mi: xtíle̱'' = mi pollo.', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'El cuerpo', null,
       'Nombrar partes del cuerpo',
       'Las partes del cuerpo también dicen dónde está algo: inuu (su cara) = la punta, aúun (su barriga) = dentro. Na''kho = duele.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Lo que quiero y lo que tengo', null,
       'Decir lo que quieres y lo que tienes',
       'Nando'' = quiero; nandaa'' = quieres. Gá- marca lo que se quiere hacer: nando'' gá''gá = quiero ir. Tsíyo'' = no quiero.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Expresiones', null,
       'Usar expresiones de todos los días',
       'Phú y maphú = muy. Mé'' al final = dicen que. Rámá = bueno pues.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Conversación final', null,
       'Usar todo en una conversación',
       'Jno̱'' y ña̱'' al final confirman algo que ya se vio: maphú natiajon ján jno̱'' = pues tú sí trabajas mucho. Rá también afirma que algo ya terminó: wámba̱a̱'' rá = ya terminaste.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6;

-- ─────────────────────────────────────────────
--  4. vocabulario (con desglose: pista al tocar una palabra subrayada)
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Watsa ló''', 'buenos días (saludo al amanecer)', 'wa-tsa ló''', null, 'watsa = amanecer (watsi); ló'' = nosotros (incluye al que escucha)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Watsaa''', 'buenos días (a una persona)', 'wa-tsaa''', null, 'watsa = amanecer; -aa'' = tú' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Watsa la''', 'buenos días (a ustedes)', 'wa-tsa la''', null, 'watsa = amanecer; la'' = ustedes' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wakha̱'' ló''', 'buenas tardes (al mediodía)', 'wa-kha̱'' ló''', null, 'wakha̱'' = con el sol arriba (a̱kha̱'' = sol); ló'' = nosotros' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wakhiá ló''', 'buenas tardes (al atardecer)', 'wa-khiá ló''', null, 'wakhiá = atardecer (wakhíí = tarde); ló'' = nosotros' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wakhiáa''', 'buenas tardes (a una persona)', 'wa-khiáa''', null, 'wakhiá = atardecer; -aa'' = tú' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Á gúkuíín'' xóó', '¿todavía estás fuerte (de salud)?', 'á gú-kuíín'' shóó', null, 'á = marca de pregunta; gúkuíín'' = eres fuerte; xóó = todavía' from ct_languages where code = 'tcf';

-- nivel 1 · unidad 2: despedidas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mba̱ya̱a̱'' gátsíí mi''cha̱', 'nos vemos mañana temprano', 'mba̱-ya̱a̱'' gá-tsíí mi''-cha̱', null, 'mba̱ya̱a̱'' = te veré; gátsíí = mañana; mi''cha̱ = temprano' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mu̱''da mijnáa ló'' gátsíí', 'nos vemos mañana', 'mu̱''-da mi-jnáa ló'' gá-tsíí', null, 'mu̱''da mijnáa ló'' = nos veremos (nosotros); gátsíí = mañana' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mu̱''da mijnáa ló'' wakhíí', 'nos vemos en la tarde', 'mu̱''-da mi-jnáa ló'' wa-khíí', null, 'mu̱''da mijnáa ló'' = nos veremos (nosotros); wakhíí = tarde' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Gátsíí', 'mañana (el día siguiente)', 'gá-tsíí', null, 'gátsíí = mañana' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wakhíí', 'tarde', 'wa-khíí', null, 'wakhíí = tarde' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mi''cha̱', 'temprano', 'mi''-cha̱', null, 'mi''cha̱ = temprano' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Naka', 'voy', 'na-ka', null, 'naka = voy (na- = ahora)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ayu', 'vete', 'a-yu', null, 'ayu = vete (a- = mandato)' from ct_languages where code = 'tcf';

-- nivel 1 · unidad 3: ¿quién eres?
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndíne mbi''yaa'' ró''', '¿cómo te llamas?', 'ndí-ne mbi''-yaa'' ró''', null, 'ndíne = qué; mbi''yaa'' = tu nombre; ró'' = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbiyu'' Pedro', 'me llamo Pedro', 'mbi-yu'' pe-dro', null, 'mbiyu'' = mi nombre; Pedro = nombre de persona' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbi''i', 'nombre; día', 'mbi''-i', null, 'mbi''i = nombre, día' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbi''yuu', 'su nombre', 'mbi''-yuu', null, 'mbi''i = nombre; -uu = su (de él o ella)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikhúún''', 'yo', 'i-khúún''', null, 'ikhúún'' = yo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikháán''', 'tú, usted', 'i-kháán''', null, 'ikháán'' = tú, usted' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikhaa̱', 'él, ella', 'i-khaa̱', null, 'ikhaa̱ = él, ella' from ct_languages where code = 'tcf';

-- nivel 1 · unidad 4: agradecer y responder
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Dínuma̱a''', 'gracias', 'dí-nu-ma̱a''', null, 'dínuma̱a'' = gracias' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Dínuma̱a''la''', 'gracias a ustedes', 'dí-nu-ma̱a''-la''', null, 'dínuma̱a'' = gracias; -la'' = ustedes' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Aan', 'sí', 'aan', null, 'aan = sí' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Eei̱', 'sí', 'eei̱', null, 'eei̱ = sí' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jó''o̱n', 'no', 'jó''-o̱n', null, 'jó''o̱n = no' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Máján', 'bien, bueno', 'má-ján', null, 'máján = bien, bueno' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma̱nújngo'' inaa''', 'con permiso (lit. pasaré ante ti)', 'ma̱-nú-jngo'' i-naa''', null, 'ma̱nújngo'' = pasaré; inaa'' = tu cara (ante ti)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Á ma̱goo rá', '¿se puede?', 'á ma̱-goo rá', null, 'á = marca de pregunta; ma̱goo = se podrá; rá = cierra la pregunta' from ct_languages where code = 'tcf';

-- nivel 1 · unidad 5: cómo me siento
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Najáñu''', 'estoy enfermo', 'na-já-ñu''', null, 'najáñu'' = estoy enfermo (-'' = yo)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Najáñuu', 'está enfermo', 'na-já-ñuu', null, 'najáñuu = está enfermo (él o ella)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na̱xki̱dxu̱''', 'tengo hambre', 'na̱-shki̱-dyu̱''', null, 'na̱xki̱dxu̱'' = tengo hambre (-'' = yo)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Najándao''', 'tengo sed', 'na-já-ndao''', null, 'najándao'' = tengo sed (-'' = yo)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Najrámu̱''', 'tengo frío', 'na-jrá-mu̱''', null, 'najrámu̱'' = tengo frío (-'' = yo)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ní''ngo̱''', 'estoy cansado', 'ní''-ngo̱''', null, 'ní''ngo̱'' = estoy cansado (-'' = yo)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nadxaa''', 'estás alegre', 'na-dyaa''', null, 'nadxaa'' = estás alegre (-aa'' = tú)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Á na̱xki̱dxa̱a̱ rá', '¿tienes hambre?', 'á na̱-shki̱-dya̱a̱ rá', null, 'á = marca de pregunta; na̱xki̱dxa̱a̱ = tienes hambre; rá = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Najáñuu̱ mé''', 'dicen que está enfermo', 'na-já-ñuu̱ mé''', null, 'najáñuu̱ = está enfermo; mé'' = dicen que (lo oí de otros)' from ct_languages where code = 'tcf';

-- nivel 1 · unidad 6: conversación básica
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Náá xtaa ró''', '¿dónde vives?', 'náá shtaa ró''', null, 'náá = dónde; xtaa = vives; ró'' = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ná- Kombáwíí', 'en La Soledad', 'ná ko-mbá-wíí', null, 'ná- = en; Kombáwíí = La Soledad (pueblo)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Náá ñajuun rú''khue̱n rá', '¿dónde es eso?', 'náá ña-juun rú''-khue̱n rá', null, 'náá = dónde; ñajuun = es; rú''khue̱n = eso; rá = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Me̱''pha̱a̱', 'me''phaa (pueblo y lengua; tlapaneco)', 'me̱''-pha̱a̱', null, 'me̱''pha̱a̱ = me''phaa, tlapaneco' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ajngáló''', 'nuestra lengua, nuestra palabra', 'a-jngá-ló''', null, 'ajngáa = palabra, lengua; -ló'' = nuestra' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtílo̱o̱', 'español (lengua)', 'shtí-lo̱o̱', null, 'xtílo̱o̱ = español' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mañuwi̱ín', 'Malinaltepec', 'ma-ñu-wi̱ín', null, 'mañuwi̱ín = Malinaltepec (pueblo)' from ct_languages where code = 'tcf';

-- nivel 2 · unidad 1: pronombres personales
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikháa̱-n''ló''', 'nosotros (contigo)', 'i-kháa̱n''-ló''', null, 'ikháa̱ = él, ella; -n''ló'' = nosotros (incluye al que escucha)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikháa̱-n''xo̱''', 'nosotros (sin ti)', 'i-kháa̱n''-sho̱''', null, 'ikháa̱ = él, ella; -n''xo̱'' = nosotros (sin el que escucha)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikháa̱-n''la''', 'ustedes', 'i-kháa̱n''-la''', null, 'ikháa̱ = él, ella; -n''la'' = ustedes' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikhi̱in', 'ellos, ellas', 'i-khi̱in', null, 'ikhi̱in = ellos, ellas' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikhaa̱ na''khui̱i̱ guma', 'él/ella come tortilla', 'i-khaa̱ na''-khui̱i̱ gu-ma', null, 'ikhaa̱ = él, ella; na''khui̱i̱ = come; guma = tortilla' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikhi̱in na''phi̱i̱ guma', 'ellos/ellas comen tortilla', 'i-khi̱in na''-phi̱i̱ gu-ma', null, 'ikhi̱in = ellos; na''phi̱i̱ = comen; guma = tortilla' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikháa̱-n''ló'' mo̱''gua̱ló'' A̱''pha̱á', 'nosotros (tú y yo) iremos a Tlapa', 'i-kháa̱n''-ló'' mo̱''-gua̱-ló'' a̱''-pha̱á', null, 'ikháa̱-n''ló'' = nosotros (contigo); mo̱''gua̱ló'' = iremos; A̱''pha̱á = Tlapa' from ct_languages where code = 'tcf';

-- nivel 2 · unidad 2: la familia
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ru̱dú''', 'mi madre', 'ru̱-dú''', null, 'ru̱dú'' = mi madre (-'' = mi)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Anu̱''', 'mi padre', 'a-nu̱''', null, 'anu̱'' = mi padre (-'' = mi)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Naka̱ xuáá ru̱dú'' ga̱jma̱á anu̱''', 'mi madre va al mercado con mi padre', 'na-ka̱ shuáá ru̱-dú'' ga̱-jma̱á a-nu̱''', null, 'naka̱ = va; xuáá = mercado; ru̱dú'' = mi madre; ga̱jma̱á = con; anu̱'' = mi padre' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ada̱', 'hijo, hija; niño, niña', 'a-da̱', null, 'ada̱ = hijo, hija; niño, niña' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'A''diáa''', 'tu hijo', 'a''-diáa''', null, 'a''diáa'' = tu hijo (-aa'' = tu)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Adée̱', 'su hijo', 'a-dée̱', null, 'adée̱ = su hijo (de él o ella)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'I̱ji̱n''', 'mis hijos', 'i̱-ji̱n''', null, 'i̱ji̱n'' = mis hijos (-'' = mis)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ada̱ tsíge̱'' na''negajma̱a̱', 'este niño está estudiando', 'a-da̱ tsí-ge̱'' na''-ne-ga-jma̱a̱', null, 'ada̱ = niño; tsíge̱'' = este; na''negajma̱a̱ = está estudiando' from ct_languages where code = 'tcf';

-- nivel 2 · unidad 3: los abuelos y los hermanos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xi̱''ñú', 'abuelo; anciano', 'shi̱''-ñú', null, 'xi̱''ñú = abuelo, anciano' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xíñu', 'abuela; anciana', 'shí-ñu', null, 'xíñu = abuela, anciana' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Dxíyo̱''', 'mi hermano', 'dyí-yo̱''', null, 'dxíyo̱'' = mi hermano (-'' = mi)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ge̱''the̱''', 'mi hermano menor', 'ge̱''-the̱''', null, 'ge̱''the̱'' = mi hermano menor (-'' = mi)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'A̱mu''', 'mi tío', 'a̱-mu''', null, 'a̱mu'' = mi tío (-'' = mi)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Dríxa̱', 'sobrino', 'drí-sha̱', null, 'dríxa̱ = sobrino' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Phú najáñuu xíñu', 'la abuelita está muy enferma', 'phú na-já-ñuu shí-ñu', null, 'phú = muy; najáñuu = está enferma; xíñu = abuela' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbáa táta̱ na''thúun dxíyo̱o̱', 'un señor le habla a su hermano', 'mbáa tá-ta̱ na''-thúun dyí-yo̱o̱', null, 'mbáa = un (ser vivo); táta̱ = señor; na''thúun = le habla; dxíyo̱o̱ = su hermano' from ct_languages where code = 'tcf';

-- nivel 2 · unidad 4: cómo es
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mba̱a̱', 'grande', 'mba̱a̱', null, 'mba̱a̱ = grande' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lájuíin', 'pequeño, chico', 'lá-juíin', null, 'lájuíin = pequeño, chico' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Gúkú', 'duro', 'gú-kú', null, 'gúkú = duro' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsída̱''', 'alto', 'tsí-da̱''', null, 'tsída̱'' = alto' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xndútsí', 'chaparro', 'shndú-tsí', null, 'xndútsí = chaparro' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xu̱wán mba̱a̱', 'perro grande', 'shu̱-wán mba̱a̱', null, 'xu̱wán = perro; mba̱a̱ = grande' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Máján ixí', 'el maíz es bueno', 'má-ján i-shí', null, 'máján = es bueno; ixí = maíz' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mba̱a̱ guéño gu''wá', 'la casa es muy grande', 'mba̱a̱ gué-ño gu''-wá', null, 'mba̱a̱ = es grande; guéño = muy, mucho; gu''wá = casa' from ct_languages where code = 'tcf';

-- nivel 2 · unidad 5: los colores
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma̱ña''', 'rojo', 'ma̱-ña''', null, 'ma̱ña'' = rojo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mi''xá', 'blanco', 'mi''-shá', null, 'mi''xá = blanco' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Skuni', 'negro', 'sku-ni', null, 'skuni = negro' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Maxa', 'verde', 'ma-sha', null, 'maxa = verde' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mu̱jmu̱''', 'amarillo', 'mu̱-jmu̱''', null, 'mu̱jmu̱'' = amarillo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mi̱ga̱''', 'lila; agrio', 'mi̱-ga̱''', null, 'mi̱ga̱'' = lila; agrio' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Itsí mi''xá', 'piedra blanca', 'i-tsí mi''-shá', null, 'itsí = piedra; mi''xá = blanco' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtíin mi''smba', 'tela sucia', 'shtíin mi''-smba', null, 'xtíin = tela, ropa; mi''smba = sucio' from ct_languages where code = 'tcf';

-- nivel 2 · unidad 6: contar del uno al cinco
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbá', 'uno (cosa)', 'mbá', null, 'mbá = uno (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'A̱jma̱', 'dos', 'a̱-jma̱', null, 'a̱jma̱ = dos (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Atsú', 'tres', 'a-tsú', null, 'atsú = tres (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akho̱', 'cuatro', 'a-kho̱', null, 'akho̱ = cuatro (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Witsu', 'cinco', 'wi-tsu', null, 'witsu = cinco (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbáa', 'uno (ser vivo)', 'mbáa', null, 'mbáa = uno (para personas y animales)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'A̱jma̱ guma', 'dos tortillas', 'a̱-jma̱ gu-ma', null, 'a̱jma̱ = dos; guma = tortilla' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Atsúun xa̱bo̱', 'tres personas', 'a-tsúun sha̱-bo̱', null, 'atsúun = tres (seres vivos); xa̱bo̱ = persona' from ct_languages where code = 'tcf';

-- nivel 3 · unidad 1: palabras para preguntar
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndíne', 'qué', 'ndí-ne', null, 'ndíne = qué' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsáa', 'quién', 'tsáa', null, 'tsáa = quién' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Náá', 'dónde', 'náá', null, 'náá = dónde' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nguáná', 'cuándo', 'nguá-ná', null, 'nguáná = cuándo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nguátha̱', 'cuánto', 'nguá-tha̱', null, 'nguátha̱ = cuánto' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xáne', 'cómo', 'shá-ne', null, 'xáne = cómo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Á mba̱a̱ dxe̱''', '¿es grande?', 'á mba̱a̱ dye̱''', null, 'á = marca de pregunta; mba̱a̱ = es grande; dxe̱'' = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndíne gá''ni̱i̱ ikhaa̱ rá', '¿y él, qué hará?', 'ndí-ne gá''-ni̱i̱ i-khaa̱ rá', null, 'ndíne = qué; gá''ni̱i̱ = hará; ikhaa̱ = él; rá = cierra la pregunta' from ct_languages where code = 'tcf';

-- nivel 3 · unidad 2: mi casa y mi comunidad
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Gu''wá', 'casa', 'gu''-wá', null, 'gu''wá = casa' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Go''ó''', 'mi casa', 'go''-ó''', null, 'go''ó'' = mi casa (-'' = mi)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Gu''wáá', 'en la casa', 'gu''-wáá', null, 'gu''wá = casa; -á = en' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xuajen', 'pueblo', 'shua-jen', null, 'xuajen = pueblo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xuajiun''', 'mi pueblo', 'shua-jiun''', null, 'xuajen = pueblo; -'' = mi' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xkrugua', 'puerta', 'shkru-gua', null, 'xkrugua = puerta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Táta̱ gída̱'' aúun gu''wá', 'el señor está dentro de la casa', 'tá-ta̱ gí-da̱'' aúun gu''-wá', null, 'táta̱ = señor; gída̱'' = está metido; aúun = dentro de (su barriga); gu''wá = casa' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na̱''khe̱e̱ gu''wáá', 'viene de la casa', 'na̱''-khe̱e̱ gu''-wáá', null, 'na̱''khe̱e̱ = viene; gu''wáá = en la casa' from ct_languages where code = 'tcf';

-- nivel 3 · unidad 3: contar del seis al diez
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Majon', 'seis', 'ma-jon', null, 'majon = seis (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Juwan', 'siete', 'ju-wan', null, 'juwan = siete (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Migiñu', 'ocho', 'mi-gi-ñu', null, 'migiñu = ocho (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mijnagu̱wa̱''', 'nueve', 'mi-jna-gu̱-wa̱''', null, 'mijnagu̱wa̱'' = nueve (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Gu̱wa̱''', 'diez', 'gu̱-wa̱''', null, 'gu̱wa̱'' = diez (para cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbáskíñú', 'veinte', 'mbá-skí-ñú', null, 'mbáskíñú = veinte' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Witsu mbi''i', 'cinco días', 'wi-tsu mbi''-i', null, 'witsu = cinco; mbi''i = día' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akho̱ gu''wá', 'cuatro casas', 'a-kho̱ gu''-wá', null, 'akho̱ = cuatro; gu''wá = casa' from ct_languages where code = 'tcf';

-- nivel 3 · unidad 4: lugares y cosas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Júba̱', 'cerro', 'jú-ba̱', null, 'júba̱ = cerro' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mañuu', 'río', 'ma-ñuu', null, 'mañuu = río' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xaná', 'monte', 'sha-ná', null, 'xaná = monte' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xuáá', 'mercado', 'shuáá', null, 'xuáá = mercado' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jamba̱a̱', 'camino', 'ja-mba̱a̱', null, 'jamba̱a̱ = camino' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Itsí', 'piedra', 'i-tsí', null, 'itsí = piedra' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ríga̱', 'hay', 'rí-ga̱', null, 'ríga̱ = hay' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ni̱ke̱e̱ júba̱á', 'fue al cerro', 'ni̱-ke̱e̱ jú-ba̱á', null, 'ni̱ke̱e̱ = fue; júba̱á = al cerro' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'A̱jma̱ jamba̱a̱', 'dos caminos', 'a̱-jma̱ ja-mba̱a̱', null, 'a̱jma̱ = dos; jamba̱a̱ = camino' from ct_languages where code = 'tcf';

-- nivel 3 · unidad 5: cerca y lejos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mijngi', 'cerca', 'mi-jngi', null, 'mijngi = cerca' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsíngua̱''', 'lejos', 'tsí-ngua̱''', null, 'tsíngua̱'' = lejos' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ge̱jio', 'aquí', 'ge̱-jio', null, 'ge̱jio = aquí' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'A̱''khue̱n', 'allí', 'a̱''-khue̱n', null, 'a̱''khue̱n = allí' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ñú''ún', 'allá', 'ñú''-ún', null, 'ñú''ún = allá' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ríge̱''', 'este, esto', 'rí-ge̱''', null, 'ríge̱'' = este, esto (cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Rú''khue̱n', 'ese, eso', 'rú''-khue̱n', null, 'rú''khue̱n = ese, eso (cosas)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsíngua̱'' guéño ni̱ke̱e̱', 'fue muy lejos', 'tsí-ngua̱'' gué-ño ni̱-ke̱e̱', null, 'tsíngua̱'' = lejos; guéño = muy; ni̱ke̱e̱ = fue' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ñú''ún júwa̱'' xa̱bo̱', 'allá viven las personas', 'ñú''-ún jú-wa̱'' sha̱-bo̱', null, 'ñú''ún = allá; júwa̱'' = viven; xa̱bo̱ = persona' from ct_languages where code = 'tcf';

-- nivel 3 · unidad 6: preguntas útiles
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbúkha̱a̱', 'dinero', 'mbú-kha̱a̱', null, 'mbúkha̱a̱ = dinero' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Araxnú'' rí máján', 'dame lo que es bueno', 'a-ra-shnú'' rí má-ján', null, 'araxnú'' = dame; rí = lo que; máján = es bueno' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nda''yóo', 'hace falta, se necesita', 'nda''-yóo', null, 'nda''yóo = hace falta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsíyo̱o̱', 'no sé', 'tsí-yo̱o̱', null, 'tsíyo̱o̱ = no sé' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsiánguá', 'quién sabe', 'tsiá-nguá', null, 'tsiánguá = quién sabe' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nguáná gídxá'' mbu̱jú rá', '¿cuándo vendrás otra vez?', 'nguá-ná gí-dyá'' mbu̱-jú rá', null, 'nguáná = cuándo; gídxá'' = vendrás; mbu̱jú = otra vez; rá = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Náá xtaa rá', '¿dónde vives? (ya sabes más o menos)', 'náá shtaa rá', null, 'náá = dónde; xtaa = vives; rá = cierra la pregunta' from ct_languages where code = 'tcf';

-- nivel 4 · unidad 1: hoy, ayer y mañana
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xúge̱''', 'hoy, ahora', 'shú-ge̱''', null, 'xúge̱'' = hoy, ahora' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ri̱xi̱í', 'ayer', 'ri̱-shi̱í', null, 'ri̱xi̱í = ayer' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nda̱wa̱á', 'después', 'nda̱-wa̱á', null, 'nda̱wa̱á = después' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jáma̱', 'hace un rato', 'já-ma̱', null, 'jáma̱ = hace un rato' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wapha', 'pronto', 'wa-pha', null, 'wapha = pronto' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Táta̱ ni̱''kha̱ ri̱xi̱í', 'el señor vino ayer', 'tá-ta̱ ni̱''-kha̱ ri̱-shi̱í', null, 'táta̱ = señor; ni̱''kha̱ = vino; ri̱xi̱í = ayer' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ri̱xi̱í nika gáñajon', 'ayer fui a trabajar', 'ri̱-shi̱í ni-ka gá-ña-jon', null, 'ri̱xi̱í = ayer; nika = fui; gáñajon = a trabajar' from ct_languages where code = 'tcf';

-- nivel 4 · unidad 2: la naturaleza
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'A̱kha̱''', 'sol', 'a̱-kha̱''', null, 'a̱kha̱'' = sol' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Go̱n''', 'luna', 'go̱n''', null, 'go̱n'' = luna' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ru''wa', 'lluvia', 'ru''-wa', null, 'ru''wa = lluvia' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mikhu', 'cielo', 'mi-khu', null, 'mikhu = cielo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mikhuíí', 'en el cielo', 'mi-khuíí', null, 'mikhu = cielo; -íí = en' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Iya', 'agua', 'i-ya', null, 'iya = agua' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'To̱ka̱ya̱''', 'arcoíris', 'to̱-ka̱-ya̱''', null, 'to̱ka̱ya̱'' = arcoíris' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na̱xnú ru''wa', 'está lloviendo', 'na̱-shnú ru''-wa', null, 'na̱xnú = golpea; ru''wa = lluvia' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Naríya̱ a̱kha̱''', 'hace sol', 'na-rí-ya̱ a̱-kha̱''', null, 'naríya̱ = sale; a̱kha̱'' = sol' from ct_languages where code = 'tcf';

-- nivel 4 · unidad 3: lo que hago
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nakho', 'como (yo)', 'na-kho', null, 'na- = ahora; -kho = comer' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nagú', 'duermo', 'na-gú', null, 'nagú = duermo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na̱ne̱', 'hago', 'na̱-ne̱', null, 'na̱ne̱ = hago' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na̱tha̱n', 'hablo', 'na̱-tha̱n', null, 'na̱tha̱n = hablo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na̱tháán', 'escribo', 'na̱-tháán', null, 'na̱tháán = escribo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na̱xna̱', 'doy', 'na̱-shna̱', null, 'na̱xna̱ = doy' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsetse', 'cada día', 'tse-tse', null, 'tsetse = cada día' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Naka tsetse', 'voy diariamente', 'na-ka tse-tse', null, 'naka = voy; tsetse = cada día' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsetse ika', 'diariamente voy', 'tse-tse i-ka', null, 'tsetse = cada día; ika = voy (no va al inicio de la frase)' from ct_languages where code = 'tcf';

-- nivel 4 · unidad 4: lo que pasó
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ni̱ne̱', 'hice', 'ni̱-ne̱', null, 'ni- = pasado; ne̱ = hacer' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ni̱tha̱n', 'hablé', 'ni̱-tha̱n', null, 'ni- = pasado; tha̱n = hablar' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nigú', 'dormí', 'ni-gú', null, 'nigú = dormí' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tá''thée̱n', 'no habló', 'tá''-thée̱n', null, 'tá- = no (pasado); ''thée̱n = habló' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikhaa̱ ni̱ke̱e̱', 'él/ella se fue', 'i-khaa̱ ni̱-ke̱e̱', null, 'ikhaa̱ = él, ella; ni̱ke̱e̱ = se fue' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ikhi̱in nigóo̱', 'ellos se fueron', 'i-khi̱in ni-góo̱', null, 'ikhi̱in = ellos; nigóo̱ = se fueron' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nikui''tsi̱i̱má''', 'ya comió', 'ni-kui''-tsi̱i̱-má''', null, 'nikui''tsi̱i̱ = comió; -má'' = ya' from ct_languages where code = 'tcf';

-- nivel 4 · unidad 5: ahora y después
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma̱ne̱', 'haré', 'ma̱-ne̱', null, 'ma- = futuro; ne̱ = hacer' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma̱tha̱n', 'hablaré', 'ma̱-tha̱n', null, 'ma- = futuro; tha̱n = hablar' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma̱''gálo̱''', 'iré', 'ma̱''-gá-lo̱''', null, 'ma̱''gálo̱'' = iré' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ma̱xá''gá', 'no iré', 'ma̱-shá''-gá', null, 'ma̱xá- = no (futuro); ''gá = iré' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nakui''tsi̱i̱má''', 'ya está comiendo', 'na-kui''-tsi̱i̱-má''', null, 'nakui''tsi̱i̱ = está comiendo; -má'' = ya' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Á nikui''tsi̱i̱má'' rá', '¿ya comió?', 'á ni-kui''-tsi̱i̱-má'' rá', null, 'á = marca de pregunta; nikui''tsi̱i̱má'' = ya comió; rá = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ído̱ gá''gá, mi̱dxa̱''', 'cuando vaya yo, vendrás tú', 'í-do̱ gá''-gá mi̱-dya̱''', null, 'ído̱ = cuando; gá''gá = vaya yo; mi̱dxa̱'' = vendrás' from ct_languages where code = 'tcf';

-- nivel 4 · unidad 6: repaso del tiempo
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbro''on', 'noche', 'mbro''-on', null, 'mbro''on = noche' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nimi''tsú', 'nunca', 'ni-mi''-tsú', null, 'nimi''tsú = nunca' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbayo̱''', 'largo tiempo', 'mba-yo̱''', null, 'mbayo̱'' = largo tiempo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbé-gu', 'al rato', 'mbé-gu', null, 'mbé-gu = al rato' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xóó', 'todavía', 'shóó', null, 'xóó = todavía' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xóó natiajon rí mbro''on', 'todavía trabajas de noche', 'shóó na-tia-jon rí mbro''-on', null, 'xóó = todavía; natiajon = trabajas; rí = de; mbro''on = noche' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Rí xóó mi''cha̱ mangaa', 'también por la mañana', 'rí shóó mi''-cha̱ ma-ngaa', null, 'rí = por; xóó = todavía; mi''cha̱ = temprano; mangaa = también' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nguáná wámba̱a̱'' rá', '¿cuándo terminaste?', 'nguá-ná wá-mba̱a̱'' rá', null, 'nguáná = cuándo; wámba̱a̱'' = terminaste; rá = cierra la pregunta' from ct_languages where code = 'tcf';

-- nivel 5 · unidad 1: la comida
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Guma', 'tortilla', 'gu-ma', null, 'guma = tortilla' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ixí', 'maíz', 'i-shí', null, 'ixí = maíz' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yaja', 'frijol', 'ya-ja', null, 'yaja = frijol' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Duun', 'chile', 'duun', null, 'duun = chile' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xuwi', 'carne', 'shu-wi', null, 'xuwi = carne' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ya''dú', 'leche', 'ya''-dú', null, 'ya''dú = leche' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Gúwan', 'atole', 'gú-wan', null, 'gúwan = atole' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Atsolá guma', 'procura comer tortillas', 'a-tso-lá gu-ma', null, 'atsolá = procura comer (-lá = recomendación); guma = tortilla' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Máján nakue''tso a̱ga', 'el marrano come bien', 'má-ján na-kue''-tso a̱-ga', null, 'máján = bien; nakue''tso = come; a̱ga = marrano' from ct_languages where code = 'tcf';

-- nivel 5 · unidad 2: frutas y plantas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndxá-ma', 'plátano', 'ndyá-ma', null, 'ndxá-ma = plátano' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Rága', 'zapote', 'rá-ga', null, 'rága = zapote' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Láxa̱', 'lima, naranja', 'lá-sha̱', null, 'láxa̱ = lima, naranja' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xndúdiin', 'aguacate', 'shndú-diin', null, 'xndúdiin = aguacate' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Di̱in', 'guayaba', 'di̱in', null, 'di̱in = guayaba' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Rúna', 'mamey', 'rú-na', null, 'rúna = mamey' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Re̱''e̱', 'flor', 're̱''-e̱', null, 're̱''e̱ = flor' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ixe̱', 'árbol, leña', 'i-she̱', null, 'ixe̱ = árbol, leña' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mba''a ixe̱', 'muchos árboles', 'mba''-a i-she̱', null, 'mba''a = muchos; ixe̱ = árbol' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsu̱du̱u̱ iná ríga̱ yáá', 'hay miel detrás de la hoja', 'tsu̱-du̱u̱ i-ná rí-ga̱ yáá', null, 'tsu̱du̱u̱ = detrás de; iná = hoja; ríga̱ = hay; yáá = miel' from ct_languages where code = 'tcf';

-- nivel 5 · unidad 3: en la cocina
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Daan', 'olla', 'daan', null, 'daan = olla' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ifi̱í', 'comal', 'i-fi̱í', null, 'ifi̱í = comal' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tse̱no̱', 'metate', 'tse̱-no̱', null, 'tse̱no̱ = metate' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xúba̱', 'plato', 'shú-ba̱', null, 'xúba̱ = plato' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Madíí', 'fogón', 'ma-díí', null, 'madíí = fogón' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Agu', 'lumbre', 'a-gu', null, 'agu = lumbre' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Yáá', 'miel', 'yáá', null, 'yáá = miel' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nigo̱'' guma', 'se asó la tortilla', 'ni-go̱'' gu-ma', null, 'nigo̱'' = se asó; guma = tortilla' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Witsu guma laka', 'cinco tortillas chicas', 'wi-tsu gu-ma la-ka', null, 'witsu = cinco; guma = tortilla; laka = pequeños' from ct_languages where code = 'tcf';

-- nivel 5 · unidad 4: acciones del día
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nagáyuu', 'corre', 'na-gá-yuu', null, 'nagáyuu = corre' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na̱''tsí-n', 'juega', 'na̱''-tsín', null, 'na̱''tsí-n = juega' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na''negajma̱a̱', 'está estudiando', 'na''-ne-ga-jma̱a̱', null, 'na''negajma̱a̱ = está estudiando' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na''gui̱i̱', 'duerme', 'na''-gui̱i̱', null, 'na''gui̱i̱ = duerme' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na''ña̱a̱', 'bebe', 'na''-ña̱a̱', null, 'na''ña̱a̱ = bebe' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Phú nagáyuu ada̱', 'el niño corre mucho', 'phú na-gá-yuu a-da̱', null, 'phú = muy, mucho; nagáyuu = corre; ada̱ = niño' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsíge̱'' na''negajma̱a̱', 'este está estudiando', 'tsí-ge̱'' na''-ne-ga-jma̱a̱', null, 'tsíge̱'' = este (persona); na''negajma̱a̱ = está estudiando' from ct_languages where code = 'tcf';

-- nivel 5 · unidad 5: trabajos de la casa
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ñajon', 'trabajo', 'ña-jon', null, 'ñajon = trabajo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xaxtu', 'milpa', 'sha-shtu', null, 'xaxtu = milpa' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtíin', 'tela, ropa', 'shtíin', null, 'xtíin = tela, ropa' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'I̱mba̱ xaxtu', 'otra milpa', 'i̱-mba̱ sha-shtu', null, 'i̱mba̱ = otro; xaxtu = milpa' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ni''xmíi̱ xtíin', 'cosió la tela', 'ni''-shmíi̱ shtíin', null, 'ni''xmíi̱ = cosió; xtíin = tela' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na''ni̱i̱ gu''wá', 'edifica la casa', 'na''-ni̱i̱ gu''-wá', null, 'na''ni̱i̱ = edifica; gu''wá = casa' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsetse naka ra̱ña̱úún xidi̱''', 'diariamente cuido mis reses', 'tse-tse na-ka ra̱-ña̱úún shi-di̱''', null, 'tsetse = cada día; naka = voy; ra̱ña̱úún = cuidando; xidi̱'' = mis reses' from ct_languages where code = 'tcf';

-- nivel 5 · unidad 6: caliente y frío
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mika', 'caliente', 'mi-ka', null, 'mika = caliente' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ngúwán', 'frío', 'ngú-wán', null, 'ngúwán = frío' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mixoo', 'seco', 'mi-shoo', null, 'mixoo = seco' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xti''thi', 'mojado', 'shti''-thi', null, 'xti''thi = mojado' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na''ne mika', 'hace calor', 'na''-ne mi-ka', null, 'na''ne = hace; mika = caliente' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na''ne ngúwán', 'hace frío', 'na''-ne ngú-wán', null, 'na''ne = hace; ngúwán = frío' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Maphú mika xúge̱''', 'hace muchísimo calor ahora', 'ma-phú mi-ka shú-ge̱''', null, 'maphú = muchísimo; mika = caliente; xúge̱'' = ahora' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Phú xti''thi ra̱xa̱', 'el zacate está muy mojado', 'phú shti''-thi ra̱-sha̱', null, 'phú = muy; xti''thi = mojado; ra̱xa̱ = zacate' from ct_languages where code = 'tcf';

-- nivel 6 · unidad 1: animales del monte
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Indi̱í''', 'tigre', 'i-ndi̱í''', null, 'indi̱í'' = tigre' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'I̱ña̱''', 'coyote', 'i̱-ña̱''', null, 'i̱ña̱'' = coyote' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ege̱', 'zorro', 'e-ge̱', null, 'ege̱ = zorro' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'A̱ŋa̱''', 'venado', 'a̱-ŋa̱''', null, 'a̱ŋa̱'' = venado' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtuájen', 'conejo', 'shtuá-jen', null, 'xtuájen = conejo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ga̱yú', 'mapache', 'ga̱-yú', null, 'ga̱yú = mapache' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xo̱we̱', 'tlacuache', 'sho̱-we̱', null, 'xo̱we̱ = tlacuache' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ño̱''o̱n', 'pájaro', 'ño̱''-o̱n', null, 'ño̱''o̱n = pájaro' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xu̱kú', 'animal', 'shu̱-kú', null, 'xu̱kú = animal' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Timbáa xu̱kú i̱''kha̱', 'el primer animal viene', 'ti-mbáa shu̱-kú i̱''-kha̱', null, 'timbáa = primero (ser vivo); xu̱kú = animal; i̱''kha̱ = viene' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndi''yoo xtuájen'' rí na̱''kha̱ i̱ña̱''', 'el conejo vio que venía el coyote', 'ndi''-yoo shtuá-jen'' rí na̱''-kha̱ i̱-ña̱''', null, 'ndi''yoo = vio; xtuájen'' = conejo; rí = que; na̱''kha̱ = venía; i̱ña̱'' = coyote' from ct_languages where code = 'tcf';

-- nivel 6 · unidad 2: animales de la casa
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xu̱wán', 'perro', 'shu̱-wán', null, 'xu̱wán = perro' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Míxtu̱un', 'gato', 'mí-shtu̱un', null, 'míxtu̱un = gato' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'A̱ga', 'marrano', 'a̱-ga', null, 'a̱ga = marrano' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtíla̱', 'pollo', 'shtí-la̱', null, 'xtíla̱ = pollo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbáxte̱', 'gallina', 'mbá-shte̱', null, 'mbáxte̱ = gallina' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mba̱xtá', 'gallo', 'mba̱-shtá', null, 'mba̱xtá = gallo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xe̱de̱', 'res', 'she̱-de̱', null, 'xe̱de̱ = res' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtíle̱''', 'mi pollo', 'shtí-le̱''', null, 'xtíla̱ = pollo; -'' = mi' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Juwiin xu̱kú', 'siete animales', 'ju-wiin shu̱-kú', null, 'juwiin = siete (seres vivos); xu̱kú = animal' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Gú''daa mbáa xu̱wán', 'tengo un perro', 'gú''-daa mbáa shu̱-wán', null, 'gú''daa = lo tengo; mbáa = un (ser vivo); xu̱wán = perro' from ct_languages where code = 'tcf';

-- nivel 6 · unidad 3: el cuerpo
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ede̱', 'cabeza', 'e-de̱', null, 'ede̱ = cabeza' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Idu', 'ojo', 'i-du', null, 'idu = ojo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Rakhá', 'nariz', 'ra-khá', null, 'rakhá = nariz' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Raun', 'boca', 'raun', null, 'raun = boca' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ñaún', 'mano', 'ñaún', null, 'ñaún = mano' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na̱khú''', 'mi pie', 'na̱-khú''', null, 'na̱khú'' = mi pie (-'' = mi)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Inu', 'cara', 'i-nu', null, 'inu = cara' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ña''un', 'oreja', 'ña''-un', null, 'ña''un = oreja' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Iñu', 'diente', 'i-ñu', null, 'iñu = diente' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Na''kho idxu̱''', 'me duele la cabeza', 'na''-kho i-dyu̱''', null, 'na''kho = duele; idxu̱'' = mi cabeza' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mi''xá inuu xkuíya̱', 'la punta de la vara es blanca', 'mi''-shá i-nuu shkuí-ya̱', null, 'mi''xá = es blanco; inuu = su cara (la punta); xkuíya̱ = vara' from ct_languages where code = 'tcf';

-- nivel 6 · unidad 4: lo que quiero y lo que tengo
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nando''', 'quiero', 'na-ndo''', null, 'nando'' = quiero (-'' = yo)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nandaa''', 'quieres', 'na-ndaa''', null, 'nandaa'' = quieres (-aa'' = tú)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsíyo''', 'no quiero', 'tsí-yo''', null, 'tsíyo'' = no quiero' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Gí''doo', 'tiene (ser vivo)', 'gí''-doo', null, 'gí''doo = tiene' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nando'' gá''gá', 'quiero ir', 'na-ndo'' gá''-gá', null, 'nando'' = quiero; gá''gá = que vaya yo' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Á nandaa'' gídxú'' dxe̱''', '¿quieres ir?', 'á na-ndaa'' gí-dyú'' dye̱''', null, 'á = marca de pregunta; nandaa'' = quieres; gídxú'' = que vayas; dxe̱'' = cierra la pregunta' from ct_languages where code = 'tcf';

-- nivel 6 · unidad 5: expresiones
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Rámá', 'bueno pues', 'rá-má', null, 'rámá = bueno pues' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndíméjon', '¡qué bueno!; ¡lástima!', 'ndí-mé-jon', null, 'ndíméjon = qué bueno; lástima' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xkua''nii', 'así', 'shkua''-nii', null, 'xkua''nii = así' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Máxí', 'a lo mejor', 'má-shí', null, 'máxí = a lo mejor' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mbu̱jú', 'otra vez, de nuevo', 'mbu̱-jú', null, 'mbu̱jú = otra vez' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Phú', 'muy', 'phú', null, 'phú = muy' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Maphú', 'muy, mucho', 'ma-phú', null, 'maphú = muy (más fuerte que phú)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Phú máján ni''thée̱n', 'habló muy bien', 'phú má-ján ni''-thée̱n', null, 'phú = muy; máján = bien; ni''thée̱n = habló' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ayu ñú''ún mé''', 'dicen que vayas allá', 'a-yu ñú''-ún mé''', null, 'ayu = vete; ñú''ún = allá; mé'' = dicen que' from ct_languages where code = 'tcf';

-- nivel 6 · unidad 6: conversación final
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Maphú natiajon ján jno̱''', 'pues tú sí trabajas mucho', 'ma-phú na-tia-jon ján jno̱''', null, 'maphú = mucho; natiajon = trabajas; ján = tú; jno̱'' = (lo afirma)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Á wapha nidxa̱a'' rá', '¿regresaste temprano?', 'á wa-pha ni-dya̱a'' rá', null, 'á = marca de pregunta; wapha = pronto; nidxa̱a'' = regresaste; rá = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Á ni̱ke̱e̱ go''óo̱ rá', '¿fue a su casa?', 'á ni̱-ke̱e̱ go''-óo̱ rá', null, 'á = marca de pregunta; ni̱ke̱e̱ = fue; go''óo̱ = su casa; rá = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Á wámba̱a̱''ma'' rá', '¿ya terminaste?', 'á wá-mba̱a̱''-ma'' rá', null, 'á = marca de pregunta; wámba̱a̱'' = terminaste; -ma'' = ya; rá = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wámba̱a̱'' rá', 'ya terminaste', 'wá-mba̱a̱'' rá', null, 'wámba̱a̱'' = terminaste; rá = (lo afirma)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ndíne ni̱ma̱ñuu̱ rá', '¿qué aprendió?', 'ndí-ne ni̱-ma̱-ñuu̱ rá', null, 'ndíne = qué; ni̱ma̱ñuu̱ = aprendió; rá = cierra la pregunta' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ni̱ma̱ñuu̱ rá', 'ya aprendió', 'ni̱-ma̱-ñuu̱ rá', null, 'ni̱ma̱ñuu̱ = aprendió; rá = (lo afirma)' from ct_languages where code = 'tcf';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Maphú natiajon ján ña̱''', 'pues trabajas mucho', 'ma-phú na-tia-jon ján ña̱''', null, 'maphú = mucho; natiajon = trabajas; ján = tú; ña̱'' = (lo afirma)' from ct_languages where code = 'tcf';

-- ─────────────────────────────────────────────
--  5. rl_unit_vocab — vocabulario por unidad
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 1
and v.word in ('Watsa ló''', 'Watsaa''', 'Watsa la''', 'Wakha̱'' ló''', 'Wakhiá ló''', 'Wakhiáa''', 'Á gúkuíín'' xóó');

-- nivel 1 · unidad 2: despedidas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 2
and v.word in ('Mba̱ya̱a̱'' gátsíí mi''cha̱', 'Mu̱''da mijnáa ló'' gátsíí', 'Mu̱''da mijnáa ló'' wakhíí', 'Gátsíí', 'Wakhíí', 'Mi''cha̱', 'Naka', 'Ayu');

-- nivel 1 · unidad 3: ¿quién eres?
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 3
and v.word in ('Ndíne mbi''yaa'' ró''', 'Mbiyu'' Pedro', 'Mbi''i', 'Mbi''yuu', 'Ikhúún''', 'Ikháán''', 'Ikhaa̱');

-- nivel 1 · unidad 4: agradecer y responder
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 4
and v.word in ('Dínuma̱a''', 'Dínuma̱a''la''', 'Aan', 'Eei̱', 'Jó''o̱n', 'Máján', 'Ma̱nújngo'' inaa''', 'Á ma̱goo rá');

-- nivel 1 · unidad 5: cómo me siento
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 5
and v.word in ('Najáñu''', 'Najáñuu', 'Na̱xki̱dxu̱''', 'Najándao''', 'Najrámu̱''', 'Ní''ngo̱''', 'Nadxaa''', 'Á na̱xki̱dxa̱a̱ rá', 'Najáñuu̱ mé''');

-- nivel 1 · unidad 6: conversación básica
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 6
and v.word in ('Náá xtaa ró''', 'Ná- Kombáwíí', 'Náá ñajuun rú''khue̱n rá', 'Me̱''pha̱a̱', 'Ajngáló''', 'Xtílo̱o̱', 'Mañuwi̱ín');

-- nivel 2 · unidad 1: pronombres personales
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 1
and v.word in ('Ikháa̱-n''ló''', 'Ikháa̱-n''xo̱''', 'Ikháa̱-n''la''', 'Ikhi̱in', 'Ikhaa̱ na''khui̱i̱ guma', 'Ikhi̱in na''phi̱i̱ guma', 'Ikháa̱-n''ló'' mo̱''gua̱ló'' A̱''pha̱á');

-- nivel 2 · unidad 2: la familia
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 2
and v.word in ('Ru̱dú''', 'Anu̱''', 'Naka̱ xuáá ru̱dú'' ga̱jma̱á anu̱''', 'Ada̱', 'A''diáa''', 'Adée̱', 'I̱ji̱n''', 'Ada̱ tsíge̱'' na''negajma̱a̱');

-- nivel 2 · unidad 3: los abuelos y los hermanos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 3
and v.word in ('Xi̱''ñú', 'Xíñu', 'Dxíyo̱''', 'Ge̱''the̱''', 'A̱mu''', 'Dríxa̱', 'Phú najáñuu xíñu', 'Mbáa táta̱ na''thúun dxíyo̱o̱');

-- nivel 2 · unidad 4: cómo es
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 4
and v.word in ('Mba̱a̱', 'Lájuíin', 'Gúkú', 'Tsída̱''', 'Xndútsí', 'Xu̱wán mba̱a̱', 'Máján ixí', 'Mba̱a̱ guéño gu''wá');

-- nivel 2 · unidad 5: los colores
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 5
and v.word in ('Ma̱ña''', 'Mi''xá', 'Skuni', 'Maxa', 'Mu̱jmu̱''', 'Mi̱ga̱''', 'Itsí mi''xá', 'Xtíin mi''smba');

-- nivel 2 · unidad 6: contar del uno al cinco
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 6
and v.word in ('Mbá', 'A̱jma̱', 'Atsú', 'Akho̱', 'Witsu', 'Mbáa', 'A̱jma̱ guma', 'Atsúun xa̱bo̱');

-- nivel 3 · unidad 1: palabras para preguntar
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 1
and v.word in ('Ndíne', 'Tsáa', 'Náá', 'Nguáná', 'Nguátha̱', 'Xáne', 'Á mba̱a̱ dxe̱''', 'Ndíne gá''ni̱i̱ ikhaa̱ rá');

-- nivel 3 · unidad 2: mi casa y mi comunidad
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 2
and v.word in ('Gu''wá', 'Go''ó''', 'Gu''wáá', 'Xuajen', 'Xuajiun''', 'Xkrugua', 'Táta̱ gída̱'' aúun gu''wá', 'Na̱''khe̱e̱ gu''wáá');

-- nivel 3 · unidad 3: contar del seis al diez
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 3
and v.word in ('Majon', 'Juwan', 'Migiñu', 'Mijnagu̱wa̱''', 'Gu̱wa̱''', 'Mbáskíñú', 'Witsu mbi''i', 'Akho̱ gu''wá');

-- nivel 3 · unidad 4: lugares y cosas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 4
and v.word in ('Júba̱', 'Mañuu', 'Xaná', 'Xuáá', 'Jamba̱a̱', 'Itsí', 'Ríga̱', 'Ni̱ke̱e̱ júba̱á', 'A̱jma̱ jamba̱a̱');

-- nivel 3 · unidad 5: cerca y lejos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 5
and v.word in ('Mijngi', 'Tsíngua̱''', 'Ge̱jio', 'A̱''khue̱n', 'Ñú''ún', 'Ríge̱''', 'Rú''khue̱n', 'Tsíngua̱'' guéño ni̱ke̱e̱', 'Ñú''ún júwa̱'' xa̱bo̱');

-- nivel 3 · unidad 6: preguntas útiles
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 6
and v.word in ('Mbúkha̱a̱', 'Araxnú'' rí máján', 'Nda''yóo', 'Tsíyo̱o̱', 'Tsiánguá', 'Nguáná gídxá'' mbu̱jú rá', 'Náá xtaa rá');

-- nivel 4 · unidad 1: hoy, ayer y mañana
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 1
and v.word in ('Xúge̱''', 'Ri̱xi̱í', 'Nda̱wa̱á', 'Jáma̱', 'Wapha', 'Táta̱ ni̱''kha̱ ri̱xi̱í', 'Ri̱xi̱í nika gáñajon');

-- nivel 4 · unidad 2: la naturaleza
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 2
and v.word in ('A̱kha̱''', 'Go̱n''', 'Ru''wa', 'Mikhu', 'Mikhuíí', 'Iya', 'To̱ka̱ya̱''', 'Na̱xnú ru''wa', 'Naríya̱ a̱kha̱''');

-- nivel 4 · unidad 3: lo que hago
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 3
and v.word in ('Nakho', 'Nagú', 'Na̱ne̱', 'Na̱tha̱n', 'Na̱tháán', 'Na̱xna̱', 'Tsetse', 'Naka tsetse', 'Tsetse ika');

-- nivel 4 · unidad 4: lo que pasó
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 4
and v.word in ('Ni̱ne̱', 'Ni̱tha̱n', 'Nigú', 'Tá''thée̱n', 'Ikhaa̱ ni̱ke̱e̱', 'Ikhi̱in nigóo̱', 'Nikui''tsi̱i̱má''');

-- nivel 4 · unidad 5: ahora y después
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 5
and v.word in ('Ma̱ne̱', 'Ma̱tha̱n', 'Ma̱''gálo̱''', 'Ma̱xá''gá', 'Nakui''tsi̱i̱má''', 'Á nikui''tsi̱i̱má'' rá', 'Ído̱ gá''gá, mi̱dxa̱''');

-- nivel 4 · unidad 6: repaso del tiempo
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 6
and v.word in ('Mbro''on', 'Nimi''tsú', 'Mbayo̱''', 'Mbé-gu', 'Xóó', 'Xóó natiajon rí mbro''on', 'Rí xóó mi''cha̱ mangaa', 'Nguáná wámba̱a̱'' rá');

-- nivel 5 · unidad 1: la comida
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 1
and v.word in ('Guma', 'Ixí', 'Yaja', 'Duun', 'Xuwi', 'Ya''dú', 'Gúwan', 'Atsolá guma', 'Máján nakue''tso a̱ga');

-- nivel 5 · unidad 2: frutas y plantas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 2
and v.word in ('Ndxá-ma', 'Rága', 'Láxa̱', 'Xndúdiin', 'Di̱in', 'Rúna', 'Re̱''e̱', 'Ixe̱', 'Mba''a ixe̱', 'Tsu̱du̱u̱ iná ríga̱ yáá');

-- nivel 5 · unidad 3: en la cocina
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 3
and v.word in ('Daan', 'Ifi̱í', 'Tse̱no̱', 'Xúba̱', 'Madíí', 'Agu', 'Yáá', 'Nigo̱'' guma', 'Witsu guma laka');

-- nivel 5 · unidad 4: acciones del día
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 4
and v.word in ('Nagáyuu', 'Na̱''tsí-n', 'Na''negajma̱a̱', 'Na''gui̱i̱', 'Na''ña̱a̱', 'Phú nagáyuu ada̱', 'Tsíge̱'' na''negajma̱a̱');

-- nivel 5 · unidad 5: trabajos de la casa
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 5
and v.word in ('Ñajon', 'Xaxtu', 'Xtíin', 'I̱mba̱ xaxtu', 'Ni''xmíi̱ xtíin', 'Na''ni̱i̱ gu''wá', 'Tsetse naka ra̱ña̱úún xidi̱''');

-- nivel 5 · unidad 6: caliente y frío
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 6
and v.word in ('Mika', 'Ngúwán', 'Mixoo', 'Xti''thi', 'Na''ne mika', 'Na''ne ngúwán', 'Maphú mika xúge̱''', 'Phú xti''thi ra̱xa̱');

-- nivel 6 · unidad 1: animales del monte
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 1
and v.word in ('Indi̱í''', 'I̱ña̱''', 'Ege̱', 'A̱ŋa̱''', 'Xtuájen', 'Ga̱yú', 'Xo̱we̱', 'Ño̱''o̱n', 'Xu̱kú', 'Timbáa xu̱kú i̱''kha̱', 'Ndi''yoo xtuájen'' rí na̱''kha̱ i̱ña̱''');

-- nivel 6 · unidad 2: animales de la casa
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 2
and v.word in ('Xu̱wán', 'Míxtu̱un', 'A̱ga', 'Xtíla̱', 'Mbáxte̱', 'Mba̱xtá', 'Xe̱de̱', 'Xtíle̱''', 'Juwiin xu̱kú', 'Gú''daa mbáa xu̱wán');

-- nivel 6 · unidad 3: el cuerpo
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 3
and v.word in ('Ede̱', 'Idu', 'Rakhá', 'Raun', 'Ñaún', 'Na̱khú''', 'Inu', 'Ña''un', 'Iñu', 'Na''kho idxu̱''', 'Mi''xá inuu xkuíya̱');

-- nivel 6 · unidad 4: lo que quiero y lo que tengo
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 4
and v.word in ('Nando''', 'Nandaa''', 'Tsíyo''', 'Gí''doo', 'Nando'' gá''gá', 'Á nandaa'' gídxú'' dxe̱''');

-- nivel 6 · unidad 5: expresiones
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 5
and v.word in ('Rámá', 'Ndíméjon', 'Xkua''nii', 'Máxí', 'Mbu̱jú', 'Phú', 'Maphú', 'Phú máján ni''thée̱n', 'Ayu ñú''ún mé''');

-- nivel 6 · unidad 6: conversación final
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 6
and v.word in ('Maphú natiajon ján jno̱''', 'Á wapha nidxa̱a'' rá', 'Á ni̱ke̱e̱ go''óo̱ rá', 'Á wámba̱a̱''ma'' rá', 'Wámba̱a̱'' rá', 'Ndíne ni̱ma̱ñuu̱ rá', 'Ni̱ma̱ñuu̱ rá', 'Maphú natiajon ján ña̱''');

-- ─────────────────────────────────────────────
--  6. ejercicios (6 por unidad: 4 opción múltiple + 2 completar)
--     las opciones incorrectas salen de la misma unidad o de unidades anteriores
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Buenos días (saludo al amanecer)',
       '["Watsa ló''"]',
       '["Wakhiá ló''", "Watsa ló''", "Á gúkuíín'' xóó", "Watsa la''"]',
       'citlali',
       'Watsa ló'': watsa (amanecer (watsi)) + ló'' (nosotros (incluye al que escucha))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Buenas tardes (al atardecer)',
       '["Wakhiá ló''"]',
       '["Watsaa''", "Wakhiá ló''", "Watsa ló''", "Wakhiáa''"]',
       'coltzin',
       'Wakhiá ló'': wakhiá (atardecer (wakhíí = tarde)) + ló'' (nosotros)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Buenos días (a una persona)',
       '["Watsaa''"]',
       '["Wakha̱'' ló''", "Á gúkuíín'' xóó", "Watsaa''", "Wakhiá ló''"]',
       'neza',
       'Watsaa'': watsa (amanecer) + -aa'' (tú)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Buenas tardes (a una persona)',
       '["Wakhiáa''"]',
       '["Wakhiáa''", "Wakhiá ló''", "Watsa ló''", "Watsa la''"]',
       'tonatiuh',
       'Wakhiáa'': wakhiá (atardecer) + -aa'' (tú)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Watsa ______',
       '["ló''", "Watsa ló''"]',
       null,
       'xochitl',
       'ló'' = nosotros (incluye al que escucha)',
       20, 'medium',
       'Buenos días (saludo al amanecer)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Á gúkuíín'' ______',
       '["xóó", "Á gúkuíín'' xóó"]',
       null,
       'aquetzalli',
       'xóó = todavía',
       20, 'medium',
       '¿todavía estás fuerte (de salud)?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 1;

-- nivel 1 · unidad 2: despedidas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mañana (el día siguiente)',
       '["Gátsíí"]',
       '["Ayu", "Gátsíí", "Wakhíí", "Watsa la''"]',
       'yohualli',
       'Gátsíí significa mañana (el día siguiente)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tarde',
       '["Wakhíí"]',
       '["Mu̱''da mijnáa ló'' wakhíí", "Á gúkuíín'' xóó", "Mu̱''da mijnáa ló'' gátsíí", "Wakhíí"]',
       'citlali',
       'Wakhíí significa tarde',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Voy',
       '["Naka"]',
       '["Mu̱''da mijnáa ló'' gátsíí", "Naka", "Wakhíí", "Wakhiáa''"]',
       'coltzin',
       'Naka significa voy',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Vete',
       '["Ayu"]',
       '["Wakhíí", "Mu̱''da mijnáa ló'' wakhíí", "Ayu", "Wakhiáa''"]',
       'neza',
       'Ayu significa vete',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mu̱''da mijnáa ló'' ______',
       '["gátsíí", "Mu̱''da mijnáa ló'' gátsíí", "Mù''da mijnáa ló'' gátsíí"]',
       null,
       'tonatiuh',
       'gátsíí = mañana',
       20, 'medium',
       'Nos vemos mañana'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mba̱ya̱a̱'' gátsíí ______',
       '["mi''cha̱", "Mba̱ya̱a̱'' gátsíí mi''cha̱", "mi''chà", "Mbàyàà'' gátsíí mi''chà"]',
       null,
       'xochitl',
       'mi''cha̱ = temprano',
       20, 'medium',
       'Nos vemos mañana temprano'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 2;

-- nivel 1 · unidad 3: ¿quién eres?
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo',
       '["Ikhúún''"]',
       '["Ikhúún''", "Mbi''yuu", "Mu̱''da mijnáa ló'' gátsíí", "Ndíne mbi''yaa'' ró''"]',
       'aquetzalli',
       'Ikhúún'' significa yo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tú, usted',
       '["Ikháán''"]',
       '["Ikháán''", "Gátsíí", "Mbi''yuu", "Ikhúún''"]',
       'yohualli',
       'Ikháán'' significa tú, usted',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Él, ella',
       '["Ikhaa̱"]',
       '["Ikhaa̱", "Mbiyu'' Pedro", "Ndíne mbi''yaa'' ró''", "Gátsíí"]',
       'citlali',
       'Ikhaa̱ significa él, ella',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nombre; día',
       '["Mbi''i"]',
       '["Ikhaa̱", "Naka", "Mbiyu'' Pedro", "Mbi''i"]',
       'coltzin',
       'Mbi''i significa nombre; día',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ndíne ______ ró''',
       '["mbi''yaa''", "Ndíne mbi''yaa'' ró''"]',
       null,
       'neza',
       'mbi''yaa'' = tu nombre',
       20, 'medium',
       '¿cómo te llamas?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ Pedro',
       '["Mbiyu''", "Mbiyu'' Pedro"]',
       null,
       'tonatiuh',
       'mbiyu'' = mi nombre',
       20, 'medium',
       'Me llamo Pedro'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 3;

-- nivel 1 · unidad 4: agradecer y responder
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Gracias',
       '["Dínuma̱a''"]',
       '["Watsa la''", "Dínuma̱a''", "Ma̱nújngo'' inaa''", "Dínuma̱a''la''"]',
       'xochitl',
       'Dínuma̱a'' significa gracias',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Sí',
       '["Aan"]',
       '["Eei̱", "Dínuma̱a''la''", "Watsaa''", "Aan"]',
       'aquetzalli',
       'Aan significa sí',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No',
       '["Jó''o̱n"]',
       '["Jó''o̱n", "Eei̱", "Á ma̱goo rá", "Mu̱''da mijnáa ló'' gátsíí"]',
       'yohualli',
       'Jó''o̱n significa no',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bien, bueno',
       '["Máján"]',
       '["Eei̱", "Máján", "Á ma̱goo rá", "Ikhúún''"]',
       'citlali',
       'Máján significa bien, bueno',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ma̱nújngo'' ______',
       '["inaa''", "Ma̱nújngo'' inaa''", "Mànújngo'' inaa''"]',
       null,
       'coltzin',
       'inaa'' = tu cara (ante ti)',
       20, 'medium',
       'Con permiso (lit. pasaré ante ti)'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Á ______ rá',
       '["ma̱goo", "Á ma̱goo rá", "màgoo", "Á màgoo rá"]',
       null,
       'neza',
       'ma̱goo = se podrá',
       20, 'medium',
       '¿se puede?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 4;

-- nivel 1 · unidad 5: cómo me siento
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy enfermo',
       '["Najáñu''"]',
       '["Jó''o̱n", "Á na̱xki̱dxa̱a̱ rá", "Najándao''", "Najáñu''"]',
       'tonatiuh',
       'Najáñu'' significa estoy enfermo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tengo hambre',
       '["Na̱xki̱dxu̱''"]',
       '["Na̱xki̱dxu̱''", "Najándao''", "Á na̱xki̱dxa̱a̱ rá", "Gátsíí"]',
       'xochitl',
       'Na̱xki̱dxu̱'' significa tengo hambre',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tengo sed',
       '["Najándao''"]',
       '["Ní''ngo̱''", "Mbi''i", "Najáñuu", "Najándao''"]',
       'aquetzalli',
       'Najándao'' significa tengo sed',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estoy cansado',
       '["Ní''ngo̱''"]',
       '["Ikhaa̱", "Najáñuu̱ mé''", "Najáñuu", "Ní''ngo̱''"]',
       'yohualli',
       'Ní''ngo̱'' significa estoy cansado',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Á ______ rá',
       '["na̱xki̱dxa̱a̱", "Á na̱xki̱dxa̱a̱ rá", "nàxkìdxàà", "Á nàxkìdxàà rá"]',
       null,
       'citlali',
       'na̱xki̱dxa̱a̱ = tienes hambre',
       20, 'medium',
       '¿tienes hambre?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Najáñuu̱ ______',
       '["mé''", "Najáñuu̱ mé''", "Najáñuù mé''"]',
       null,
       'coltzin',
       'mé'' = dicen que (lo oí de otros)',
       20, 'medium',
       'Dicen que está enfermo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 5;

-- nivel 1 · unidad 6: conversación básica
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Me''phaa (pueblo y lengua; tlapaneco)',
       '["Me̱''pha̱a̱"]',
       '["Me̱''pha̱a̱", "Náá ñajuun rú''khue̱n rá", "Xtílo̱o̱", "Á ma̱goo rá"]',
       'neza',
       'Me̱''pha̱a̱ significa me''phaa (pueblo y lengua; tlapaneco)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nuestra lengua, nuestra palabra',
       '["Ajngáló''"]',
       '["Najáñuu̱ mé''", "Náá xtaa ró''", "Náá ñajuun rú''khue̱n rá", "Ajngáló''"]',
       'tonatiuh',
       'Ajngáló'': ajngáa (palabra, lengua) + -ló'' (nuestra)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Español (lengua)',
       '["Xtílo̱o̱"]',
       '["Mu̱''da mijnáa ló'' gátsíí", "Ajngáló''", "Xtílo̱o̱", "Ná- Kombáwíí"]',
       'xochitl',
       'Xtílo̱o̱ significa español (lengua)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Malinaltepec',
       '["Mañuwi̱ín"]',
       '["Náá xtaa ró''", "Xtílo̱o̱", "Wakhiáa''", "Mañuwi̱ín"]',
       'aquetzalli',
       'Mañuwi̱ín significa Malinaltepec',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Náá ______ ró''',
       '["xtaa", "Náá xtaa ró''"]',
       null,
       'yohualli',
       'xtaa = vives',
       20, 'medium',
       '¿dónde vives?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Náá ñajuun ______ rá',
       '["rú''khue̱n", "Náá ñajuun rú''khue̱n rá", "rú''khuèn", "Náá ñajuun rú''khuèn rá"]',
       null,
       'citlali',
       'rú''khue̱n = eso',
       20, 'medium',
       '¿dónde es eso?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 6;

-- nivel 2 · unidad 1: pronombres personales
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nosotros (contigo)',
       '["Ikháa̱-n''ló''"]',
       '["Ikháa̱-n''ló''", "Na̱xki̱dxu̱''", "Ikháa̱-n''la''", "Ikhi̱in na''phi̱i̱ guma"]',
       'coltzin',
       'Ikháa̱-n''ló'': ikháa̱ (él, ella) + -n''ló'' (nosotros (incluye al que escucha))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nosotros (sin ti)',
       '["Ikháa̱-n''xo̱''"]',
       '["Ikháa̱-n''ló'' mo̱''gua̱ló'' A̱''pha̱á", "Ikháán''", "Ikháa̱-n''xo̱''", "Ikhaa̱ na''khui̱i̱ guma"]',
       'neza',
       'Ikháa̱-n''xo̱'': ikháa̱ (él, ella) + -n''xo̱'' (nosotros (sin el que escucha))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ustedes',
       '["Ikháa̱-n''la''"]',
       '["Mbiyu'' Pedro", "Ikhi̱in na''phi̱i̱ guma", "Ikhi̱in", "Ikháa̱-n''la''"]',
       'tonatiuh',
       'Ikháa̱-n''la'': ikháa̱ (él, ella) + -n''la'' (ustedes)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ellos, ellas',
       '["Ikhi̱in"]',
       '["Mba̱ya̱a̱'' gátsíí mi''cha̱", "Ikhi̱in", "Ikhi̱in na''phi̱i̱ guma", "Ikhaa̱ na''khui̱i̱ guma"]',
       'xochitl',
       'Ikhi̱in significa ellos, ellas',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ikhaa̱ ______ guma',
       '["na''khui̱i̱", "Ikhaa̱ na''khui̱i̱ guma", "na''khuìì", "Ikhaà na''khuìì guma"]',
       null,
       'aquetzalli',
       'na''khui̱i̱ = come',
       20, 'medium',
       'Él/ella come tortilla'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ikhi̱in na''phi̱i̱ ______',
       '["guma", "Ikhi̱in na''phi̱i̱ guma", "Ikhìin na''phìì guma"]',
       null,
       'yohualli',
       'guma = tortilla',
       20, 'medium',
       'Ellos/ellas comen tortilla'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 1;

-- nivel 2 · unidad 2: la familia
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi madre',
       '["Ru̱dú''"]',
       '["I̱ji̱n''", "Ada̱ tsíge̱'' na''negajma̱a̱", "Ndíne mbi''yaa'' ró''", "Ru̱dú''"]',
       'citlali',
       'Ru̱dú'' significa mi madre',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi padre',
       '["Anu̱''"]',
       '["Anu̱''", "Wakhíí", "I̱ji̱n''", "Naka̱ xuáá ru̱dú'' ga̱jma̱á anu̱''"]',
       'coltzin',
       'Anu̱'' significa mi padre',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hijo, hija; niño, niña',
       '["Ada̱"]',
       '["Ada̱", "Ru̱dú''", "Ikháa̱-n''ló'' mo̱''gua̱ló'' A̱''pha̱á", "Adée̱"]',
       'neza',
       'Ada̱ significa hijo, hija; niño, niña',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tu hijo',
       '["A''diáa''"]',
       '["Ru̱dú''", "Ní''ngo̱''", "I̱ji̱n''", "A''diáa''"]',
       'tonatiuh',
       'A''diáa'' significa tu hijo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Naka̱ xuáá ru̱dú'' ga̱jma̱á ______',
       '["anu̱''", "Naka̱ xuáá ru̱dú'' ga̱jma̱á anu̱''", "anù''", "Nakà xuáá rùdú'' gàjmàá anù''"]',
       null,
       'xochitl',
       'anu̱'' = mi padre',
       20, 'medium',
       'Mi madre va al mercado con mi padre'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tsíge̱'' na''negajma̱a̱',
       '["Ada̱", "Ada̱ tsíge̱'' na''negajma̱a̱", "Adà", "Adà tsígè'' na''negajmàà"]',
       null,
       'aquetzalli',
       'ada̱ = niño',
       20, 'medium',
       'Este niño está estudiando'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 2;

-- nivel 2 · unidad 3: los abuelos y los hermanos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Abuelo; anciano',
       '["Xi̱''ñú"]',
       '["Xi̱''ñú", "Ge̱''the̱''", "Phú najáñuu xíñu", "I̱ji̱n''"]',
       'yohualli',
       'Xi̱''ñú significa abuelo; anciano',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Abuela; anciana',
       '["Xíñu"]',
       '["Anu̱''", "Dríxa̱", "Xíñu", "Xi̱''ñú"]',
       'citlali',
       'Xíñu significa abuela; anciana',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hermano',
       '["Dxíyo̱''"]',
       '["Najrámu̱''", "Phú najáñuu xíñu", "Dxíyo̱''", "Xíñu"]',
       'coltzin',
       'Dxíyo̱'' significa mi hermano',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi tío',
       '["A̱mu''"]',
       '["Dríxa̱", "A̱mu''", "Dxíyo̱''", "Ná- Kombáwíí"]',
       'neza',
       'A̱mu'' significa mi tío',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Phú najáñuu ______',
       '["xíñu", "Phú najáñuu xíñu"]',
       null,
       'tonatiuh',
       'xíñu = abuela',
       20, 'medium',
       'La abuelita está muy enferma'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mbáa táta̱ na''thúun ______',
       '["dxíyo̱o̱", "Mbáa táta̱ na''thúun dxíyo̱o̱", "dxíyòò", "Mbáa tátà na''thúun dxíyòò"]',
       null,
       'xochitl',
       'dxíyo̱o̱ = su hermano',
       20, 'medium',
       'Un señor le habla a su hermano'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 3;

-- nivel 2 · unidad 4: cómo es
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Grande',
       '["Mba̱a̱"]',
       '["Mba̱a̱", "Ná- Kombáwíí", "Xndútsí", "Gúkú"]',
       'aquetzalli',
       'Mba̱a̱ significa grande',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pequeño, chico',
       '["Lájuíin"]',
       '["Anu̱''", "Lájuíin", "Xu̱wán mba̱a̱", "Mba̱a̱ guéño gu''wá"]',
       'yohualli',
       'Lájuíin significa pequeño, chico',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duro',
       '["Gúkú"]',
       '["Xu̱wán mba̱a̱", "Najrámu̱''", "Máján ixí", "Gúkú"]',
       'citlali',
       'Gúkú significa duro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Alto',
       '["Tsída̱''"]',
       '["Mba̱a̱", "Mba̱a̱ guéño gu''wá", "Ge̱''the̱''", "Tsída̱''"]',
       'coltzin',
       'Tsída̱'' significa alto',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Máján ______',
       '["ixí", "Máján ixí"]',
       null,
       'neza',
       'ixí = maíz',
       20, 'medium',
       'El maíz es bueno'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mba̱a̱ guéño ______',
       '["gu''wá", "Mba̱a̱ guéño gu''wá", "Mbàà guéño gu''wá"]',
       null,
       'tonatiuh',
       'gu''wá = casa',
       20, 'medium',
       'La casa es muy grande'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 4;

-- nivel 2 · unidad 5: los colores
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Rojo',
       '["Ma̱ña''"]',
       '["Ma̱ña''", "Xndútsí", "Itsí mi''xá", "Xtíin mi''smba"]',
       'xochitl',
       'Ma̱ña'' significa rojo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Blanco',
       '["Mi''xá"]',
       '["Itsí mi''xá", "Watsa la''", "Mi''xá", "Maxa"]',
       'aquetzalli',
       'Mi''xá significa blanco',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Negro',
       '["Skuni"]',
       '["Mi̱ga̱''", "Skuni", "Mu̱jmu̱''", "Wakhíí"]',
       'yohualli',
       'Skuni significa negro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Verde',
       '["Maxa"]',
       '["Mba̱ya̱a̱'' gátsíí mi''cha̱", "Xtíin mi''smba", "Skuni", "Maxa"]',
       'citlali',
       'Maxa significa verde',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Itsí ______',
       '["mi''xá", "Itsí mi''xá"]',
       null,
       'coltzin',
       'mi''xá = blanco',
       20, 'medium',
       'Piedra blanca'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Xtíin ______',
       '["mi''smba", "Xtíin mi''smba"]',
       null,
       'neza',
       'mi''smba = sucio',
       20, 'medium',
       'Tela sucia'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 5;

-- nivel 2 · unidad 6: contar del uno al cinco
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Uno (cosa)',
       '["Mbá"]',
       '["Tsída̱''", "Atsúun xa̱bo̱", "Mbáa", "Mbá"]',
       'tonatiuh',
       'Mbá significa uno (cosa)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dos',
       '["A̱jma̱"]',
       '["Atsúun xa̱bo̱", "A̱jma̱", "Ma̱ña''", "Akho̱"]',
       'xochitl',
       'A̱jma̱ significa dos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tres',
       '["Atsú"]',
       '["A̱jma̱", "Atsú", "A̱jma̱ guma", "Mba̱a̱"]',
       'aquetzalli',
       'Atsú significa tres',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cuatro',
       '["Akho̱"]',
       '["Akho̱", "Ikhi̱in na''phi̱i̱ guma", "Atsúun xa̱bo̱", "Atsú"]',
       'yohualli',
       'Akho̱ significa cuatro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'A̱jma̱ ______',
       '["guma", "A̱jma̱ guma", "Àjmà guma"]',
       null,
       'citlali',
       'guma = tortilla',
       20, 'medium',
       'Dos tortillas'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Atsúun ______',
       '["xa̱bo̱", "Atsúun xa̱bo̱", "xàbò", "Atsúun xàbò"]',
       null,
       'coltzin',
       'xa̱bo̱ = persona',
       20, 'medium',
       'Tres personas'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 2 and u.unit_num = 6;

-- nivel 3 · unidad 1: palabras para preguntar
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Qué',
       '["Ndíne"]',
       '["Najrámu̱''", "Tsáa", "Xáne", "Ndíne"]',
       'neza',
       'Ndíne significa qué',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quién',
       '["Tsáa"]',
       '["Ndíne gá''ni̱i̱ ikhaa̱ rá", "Ndíne", "Wakhiá ló''", "Tsáa"]',
       'tonatiuh',
       'Tsáa significa quién',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dónde',
       '["Náá"]',
       '["Mi̱ga̱''", "Nguáná", "Náá", "Ndíne"]',
       'xochitl',
       'Náá significa dónde',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cuándo',
       '["Nguáná"]',
       '["Nguáná", "Ikháa̱-n''ló''", "Tsáa", "Ndíne gá''ni̱i̱ ikhaa̱ rá"]',
       'aquetzalli',
       'Nguáná significa cuándo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Á ______ dxe̱''',
       '["mba̱a̱", "Á mba̱a̱ dxe̱''", "mbàà", "Á mbàà dxè''"]',
       null,
       'yohualli',
       'mba̱a̱ = es grande',
       20, 'medium',
       '¿es grande?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ndíne gá''ni̱i̱ ______ rá',
       '["ikhaa̱", "Ndíne gá''ni̱i̱ ikhaa̱ rá", "ikhaà", "Ndíne gá''nìì ikhaà rá"]',
       null,
       'citlali',
       'ikhaa̱ = él',
       20, 'medium',
       '¿y él, qué hará?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 1;

-- nivel 3 · unidad 2: mi casa y mi comunidad
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Casa',
       '["Gu''wá"]',
       '["Xuajiun''", "Gu''wá", "Náá", "Na̱''khe̱e̱ gu''wáá"]',
       'coltzin',
       'Gu''wá significa casa',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi casa',
       '["Go''ó''"]',
       '["Táta̱ gída̱'' aúun gu''wá", "Nguátha̱", "Go''ó''", "Gu''wáá"]',
       'neza',
       'Go''ó'' significa mi casa',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pueblo',
       '["Xuajen"]',
       '["Mu̱''da mijnáa ló'' gátsíí", "Go''ó''", "Xuajen", "Xkrugua"]',
       'tonatiuh',
       'Xuajen significa pueblo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Puerta',
       '["Xkrugua"]',
       '["Xkrugua", "A̱jma̱ guma", "Go''ó''", "Xuajen"]',
       'xochitl',
       'Xkrugua significa puerta',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Táta̱ gída̱'' aúun ______',
       '["gu''wá", "Táta̱ gída̱'' aúun gu''wá", "Tátà gídà'' aúun gu''wá"]',
       null,
       'aquetzalli',
       'gu''wá = casa',
       20, 'medium',
       'El señor está dentro de la casa'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Na̱''khe̱e̱ ______',
       '["gu''wáá", "Na̱''khe̱e̱ gu''wáá", "Nà''khèè gu''wáá"]',
       null,
       'yohualli',
       'gu''wáá = en la casa',
       20, 'medium',
       'Viene de la casa'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 2;

-- nivel 3 · unidad 3: contar del seis al diez
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Seis',
       '["Majon"]',
       '["Náá ñajuun rú''khue̱n rá", "Mijnagu̱wa̱''", "Witsu mbi''i", "Majon"]',
       'citlali',
       'Majon significa seis',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Siete',
       '["Juwan"]',
       '["Juwan", "Mbáskíñú", "Mu̱jmu̱''", "Akho̱ gu''wá"]',
       'coltzin',
       'Juwan significa siete',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ocho',
       '["Migiñu"]',
       '["Gu̱wa̱''", "A''diáa''", "Migiñu", "Juwan"]',
       'neza',
       'Migiñu significa ocho',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Diez',
       '["Gu̱wa̱''"]',
       '["Migiñu", "Gu̱wa̱''", "Akho̱ gu''wá", "Náá xtaa ró''"]',
       'tonatiuh',
       'Gu̱wa̱'' significa diez',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Witsu ______',
       '["mbi''i", "Witsu mbi''i"]',
       null,
       'xochitl',
       'mbi''i = día',
       20, 'medium',
       'Cinco días'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ gu''wá',
       '["Akho̱", "Akho̱ gu''wá", "Akhò", "Akhò gu''wá"]',
       null,
       'aquetzalli',
       'akho̱ = cuatro',
       20, 'medium',
       'Cuatro casas'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 3;

-- nivel 3 · unidad 4: lugares y cosas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cerro',
       '["Júba̱"]',
       '["Najrámu̱''", "A̱jma̱ jamba̱a̱", "Ríga̱", "Júba̱"]',
       'yohualli',
       'Júba̱ significa cerro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Río',
       '["Mañuu"]',
       '["Ríga̱", "Gu''wá", "Mañuu", "Xaná"]',
       'citlali',
       'Mañuu significa río',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Monte',
       '["Xaná"]',
       '["I̱ji̱n''", "A̱jma̱ jamba̱a̱", "Jamba̱a̱", "Xaná"]',
       'coltzin',
       'Xaná significa monte',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mercado',
       '["Xuáá"]',
       '["Ríga̱", "Xáne", "Itsí", "Xuáá"]',
       'neza',
       'Xuáá significa mercado',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ni̱ke̱e̱ ______',
       '["júba̱á", "Ni̱ke̱e̱ júba̱á", "júbàá", "Nìkèè júbàá"]',
       null,
       'tonatiuh',
       'júba̱á = al cerro',
       20, 'medium',
       'Fue al cerro'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'A̱jma̱ ______',
       '["jamba̱a̱", "A̱jma̱ jamba̱a̱", "jambàà", "Àjmà jambàà"]',
       null,
       'xochitl',
       'jamba̱a̱ = camino',
       20, 'medium',
       'Dos caminos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 4;

-- nivel 3 · unidad 5: cerca y lejos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cerca',
       '["Mijngi"]',
       '["Mijngi", "Ge̱jio", "Ada̱", "Ñú''ún júwa̱'' xa̱bo̱"]',
       'aquetzalli',
       'Mijngi significa cerca',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lejos',
       '["Tsíngua̱''"]',
       '["Gátsíí", "Mijngi", "Tsíngua̱''", "Ñú''ún"]',
       'yohualli',
       'Tsíngua̱'' significa lejos',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Aquí',
       '["Ge̱jio"]',
       '["Ríge̱''", "Tsíngua̱'' guéño ni̱ke̱e̱", "Ná- Kombáwíí", "Ge̱jio"]',
       'citlali',
       'Ge̱jio significa aquí',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Allá',
       '["Ñú''ún"]',
       '["A̱''khue̱n", "Adée̱", "Tsíngua̱'' guéño ni̱ke̱e̱", "Ñú''ún"]',
       'coltzin',
       'Ñú''ún significa allá',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tsíngua̱'' guéño ______',
       '["ni̱ke̱e̱", "Tsíngua̱'' guéño ni̱ke̱e̱", "nìkèè", "Tsínguà'' guéño nìkèè"]',
       null,
       'neza',
       'ni̱ke̱e̱ = fue',
       20, 'medium',
       'Fue muy lejos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ñú''ún ______ xa̱bo̱',
       '["júwa̱''", "Ñú''ún júwa̱'' xa̱bo̱", "júwà''", "Ñú''ún júwà'' xàbò"]',
       null,
       'tonatiuh',
       'júwa̱'' = viven',
       20, 'medium',
       'Allá viven las personas'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 5;

-- nivel 3 · unidad 6: preguntas útiles
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dinero',
       '["Mbúkha̱a̱"]',
       '["Mbúkha̱a̱", "Araxnú'' rí máján", "Tsíyo̱o̱", "Ikhi̱in"]',
       'xochitl',
       'Mbúkha̱a̱ significa dinero',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hace falta, se necesita',
       '["Nda''yóo"]',
       '["Nguáná gídxá'' mbu̱jú rá", "Á gúkuíín'' xóó", "Nda''yóo", "Mbúkha̱a̱"]',
       'aquetzalli',
       'Nda''yóo significa hace falta, se necesita',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No sé',
       '["Tsíyo̱o̱"]',
       '["Tsiánguá", "Xuajen", "Tsíyo̱o̱", "Mbúkha̱a̱"]',
       'yohualli',
       'Tsíyo̱o̱ significa no sé',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quién sabe',
       '["Tsiánguá"]',
       '["Tsiánguá", "Xaná", "Nda''yóo", "Náá xtaa rá"]',
       'citlali',
       'Tsiánguá significa quién sabe',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Araxnú'' rí ______',
       '["máján", "Araxnú'' rí máján"]',
       null,
       'coltzin',
       'máján = es bueno',
       20, 'medium',
       'Dame lo que es bueno'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nguáná gídxá'' ______ rá',
       '["mbu̱jú", "Nguáná gídxá'' mbu̱jú rá", "mbùjú", "Nguáná gídxá'' mbùjú rá"]',
       null,
       'neza',
       'mbu̱jú = otra vez',
       20, 'medium',
       '¿cuándo vendrás otra vez?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 3 and u.unit_num = 6;

-- nivel 4 · unidad 1: hoy, ayer y mañana
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hoy, ahora',
       '["Xúge̱''"]',
       '["A̱jma̱ guma", "Xúge̱''", "Táta̱ ni̱''kha̱ ri̱xi̱í", "Ri̱xi̱í"]',
       'tonatiuh',
       'Xúge̱'' significa hoy, ahora',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ayer',
       '["Ri̱xi̱í"]',
       '["Jáma̱", "Ri̱xi̱í", "Táta̱ ni̱''kha̱ ri̱xi̱í", "Ikháa̱-n''la''"]',
       'xochitl',
       'Ri̱xi̱í significa ayer',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Después',
       '["Nda̱wa̱á"]',
       '["Nda̱wa̱á", "Xúge̱''", "Ri̱xi̱í", "A̱jma̱"]',
       'aquetzalli',
       'Nda̱wa̱á significa después',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pronto',
       '["Wapha"]',
       '["Ada̱ tsíge̱'' na''negajma̱a̱", "Nda̱wa̱á", "Wapha", "Xúge̱''"]',
       'yohualli',
       'Wapha significa pronto',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Táta̱ ni̱''kha̱ ______',
       '["ri̱xi̱í", "Táta̱ ni̱''kha̱ ri̱xi̱í", "rìxìí", "Tátà nì''khà rìxìí"]',
       null,
       'citlali',
       'ri̱xi̱í = ayer',
       20, 'medium',
       'El señor vino ayer'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ri̱xi̱í nika ______',
       '["gáñajon", "Ri̱xi̱í nika gáñajon", "Rìxìí nika gáñajon"]',
       null,
       'coltzin',
       'gáñajon = a trabajar',
       20, 'medium',
       'Ayer fui a trabajar'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 1;

-- nivel 4 · unidad 2: la naturaleza
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Sol',
       '["A̱kha̱''"]',
       '["Ru''wa", "Nguátha̱", "A̱kha̱''", "Na̱xnú ru''wa"]',
       'neza',
       'A̱kha̱'' significa sol',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Luna',
       '["Go̱n''"]',
       '["Mba̱a̱ guéño gu''wá", "Iya", "Na̱xnú ru''wa", "Go̱n''"]',
       'tonatiuh',
       'Go̱n'' significa luna',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cielo',
       '["Mikhu"]',
       '["Mikhu", "Go̱n''", "Mijnagu̱wa̱''", "A̱kha̱''"]',
       'xochitl',
       'Mikhu significa cielo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Arcoíris',
       '["To̱ka̱ya̱''"]',
       '["Mikhu", "To̱ka̱ya̱''", "A''diáa''", "A̱kha̱''"]',
       'aquetzalli',
       'To̱ka̱ya̱'' significa arcoíris',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Na̱xnú ______',
       '["ru''wa", "Na̱xnú ru''wa", "Nàxnú ru''wa"]',
       null,
       'yohualli',
       'ru''wa = lluvia',
       20, 'medium',
       'Está lloviendo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Naríya̱ ______',
       '["a̱kha̱''", "Naríya̱ a̱kha̱''", "àkhà''", "Naríyà àkhà''"]',
       null,
       'citlali',
       'a̱kha̱'' = sol',
       20, 'medium',
       'Hace sol'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 2;

-- nivel 4 · unidad 3: lo que hago
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Como (yo)',
       '["Nakho"]',
       '["Nakho", "Nagú", "Na̱tha̱n", "Najrámu̱''"]',
       'coltzin',
       'Nakho: na- (ahora) + -kho (comer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duermo',
       '["Nagú"]',
       '["Nagú", "Na̱ne̱", "Á gúkuíín'' xóó", "Tsetse"]',
       'neza',
       'Nagú significa duermo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hago',
       '["Na̱ne̱"]',
       '["Na̱ne̱", "Na̱tha̱n", "Nakho", "Me̱''pha̱a̱"]',
       'tonatiuh',
       'Na̱ne̱ significa hago',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hablo',
       '["Na̱tha̱n"]',
       '["Na̱tha̱n", "Na̱ne̱", "Nakho", "Ni̱ke̱e̱ júba̱á"]',
       'xochitl',
       'Na̱tha̱n significa hablo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Naka ______',
       '["tsetse", "Naka tsetse"]',
       null,
       'aquetzalli',
       'tsetse = cada día',
       20, 'medium',
       'Voy diariamente'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tsetse ______',
       '["ika", "Tsetse ika"]',
       null,
       'yohualli',
       'ika = voy (no va al inicio de la frase)',
       20, 'medium',
       'Diariamente voy'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 3;

-- nivel 4 · unidad 4: lo que pasó
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hice',
       '["Ni̱ne̱"]',
       '["Nikui''tsi̱i̱má''", "Ni̱ne̱", "Ayu", "Nigú"]',
       'citlali',
       'Ni̱ne̱: ni- (pasado) + ne̱ (hacer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hablé',
       '["Ni̱tha̱n"]',
       '["Ikhi̱in nigóo̱", "Mijnagu̱wa̱''", "Nikui''tsi̱i̱má''", "Ni̱tha̱n"]',
       'coltzin',
       'Ni̱tha̱n: ni- (pasado) + tha̱n (hablar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dormí',
       '["Nigú"]',
       '["Ni̱ne̱", "Tá''thée̱n", "Mañuu", "Nigú"]',
       'neza',
       'Nigú significa dormí',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No habló',
       '["Tá''thée̱n"]',
       '["Wakha̱'' ló''", "Ni̱ne̱", "Ni̱tha̱n", "Tá''thée̱n"]',
       'tonatiuh',
       'Tá''thée̱n: tá- (no (pasado)) + ''thée̱n (habló)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ikhaa̱ ______',
       '["ni̱ke̱e̱", "Ikhaa̱ ni̱ke̱e̱", "nìkèè", "Ikhaà nìkèè"]',
       null,
       'xochitl',
       'ni̱ke̱e̱ = se fue',
       20, 'medium',
       'Él/ella se fue'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ikhi̱in ______',
       '["nigóo̱", "Ikhi̱in nigóo̱", "nigóò", "Ikhìin nigóò"]',
       null,
       'aquetzalli',
       'nigóo̱ = se fueron',
       20, 'medium',
       'Ellos se fueron'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 4;

-- nivel 4 · unidad 5: ahora y después
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Haré',
       '["Ma̱ne̱"]',
       '["Ma̱tha̱n", "Ma̱ne̱", "Á nikui''tsi̱i̱má'' rá", "Mikhu"]',
       'yohualli',
       'Ma̱ne̱: ma- (futuro) + ne̱ (hacer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hablaré',
       '["Ma̱tha̱n"]',
       '["Á nikui''tsi̱i̱má'' rá", "Skuni", "Ma̱''gálo̱''", "Ma̱tha̱n"]',
       'citlali',
       'Ma̱tha̱n: ma- (futuro) + tha̱n (hablar)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Iré',
       '["Ma̱''gálo̱''"]',
       '["Á nikui''tsi̱i̱má'' rá", "Ru''wa", "Ma̱''gálo̱''", "Nakui''tsi̱i̱má''"]',
       'coltzin',
       'Ma̱''gálo̱'' significa iré',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No iré',
       '["Ma̱xá''gá"]',
       '["Ikhaa̱ na''khui̱i̱ guma", "Ma̱xá''gá", "Á nikui''tsi̱i̱má'' rá", "Ído̱ gá''gá, mi̱dxa̱''"]',
       'neza',
       'Ma̱xá''gá: ma̱xá- (no (futuro)) + ''gá (iré)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Á ______ rá',
       '["nikui''tsi̱i̱má''", "Á nikui''tsi̱i̱má'' rá", "nikui''tsììmá''", "Á nikui''tsììmá'' rá"]',
       null,
       'tonatiuh',
       'nikui''tsi̱i̱má'' = ya comió',
       20, 'medium',
       '¿ya comió?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ído̱ gá''gá, ______',
       '["mi̱dxa̱''", "Ído̱ gá''gá, mi̱dxa̱''", "mìdxà''", "Ídò gá''gá, mìdxà''"]',
       null,
       'xochitl',
       'mi̱dxa̱'' = vendrás',
       20, 'medium',
       'Cuando vaya yo, vendrás tú'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 5;

-- nivel 4 · unidad 6: repaso del tiempo
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Noche',
       '["Mbro''on"]',
       '["Táta̱ gída̱'' aúun gu''wá", "Mbro''on", "Rí xóó mi''cha̱ mangaa", "Mbayo̱''"]',
       'aquetzalli',
       'Mbro''on significa noche',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nunca',
       '["Nimi''tsú"]',
       '["Xóó", "Mbé-gu", "Nimi''tsú", "Ri̱xi̱í nika gáñajon"]',
       'yohualli',
       'Nimi''tsú significa nunca',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Al rato',
       '["Mbé-gu"]',
       '["Mbro''on", "Mikhu", "Nimi''tsú", "Mbé-gu"]',
       'citlali',
       'Mbé-gu significa al rato',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Todavía',
       '["Xóó"]',
       '["Xóó", "Ikhi̱in na''phi̱i̱ guma", "Rí xóó mi''cha̱ mangaa", "Mbayo̱''"]',
       'coltzin',
       'Xóó significa todavía',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Xóó natiajon rí ______',
       '["mbro''on", "Xóó natiajon rí mbro''on"]',
       null,
       'neza',
       'mbro''on = noche',
       20, 'medium',
       'Todavía trabajas de noche'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Rí xóó mi''cha̱ ______',
       '["mangaa", "Rí xóó mi''cha̱ mangaa", "Rí xóó mi''chà mangaa"]',
       null,
       'tonatiuh',
       'mangaa = también',
       20, 'medium',
       'También por la mañana'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 4 and u.unit_num = 6;

-- nivel 5 · unidad 1: la comida
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tortilla',
       '["Guma"]',
       '["Ixí", "Ikhaa̱ na''khui̱i̱ guma", "Guma", "Yaja"]',
       'xochitl',
       'Guma significa tortilla',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Frijol',
       '["Yaja"]',
       '["Yaja", "Ikháa̱-n''ló'' mo̱''gua̱ló'' A̱''pha̱á", "Duun", "Atsolá guma"]',
       'aquetzalli',
       'Yaja significa frijol',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Chile',
       '["Duun"]',
       '["Máján nakue''tso a̱ga", "Duun", "Á ma̱goo rá", "Yaja"]',
       'yohualli',
       'Duun significa chile',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Carne',
       '["Xuwi"]',
       '["Gúwan", "Xuwi", "Máján nakue''tso a̱ga", "Naka̱ xuáá ru̱dú'' ga̱jma̱á anu̱''"]',
       'citlali',
       'Xuwi significa carne',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Atsolá ______',
       '["guma", "Atsolá guma"]',
       null,
       'coltzin',
       'guma = tortilla',
       20, 'medium',
       'Procura comer tortillas'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Máján ______ a̱ga',
       '["nakue''tso", "Máján nakue''tso a̱ga", "Máján nakue''tso àga"]',
       null,
       'neza',
       'nakue''tso = come',
       20, 'medium',
       'El marrano come bien'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 1;

-- nivel 5 · unidad 2: frutas y plantas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Plátano',
       '["Ndxá-ma"]',
       '["Ndxá-ma", "Ikháa̱-n''ló''", "Mba''a ixe̱", "Tsu̱du̱u̱ iná ríga̱ yáá"]',
       'tonatiuh',
       'Ndxá-ma significa plátano',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Zapote',
       '["Rága"]',
       '["Láxa̱", "Rága", "Tsíngua̱''", "Ixe̱"]',
       'xochitl',
       'Rága significa zapote',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Aguacate',
       '["Xndúdiin"]',
       '["Tsu̱du̱u̱ iná ríga̱ yáá", "Re̱''e̱", "Xndúdiin", "Náá xtaa rá"]',
       'aquetzalli',
       'Xndúdiin significa aguacate',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Flor',
       '["Re̱''e̱"]',
       '["Rága", "Máján", "Láxa̱", "Re̱''e̱"]',
       'yohualli',
       'Re̱''e̱ significa flor',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mba''a ______',
       '["ixe̱", "Mba''a ixe̱", "ixè", "Mba''a ixè"]',
       null,
       'citlali',
       'ixe̱ = árbol',
       20, 'medium',
       'Muchos árboles'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tsu̱du̱u̱ ______ ríga̱ yáá',
       '["iná", "Tsu̱du̱u̱ iná ríga̱ yáá", "Tsùdùù iná rígà yáá"]',
       null,
       'coltzin',
       'iná = hoja',
       20, 'medium',
       'Hay miel detrás de la hoja'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 2;

-- nivel 5 · unidad 3: en la cocina
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Olla',
       '["Daan"]',
       '["To̱ka̱ya̱''", "Daan", "Tse̱no̱", "Agu"]',
       'neza',
       'Daan significa olla',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comal',
       '["Ifi̱í"]',
       '["Ifi̱í", "Re̱''e̱", "Daan", "Madíí"]',
       'tonatiuh',
       'Ifi̱í significa comal',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Metate',
       '["Tse̱no̱"]',
       '["Tse̱no̱", "Agu", "Phú najáñuu xíñu", "Ifi̱í"]',
       'xochitl',
       'Tse̱no̱ significa metate',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Plato',
       '["Xúba̱"]',
       '["Xúba̱", "Júba̱", "Nigo̱'' guma", "Tse̱no̱"]',
       'aquetzalli',
       'Xúba̱ significa plato',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ guma',
       '["Nigo̱''", "Nigo̱'' guma", "Nigò''", "Nigò'' guma"]',
       null,
       'yohualli',
       'nigo̱'' = se asó',
       20, 'medium',
       'Se asó la tortilla'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Witsu guma ______',
       '["laka", "Witsu guma laka"]',
       null,
       'citlali',
       'laka = pequeños',
       20, 'medium',
       'Cinco tortillas chicas'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 3;

-- nivel 5 · unidad 4: acciones del día
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Corre',
       '["Nagáyuu"]',
       '["Mbáa", "Nagáyuu", "Tsíge̱'' na''negajma̱a̱", "Phú nagáyuu ada̱"]',
       'coltzin',
       'Nagáyuu significa corre',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Juega',
       '["Na̱''tsí-n"]',
       '["Tsíge̱'' na''negajma̱a̱", "Na''negajma̱a̱", "Gu̱wa̱''", "Na̱''tsí-n"]',
       'neza',
       'Na̱''tsí-n significa juega',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duerme',
       '["Na''gui̱i̱"]',
       '["Xíñu", "Na''gui̱i̱", "Phú nagáyuu ada̱", "Na̱''tsí-n"]',
       'tonatiuh',
       'Na''gui̱i̱ significa duerme',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bebe',
       '["Na''ña̱a̱"]',
       '["Nagáyuu", "Na''ña̱a̱", "Maxa", "Tsíge̱'' na''negajma̱a̱"]',
       'xochitl',
       'Na''ña̱a̱ significa bebe',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Phú ______ ada̱',
       '["nagáyuu", "Phú nagáyuu ada̱", "Phú nagáyuu adà"]',
       null,
       'aquetzalli',
       'nagáyuu = corre',
       20, 'medium',
       'El niño corre mucho'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ na''negajma̱a̱',
       '["Tsíge̱''", "Tsíge̱'' na''negajma̱a̱", "Tsígè''", "Tsígè'' na''negajmàà"]',
       null,
       'yohualli',
       'tsíge̱'' = este (persona)',
       20, 'medium',
       'Este está estudiando'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 4;

-- nivel 5 · unidad 5: trabajos de la casa
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabajo',
       '["Ñajon"]',
       '["I̱mba̱ xaxtu", "Phú nagáyuu ada̱", "Xaxtu", "Ñajon"]',
       'citlali',
       'Ñajon significa trabajo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Milpa',
       '["Xaxtu"]',
       '["Ni''xmíi̱ xtíin", "Watsaa''", "Xaxtu", "Tsetse naka ra̱ña̱úún xidi̱''"]',
       'coltzin',
       'Xaxtu significa milpa',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tela, ropa',
       '["Xtíin"]',
       '["Xtíin", "Na''ni̱i̱ gu''wá", "Ni''xmíi̱ xtíin", "Tsu̱du̱u̱ iná ríga̱ yáá"]',
       'neza',
       'Xtíin significa tela, ropa',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Otra milpa',
       '["I̱mba̱ xaxtu"]',
       '["Tsetse naka ra̱ña̱úún xidi̱''", "I̱mba̱ xaxtu", "Xaxtu", "Xi̱''ñú"]',
       'tonatiuh',
       'I̱mba̱ xaxtu: i̱mba̱ (otro) + xaxtu (milpa)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ni''xmíi̱ ______',
       '["xtíin", "Ni''xmíi̱ xtíin", "Ni''xmíì xtíin"]',
       null,
       'xochitl',
       'xtíin = tela',
       20, 'medium',
       'Cosió la tela'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ gu''wá',
       '["Na''ni̱i̱", "Na''ni̱i̱ gu''wá", "Na''nìì", "Na''nìì gu''wá"]',
       null,
       'aquetzalli',
       'na''ni̱i̱ = edifica',
       20, 'medium',
       'Edifica la casa'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 5;

-- nivel 5 · unidad 6: caliente y frío
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Caliente',
       '["Mika"]',
       '["Mixoo", "Ndíne mbi''yaa'' ró''", "Na''ne ngúwán", "Mika"]',
       'yohualli',
       'Mika significa caliente',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Frío',
       '["Ngúwán"]',
       '["Ngúwán", "Mijnagu̱wa̱''", "Xti''thi", "Phú xti''thi ra̱xa̱"]',
       'citlali',
       'Ngúwán significa frío',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Seco',
       '["Mixoo"]',
       '["Na''ne mika", "Mixoo", "Ifi̱í", "Mika"]',
       'coltzin',
       'Mixoo significa seco',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mojado',
       '["Xti''thi"]',
       '["Maphú mika xúge̱''", "Xti''thi", "Mixoo", "Mbáa táta̱ na''thúun dxíyo̱o̱"]',
       'neza',
       'Xti''thi significa mojado',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Na''ne ______',
       '["ngúwán", "Na''ne ngúwán"]',
       null,
       'tonatiuh',
       'ngúwán = frío',
       20, 'medium',
       'Hace frío'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Phú xti''thi ______',
       '["ra̱xa̱", "Phú xti''thi ra̱xa̱", "ràxà", "Phú xti''thi ràxà"]',
       null,
       'xochitl',
       'ra̱xa̱ = zacate',
       20, 'medium',
       'El zacate está muy mojado'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 5 and u.unit_num = 6;

-- nivel 6 · unidad 1: animales del monte
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tigre',
       '["Indi̱í''"]',
       '["Ño̱''o̱n", "Xu̱kú", "Indi̱í''", "I̱mba̱ xaxtu"]',
       'aquetzalli',
       'Indi̱í'' significa tigre',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Venado',
       '["A̱ŋa̱''"]',
       '["A̱ŋa̱''", "Ndi''yoo xtuájen'' rí na̱''kha̱ i̱ña̱''", "Táta̱ gída̱'' aúun gu''wá", "Xtuájen"]',
       'yohualli',
       'A̱ŋa̱'' significa venado',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Conejo',
       '["Xtuájen"]',
       '["A̱ŋa̱''", "Ño̱''o̱n", "Xtuájen", "I̱ji̱n''"]',
       'citlali',
       'Xtuájen significa conejo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pájaro',
       '["Ño̱''o̱n"]',
       '["Timbáa xu̱kú i̱''kha̱", "Xndútsí", "Ño̱''o̱n", "Xtuájen"]',
       'coltzin',
       'Ño̱''o̱n significa pájaro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Timbáa ______ i̱''kha̱',
       '["xu̱kú", "Timbáa xu̱kú i̱''kha̱", "xùkú", "Timbáa xùkú ì''khà"]',
       null,
       'neza',
       'xu̱kú = animal',
       20, 'medium',
       'El primer animal viene'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ndi''yoo xtuájen'' rí na̱''kha̱ ______',
       '["i̱ña̱''", "Ndi''yoo xtuájen'' rí na̱''kha̱ i̱ña̱''", "ìñà''", "Ndi''yoo xtuájen'' rí nà''khà ìñà''"]',
       null,
       'tonatiuh',
       'i̱ña̱'' = coyote',
       20, 'medium',
       'El conejo vio que venía el coyote'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 1;

-- nivel 6 · unidad 2: animales de la casa
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Perro',
       '["Xu̱wán"]',
       '["Nagú", "Xtíla̱", "Xu̱wán", "Gú''daa mbáa xu̱wán"]',
       'xochitl',
       'Xu̱wán significa perro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Gato',
       '["Míxtu̱un"]',
       '["Xtíla̱", "Ma̱tha̱n", "Juwiin xu̱kú", "Míxtu̱un"]',
       'aquetzalli',
       'Míxtu̱un significa gato',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pollo',
       '["Xtíla̱"]',
       '["Gú''daa mbáa xu̱wán", "Na''gui̱i̱", "Xtíla̱", "Mbáxte̱"]',
       'yohualli',
       'Xtíla̱ significa pollo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Gallina',
       '["Mbáxte̱"]',
       '["Naka tsetse", "Xtíle̱''", "Mbáxte̱", "Juwiin xu̱kú"]',
       'citlali',
       'Mbáxte̱ significa gallina',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ xu̱kú',
       '["Juwiin", "Juwiin xu̱kú", "Juwiin xùkú"]',
       null,
       'coltzin',
       'juwiin = siete (seres vivos)',
       20, 'medium',
       'Siete animales'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Gú''daa mbáa ______',
       '["xu̱wán", "Gú''daa mbáa xu̱wán", "xùwán", "Gú''daa mbáa xùwán"]',
       null,
       'neza',
       'xu̱wán = perro',
       20, 'medium',
       'Tengo un perro'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 2;

-- nivel 6 · unidad 3: el cuerpo
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cabeza',
       '["Ede̱"]',
       '["Na̱khú''", "Mijnagu̱wa̱''", "Ede̱", "Inu"]',
       'tonatiuh',
       'Ede̱ significa cabeza',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ojo',
       '["Idu"]',
       '["Ede̱", "Idu", "Inu", "Ri̱xi̱í nika gáñajon"]',
       'xochitl',
       'Idu significa ojo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nariz',
       '["Rakhá"]',
       '["Rakhá", "Na''kho idxu̱''", "Xáne", "Raun"]',
       'aquetzalli',
       'Rakhá significa nariz',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mano',
       '["Ñaún"]',
       '["Ñaún", "Iñu", "Mijngi", "Mi''xá inuu xkuíya̱"]',
       'yohualli',
       'Ñaún significa mano',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Na''kho ______',
       '["idxu̱''", "Na''kho idxu̱''", "idxù''", "Na''kho idxù''"]',
       null,
       'citlali',
       'idxu̱'' = mi cabeza',
       20, 'medium',
       'Me duele la cabeza'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Mi''xá ______ xkuíya̱',
       '["inuu", "Mi''xá inuu xkuíya̱", "Mi''xá inuu xkuíyà"]',
       null,
       'coltzin',
       'inuu = su cara (la punta)',
       20, 'medium',
       'La punta de la vara es blanca'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 3;

-- nivel 6 · unidad 4: lo que quiero y lo que tengo
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero',
       '["Nando''"]',
       '["Nigo̱'' guma", "Nando''", "Tsíyo''", "Nando'' gá''gá"]',
       'neza',
       'Nando'' significa quiero',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quieres',
       '["Nandaa''"]',
       '["Ño̱''o̱n", "Nandaa''", "Á nandaa'' gídxú'' dxe̱''", "Tsíyo''"]',
       'tonatiuh',
       'Nandaa'' significa quieres',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'No quiero',
       '["Tsíyo''"]',
       '["Ñajon", "Nandaa''", "Nando''", "Tsíyo''"]',
       'xochitl',
       'Tsíyo'' significa no quiero',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tiene (ser vivo)',
       '["Gí''doo"]',
       '["Gí''doo", "Tsíngua̱''", "Nando''", "Á nandaa'' gídxú'' dxe̱''"]',
       'aquetzalli',
       'Gí''doo significa tiene (ser vivo)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nando'' ______',
       '["gá''gá", "Nando'' gá''gá"]',
       null,
       'yohualli',
       'gá''gá = que vaya yo',
       20, 'medium',
       'Quiero ir'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Á ______ gídxú'' dxe̱''',
       '["nandaa''", "Á nandaa'' gídxú'' dxe̱''", "Á nandaa'' gídxú'' dxè''"]',
       null,
       'citlali',
       'nandaa'' = quieres',
       20, 'medium',
       '¿quieres ir?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 4;

-- nivel 6 · unidad 5: expresiones
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bueno pues',
       '["Rámá"]',
       '["Phú máján ni''thée̱n", "Phú", "Á ma̱goo rá", "Rámá"]',
       'coltzin',
       'Rámá significa bueno pues',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¡qué bueno!; ¡lástima!',
       '["Ndíméjon"]',
       '["Ndíméjon", "Ayu ñú''ún mé''", "Phú", "Ge̱jio"]',
       'neza',
       'Ndíméjon significa ¡qué bueno!; ¡lástima!',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Así',
       '["Xkua''nii"]',
       '["Xíñu", "Máxí", "Maphú", "Xkua''nii"]',
       'tonatiuh',
       'Xkua''nii significa así',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'A lo mejor',
       '["Máxí"]',
       '["Maphú", "Xkua''nii", "Máxí", "To̱ka̱ya̱''"]',
       'xochitl',
       'Máxí significa a lo mejor',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Phú máján ______',
       '["ni''thée̱n", "Phú máján ni''thée̱n", "ni''théèn", "Phú máján ni''théèn"]',
       null,
       'aquetzalli',
       'ni''thée̱n = habló',
       20, 'medium',
       'Habló muy bien'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ayu ______ mé''',
       '["ñú''ún", "Ayu ñú''ún mé''"]',
       null,
       'yohualli',
       'ñú''ún = allá',
       20, 'medium',
       'Dicen que vayas allá'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 5;

-- nivel 6 · unidad 6: conversación final
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pues tú sí trabajas mucho',
       '["Maphú natiajon ján jno̱''"]',
       '["Xndútsí", "Maphú natiajon ján jno̱''", "Á wapha nidxa̱a'' rá", "Á ni̱ke̱e̱ go''óo̱ rá"]',
       'citlali',
       'Maphú natiajon ján jno̱'': maphú (mucho) + natiajon (trabajas) + ján (tú) + jno̱'' ((lo afirma))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿regresaste temprano?',
       '["Á wapha nidxa̱a'' rá"]',
       '["Rága", "Maphú natiajon ján jno̱''", "Á wapha nidxa̱a'' rá", "Ndíne ni̱ma̱ñuu̱ rá"]',
       'coltzin',
       'Á wapha nidxa̱a'' rá: á (marca de pregunta) + wapha (pronto) + nidxa̱a'' (regresaste) + rá (cierra la pregunta)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿fue a su casa?',
       '["Á ni̱ke̱e̱ go''óo̱ rá"]',
       '["Náá", "Á wámba̱a̱''ma'' rá", "Á ni̱ke̱e̱ go''óo̱ rá", "Á wapha nidxa̱a'' rá"]',
       'neza',
       'Á ni̱ke̱e̱ go''óo̱ rá: á (marca de pregunta) + ni̱ke̱e̱ (fue) + go''óo̱ (su casa) + rá (cierra la pregunta)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿qué aprendió?',
       '["Ndíne ni̱ma̱ñuu̱ rá"]',
       '["Wakhiáa''", "Ndíne ni̱ma̱ñuu̱ rá", "Maphú natiajon ján jno̱''", "Á wámba̱a̱''ma'' rá"]',
       'tonatiuh',
       'Ndíne ni̱ma̱ñuu̱ rá: ndíne (qué) + ni̱ma̱ñuu̱ (aprendió) + rá (cierra la pregunta)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Maphú natiajon ján ______',
       '["jno̱''", "Maphú natiajon ján jno̱''", "jnò''", "Maphú natiajon ján jnò''"]',
       null,
       'xochitl',
       'jno̱'' = (lo afirma)',
       20, 'medium',
       'Pues tú sí trabajas mucho'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Á wapha ______ rá',
       '["nidxa̱a''", "Á wapha nidxa̱a'' rá", "nidxàa''", "Á wapha nidxàa'' rá"]',
       null,
       'aquetzalli',
       'nidxa̱a'' = regresaste',
       20, 'medium',
       '¿regresaste temprano?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'tcf' and l.level_num = 6 and u.unit_num = 6;

-- ─────────────────────────────────────────────
--  7. sistema de escritura (alfabeto de la norma INALI 2006, ejemplos del Programa SEP 2018)
-- ─────────────────────────────────────────────
insert into ct_writing_systems (language_id, system_type, system_name, description, characters, notes)
select id, 'alphabet', 'alfabeto me''phaa',
       'Norma de escritura de la lengua me''phaa (INALI 2006). Variante: tlapaneco central bajo (San Luis Acatlán, Malinaltepec, Iliatenco). Borrador de prueba, pendiente de validar con hablantes.',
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
        "example": "Ama"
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
        "example": "E''da"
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
        "example": "Idi"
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
        "example": "Bóo"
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
        "example": "Idu"
    },
    {
        "type": "longVowel",
        "letter": "aa",
        "pronunciation": "aa",
        "hint": "La a se alarga: aa",
        "syllables": {
            "a": "aa"
        },
        "example": "Mbaa"
    },
    {
        "type": "longVowel",
        "letter": "ee",
        "pronunciation": "ee",
        "hint": "La e se alarga: ee",
        "syllables": {
            "e": "ee"
        },
        "example": "Ñee"
    },
    {
        "type": "longVowel",
        "letter": "ii",
        "pronunciation": "ii",
        "hint": "La i se alarga: ii",
        "syllables": {
            "i": "ii"
        },
        "example": "Diin"
    },
    {
        "type": "longVowel",
        "letter": "oo",
        "pronunciation": "oo",
        "hint": "La o se alarga: oo",
        "syllables": {
            "o": "oo"
        },
        "example": "Yoo"
    },
    {
        "type": "longVowel",
        "letter": "uu",
        "pronunciation": "uu",
        "hint": "La u se alarga: uu",
        "syllables": {
            "u": "uu"
        },
        "example": "Ñuu"
    },
    {
        "type": "cutVowel",
        "letter": "a''",
        "pronunciation": "a + pausa",
        "syllables": {
            "a": "a''"
        },
        "example": "A''ma",
        "hint": "La a se corta de golpe, con una pausa breve en la garganta (saltillo)"
    },
    {
        "type": "cutVowel",
        "letter": "e''",
        "pronunciation": "e + pausa",
        "syllables": {
            "e": "e''"
        },
        "example": "E''ne",
        "hint": "La e se corta de golpe, con una pausa breve en la garganta (saltillo)"
    },
    {
        "type": "cutVowel",
        "letter": "i''",
        "pronunciation": "i + pausa",
        "syllables": {
            "i": "i''"
        },
        "example": "I''di",
        "hint": "La i se corta de golpe, con una pausa breve en la garganta (saltillo)"
    },
    {
        "type": "cutVowel",
        "letter": "o''",
        "pronunciation": "o + pausa",
        "syllables": {
            "o": "o''"
        },
        "example": "Ño̱''o̱n",
        "hint": "La o se corta de golpe, con una pausa breve en la garganta (saltillo)"
    },
    {
        "type": "cutVowel",
        "letter": "u''",
        "pronunciation": "u + pausa",
        "syllables": {
            "u": "u''"
        },
        "example": "Ru''wa",
        "hint": "La u se corta de golpe, con una pausa breve en la garganta (saltillo)"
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
        "example": "Bóo"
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
        "example": "Chíjlú"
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
        "example": "Ida"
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
        "example": "Dxáma",
        "hint": "d palatal, parecida a dy"
    },
    {
        "type": "consonant",
        "letter": "f",
        "pronunciation": "f",
        "syllables": {
            "a": "fa",
            "e": "fe",
            "i": "fi",
            "o": "fo",
            "u": "fu"
        },
        "example": "Frúmáá"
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
        "example": "Gagi"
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
        "example": "Jabóo",
        "hint": "j suave, como la de «jarro» dicha sin fuerza"
    },
    {
        "type": "consonant",
        "letter": "k",
        "pronunciation": "k",
        "syllables": {
            "a": "ka",
            "e": "ke",
            "i": "ki",
            "o": "ko",
            "u": "ku"
        },
        "example": "Kúkú"
    },
    {
        "type": "consonant",
        "letter": "kh",
        "pronunciation": "k + aire",
        "syllables": {
            "a": "kha",
            "e": "khe",
            "i": "khi",
            "o": "kho",
            "u": "khu"
        },
        "example": "Rikha",
        "hint": "k con un soplo de aire"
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
        "example": "Bíluu"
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
        "example": "Smáma"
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
        "example": "Ninu"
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
        "example": "Ñañuu"
    },
    {
        "type": "consonant",
        "letter": "ŋ",
        "pronunciation": "ng",
        "syllables": {
            "a": "ŋa",
            "e": "ŋe",
            "i": "ŋi",
            "o": "ŋo",
            "u": "ŋu"
        },
        "example": "A̱ŋa̱''",
        "hint": "como la n de «tengo»"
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
        "example": "Pusá"
    },
    {
        "type": "consonant",
        "letter": "ph",
        "pronunciation": "p + aire",
        "syllables": {
            "a": "pha",
            "e": "phe",
            "i": "phi",
            "o": "pho",
            "u": "phu"
        },
        "example": "Aphu",
        "hint": "p con un soplo de aire"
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
        "example": "Rima"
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
        "example": "Salé"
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
        "example": "Tima"
    },
    {
        "type": "consonant",
        "letter": "th",
        "pronunciation": "t + aire",
        "syllables": {
            "a": "tha",
            "e": "the",
            "i": "thi",
            "o": "tho",
            "u": "thu"
        },
        "example": "Itha",
        "hint": "t con un soplo de aire"
    },
    {
        "type": "consonant",
        "letter": "ts",
        "pronunciation": "ts",
        "syllables": {
            "a": "tsa",
            "e": "tse",
            "i": "tsi",
            "o": "tso",
            "u": "tsu"
        },
        "example": "Yatsu̱"
    },
    {
        "type": "consonant",
        "letter": "v",
        "pronunciation": "v",
        "syllables": {
            "a": "va",
            "e": "ve",
            "i": "vi",
            "o": "vo",
            "u": "vu"
        },
        "example": "Vání"
    },
    {
        "type": "consonant",
        "letter": "w",
        "pronunciation": "w",
        "syllables": {
            "a": "wa",
            "e": "we",
            "i": "wi",
            "o": "wo",
            "u": "wu"
        },
        "example": "Waba"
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
        "example": "Xaxa"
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
        "example": "Yáá"
    }
]',
       '["Tono alto con acento agudo (á), tono medio sin marca (a), tono bajo con rayita debajo (a̱): diin = caña, di̱in = guayaba", "Vocal doble = vocal larga: ñuu (mecate), yáá (miel)", "La n al final de la raíz hace nasal la vocal: xu̱wán (perro), tsuwan (espina)", "La comilla sola es el saltillo, un corte de la voz: a''ma (avispa), i''di (sangre)", "kh, ph, th llevan un soplo de aire: akho (cuatro), aphu (cuello), itha (olote)", "x suena como sh (xaxtu, milpa); dx es una d palatal (dxáma, muchacho)", "Si no puedes escribir la rayita, el curso acepta el acento grave: à = a̱"]'
from ct_languages where code = 'tcf';

insert into ct_writing_system_desc (writing_system_id, locale, system_name, description, notes, hints)
select w.id, x.locale, x.system_name, x.description, x.notes, x.hints
  from ct_writing_systems w
  join ct_languages l on l.id = w.language_id and l.code = 'tcf'
  cross join (values
       ('en', 'Me''phaa alphabet', 'Me''phaa writing standard (INALI 2006). Variant: Lower Central Tlapanec (San Luis Acatlán, Malinaltepec, Iliatenco). Test draft, pending validation with speakers.',
        '["High tone with an acute accent (á), mid tone unmarked (a), low tone with a line underneath (a̱): diin = cane, di̱in = guava", "Double vowel = long vowel: ñuu (rope), yáá (honey)", "An n at the end of the root makes the vowel nasal: xu̱wán (dog), tsuwan (thorn)", "The single quote is the saltillo, a break in the voice: a''ma (wasp), i''di (blood)", "kh, ph, th carry a puff of air: akho (four), aphu (neck), itha (corncob)", "x sounds like sh (xaxtu, cornfield); dx is a palatal d (dxáma, young man)", "If you can''t type the line underneath, the course accepts the grave accent: à = a̱"]',
        '{"aa": "The a is longer: aa", "ee": "The e is longer: ee", "ii": "The i is longer: ii", "oo": "The o is longer: oo", "uu": "The u is longer: uu", "a''": "The a stops short, with a brief pause in the throat (saltillo)", "e''": "The e stops short, with a brief pause in the throat (saltillo)", "i''": "The i stops short, with a brief pause in the throat (saltillo)", "o''": "The o stops short, with a brief pause in the throat (saltillo)", "u''": "The u stops short, with a brief pause in the throat (saltillo)", "dx": "Palatal d, similar to dy", "j": "A soft h, like the Spanish j in «jarro» said lightly", "kh": "k with a puff of air", "ŋ": "Like the ng in «sing»", "ph": "p with a puff of air", "th": "t with a puff of air"}'),
       ('pt', 'alfabeto me''phaa', 'Norma de escrita da língua me''phaa (INALI 2006). Variante: tlapaneco central baixo (San Luis Acatlán, Malinaltepec, Iliatenco). Rascunho de teste, pendente de validação com falantes.',
        '["Tom alto com acento agudo (á), tom médio sem marca (a), tom baixo com um tracinho embaixo (a̱): diin = cana, di̱in = goiaba", "Vogal dupla = vogal longa: ñuu (corda), yáá (mel)", "O n no final da raiz deixa a vogal nasal: xu̱wán (cachorro), tsuwan (espinho)", "O apóstrofo sozinho é o saltillo, um corte da voz: a''ma (vespa), i''di (sangue)", "kh, ph, th levam um sopro de ar: akho (quatro), aphu (pescoço), itha (sabugo)", "x soa como sh (xaxtu, milharal); dx é um d palatal (dxáma, rapaz)", "Se você não conseguir escrever o tracinho, o curso aceita o acento grave: à = a̱"]',
        '{"aa": "O a se alonga: aa", "ee": "O e se alonga: ee", "ii": "O i se alonga: ii", "oo": "O o se alonga: oo", "uu": "O u se alonga: uu", "a''": "O a é cortado de repente, com uma pausa breve na garganta (saltillo)", "e''": "O e é cortado de repente, com uma pausa breve na garganta (saltillo)", "i''": "O i é cortado de repente, com uma pausa breve na garganta (saltillo)", "o''": "O o é cortado de repente, com uma pausa breve na garganta (saltillo)", "u''": "O u é cortado de repente, com uma pausa breve na garganta (saltillo)", "dx": "d palatal, parecido com dy", "j": "Um h aspirado suave, como o j espanhol de «jarro» dito sem força", "kh": "k com um sopro de ar", "ŋ": "Como o n de «tengo» em espanhol", "ph": "p com um sopro de ar", "th": "t com um sopro de ar"}')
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
    where la.code = 'tcf' and l.level_num = 1 and u.unit_num = 1
) u
where usr.username = 'tetecuhtli';

-- ─────────────────────────────────────────────
--  9. ta_user_stats — registro inicial para el usuario demo
-- ─────────────────────────────────────────────
insert into ta_user_stats (user_id, language_id, words_learned, lessons_done, perfect_less, days_studied, best_streak, total_mins)
select usr.id, la.id, 0, 0, 0, 0, 0, 0
from ta_users usr
cross join ct_languages la
where usr.username = 'tetecuhtli' and la.code = 'tcf';

commit;

-- ─────────────────────────────────────────────
--  verificación
--  esperado: ct_levels 6 · ct_units 36 · ct_vocabulary 294 · ct_exercises 216 · desglose 294 · status 1 (draft)
-- ─────────────────────────────────────────────
select 'ct_levels' as tabla, count(1) as registros from ct_levels where language_id = (select id from ct_languages where code = 'tcf')
union all
select 'ct_units', count(1) from ct_units where level_id in (select id from ct_levels where language_id = (select id from ct_languages where code = 'tcf'))
union all
select 'ct_vocabulary', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'tcf')
union all
select 'ct_exercises', count(1) from ct_exercises where unit_id in (select u.id from ct_units u join ct_levels l on u.level_id = l.id where l.language_id = (select id from ct_languages where code = 'tcf'))
union all
select 'desglose', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'tcf') and breakdown is not null
union all
select 'status', case when status = 'draft' then 1 else 0 end from ct_languages where code = 'tcf';
