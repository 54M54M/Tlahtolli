-- ============================================================
--  curso — totonaco de Papantla (top, tutunakú de la costa) · en pruebas (status = 'draft')
--  tlahtolcalli  [postgresql]
--
--  variante: totonaco de la costa (Papantla, El Tajín y la costa de Veracruz) · iso 639-3: top.
--    el catálogo del INALI (2008) reconoce siete variantes de totonaco; este curso es solo de la de la costa.
--  ejecutar después de 1.-esquema.sql y 2.-datos_generales.sql.
--
--  contenido (mismos niveles que los demás cursos):
--    6 niveles · 36 unidades · 288 palabras y frases (todas con desglose) · 216 ejercicios
--
--  tipología: aglutinante; la persona va pegada al verbo: k- (yo), ta- (ellos), -tit (ustedes), -w (nosotros).
--    el verbo solo es «él, ella»: skuja = trabaja. -lh = pasado, na- = futuro, ka- = mandato, ni- = negación.
--    dos «nosotros»: akín skujáw (todos) y akín kskujáw (sin el que escucha).
--    al contar se pone una partícula según lo que se cuenta: akg- (cosas), cha- (personas), tan- (animales).
--
--  ortografía: norma de escritura de la lengua tutunakú (INALI 2017), 23 letras
--    · vocales a e i o u; la norma escribe igual las vocales cortas, largas, glotalizadas y laringizadas
--    · kg = k pronunciada en la garganta (uvular); lh = l sorda, soplada; tl, ts, ch = un solo sonido
--    · x suena como sh; ' = corte de la voz, solo entre dos vocales (ju'ú, ta'amana)
--    · acento escrito en las palabras agudas y esdrújulas (sílaba fuerte), no en las graves
--    · en las respuestas escritas se acepta también la palabra sin acentos
--
--  fuentes (solo consulta; palabras y frases copiadas tal cual, sin armar frases nuevas):
--    · García Ramos, Crescencio. Diccionario totonaco-español / español-totonaco. Academia Veracruzana de las
--      Lenguas Indígenas. Variante de Papantla. palabras, frases de ejemplo, apéndice de gramática (pronombres,
--      presente, pasado, futuro, mandato) y números: todo el curso.
--      se pasó a la norma así: la q del diccionario se escribe kg (el propio diccionario da las dos formas:
--      saqaqa / sakgakga, lhaqat / lhakgat). se dejaron fuera las formas que el diccionario escribe con k'
--      o con ' al final de palabra (sk'uja, papa'), porque la norma no las escribe así.
--    · INALI 2017, Norma de escritura de la lengua tutunakú (totonaco): alfabeto, reglas de acento y del saltillo.
--
--  borrador para pruebas: curso armado a partir de investigación, sin hablantes. palabras, traducciones y
--  pronunciaciones deben validarse con hablantes de Papantla antes de publicar.
--
--  re-ejecutable: borra primero todo lo de 'top'.
-- ============================================================

begin;

-- ─────────────────────────────────────────────
--  0. limpieza (re-ejecución)
-- ─────────────────────────────────────────────
update ta_users set current_lang = null
 where current_lang = (select id from ct_languages where code = 'top');
delete from ta_user_stats
 where language_id = (select id from ct_languages where code = 'top');
delete from ta_study_days
 where language_id = (select id from ct_languages where code = 'top');
delete from ta_user_achievements where language_tag = 'top';
delete from ct_languages where code = 'top';   -- en cascada: niveles, unidades, vocabulario, ejercicios, progreso

-- ─────────────────────────────────────────────
--  1. idioma (en pruebas: solo se ve en el front de desarrollo)
-- ─────────────────────────────────────────────
insert into ct_languages (code, lang_name, native_name, color, flag, family, writing_system, status)
values ('top', 'Totonaco', 'Tutunakú', null, '🌸', 'totonac-tepehua', 'alphabet', 'draft');

insert into ct_language_desc (language_id, locale, name, description, variant)
select l.id, x.locale, x.name, x.description, x.variant
  from ct_languages l, (values
       ('es', null, 'Variante top de Papantla, Veracruz (totonaco de la costa), con la norma de escritura del INALI. Creado a partir de investigación, sin revisión de hablantes.', 'Papantla'),
       ('en', null, 'Variant top from Papantla, Veracruz (Coastal Totonac), with INALI''s writing standard. Built from research, without review by speakers.', 'Papantla'),
       ('pt', null, 'Variante top de Papantla, Veracruz (totonaco da costa), com a norma de escrita do INALI. Criado a partir de pesquisa, sem revisão de falantes.', 'Papantla')
       ) as x (locale, name, description, variant)
 where l.code = 'top'
on conflict (language_id, locale) do update
   set name = excluded.name, description = excluded.description, variant = excluded.variant;

-- ─────────────────────────────────────────────
--  2. niveles
-- ─────────────────────────────────────────────
insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 1, 'Saluda y preséntate', 'Tlen', null, 6, 'Ninguno - Nivel inicial', 1
from ct_languages where code = 'top';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 2, 'Descríbete y describe a tu familia', 'Kintakám, kintsé', null, 6, 'Completar Nivel 1', 0
from ct_languages where code = 'top';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 3, 'Pide y da información', '¿Tuku? ¿Tiku? ¿Niku?', null, 6, 'Completar Nivel 2', 0
from ct_languages where code = 'top';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 4, 'Habla en tiempos (ayer/hoy/mañana)', 'Kgotán, chi, chalí', null, 6, 'Completar Nivel 3', 0
from ct_languages where code = 'top';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 5, 'Describe un día normal', 'Chalí chalí', null, 6, 'Completar Nivel 4', 0
from ct_languages where code = 'top';

insert into ct_levels (language_id, level_num, title, title_native, color, total_units, unlock_req, is_free)
select id, 6, 'Describe y expresa preferencias', 'Lakgatí', null, 6, 'Completar Nivel 5', 0
from ct_languages where code = 'top';

-- ─────────────────────────────────────────────
--  3.1 unidades — nivel 1: saluda y preséntate
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Saludos', null,
       'Saludar y recibir a alguien en casa',
       'Tlen y kgalhén sirven para saludar a cualquier hora (buenos días, tardes o noches) y también para despedirse. Ka- al inicio del verbo da una orden o invitación: katanu (entra), katawila (siéntate).', 1, null
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Ir y venir', null,
       'Despedirse y decir que alguien viene o se va',
       'Chalí = mañana; stachalí = hasta mañana. Min = viene; alh = se fue. Ni- niega el verbo: ninikapít = no vayas.', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, '¿Quién eres?', null,
       'Decir tu nombre y preguntar quién es alguien',
       'Akit (yo), wix (tú), xla (él, ella) también dicen «soy», «eres», «es»: akit chixkú = yo soy hombre. Tiku = quién. Kiwanikán = me llamo.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Agradecer y responder', null,
       'Dar las gracias y decir sí o no',
       'Paxkatkatsini = gracias. Tlan = bien, bueno, sí. Ni- antes del verbo niega: nikkgaxmatli = no escuché. Nitú = nada.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Cómo me siento', null,
       'Decir qué te duele y cómo te sientes',
       'Sipán = duele. Kin- y kim- = mi: kinkuxmún (mi pecho), kimpán (mi panza). Ix- = su: ixpokgo (su estómago). -ma = está haciéndolo ahora: sipama = está doliendo.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Conversación básica', null,
       'Preguntar dónde vive alguien y a dónde va',
       'Niku = dónde. Kama = voy (a). Nak- = en, a, hacia: nakkachikín = al pueblo. Tutunakú es el nombre de la lengua y del pueblo totonaco.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1;

-- ─────────────────────────────────────────────
--  3.2 unidades — nivel 2: descríbete y describe a tu familia
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Pronombres', null,
       'Conocer los pronombres y decir quién trabaja',
       'Akín (nosotros), wixín (ustedes), xlakán (ellos). El verbo cambia con la persona: k- = yo; ta- = ellos. Hay dos «nosotros»: akín skujáw incluye a todos; akín kskujáw deja fuera a quien escucha.', 0, 'Completar Nivel 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'La familia', null,
       'Nombrar a los padres, a los hijos y a la esposa',
       'Kin- = mi: kintsé (mi madre). Nana es la forma de cariño para la madre. -nán marca plural en algunas palabras: kam (hijo), kamanán (hijos).', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Hermanos, abuelos y tíos', null,
       'Nombrar a más miembros de la familia',
       'Kin- = mi: kintakám (mi hermano), kinkuku (mi tío). Ante vocal se escribe kin- y se une: kinapa (mi tía). Ama = va a: ama chikinán = va a construir casa.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Personas', null,
       'Nombrar a niños, jóvenes y adultos',
       'No se marca masculino ni femenino en la palabra: se dice chixkú (hombre) o puskát (mujer). Aktsú = chico: aktsú kgawasa = niño, aktsú tsumát = niña.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Cómo es', null,
       'Describir personas y cosas',
       'El adjetivo va antes del nombre: lhman tijya = camino largo. Para decir «es» se pone el adjetivo y la palabra: namá chiki sasti = esa casa está nueva.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Los colores', null,
       'Nombrar colores y usarlos con cosas',
       'El color va antes del nombre: smukuku kuxi = maíz amarillo. Muchos colores repiten una sílaba: sakgakga, smukuku, tsutsokgo.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2;

-- ─────────────────────────────────────────────
--  3.3 unidades — nivel 3: pide y da información
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Preguntas', null,
       'Preguntar qué, quién, dónde, cuándo y cuánto',
       'Tuku = qué; tiku = quién; niku = dónde; kxniku = cuándo; nikulá = cuánto, cómo. La palabra que pregunta va al inicio.', 0, 'Completar Nivel 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Números del 1 al 6', null,
       'Contar del uno al seis',
       'Los números llevan delante una partícula según lo que se cuenta; akg- es la más general (cosas enteras): akgtúm = uno. Kilhtamakú = día; kata = año.', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Números del 7 al 20', null,
       'Contar hasta veinte',
       'Se cuenta por veintenas: akgkáw = diez, akgpuxám = veinte. Del 11 al 19 se suma a diez: akgkawitu = 11.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Contar personas y cosas', null,
       'Usar la partícula correcta al contar',
       'Cha- cuenta personas (chatúm = una persona); tan- animales (tantúm); pa- objetos cilíndricos como ollas (patúy); pu- otros objetos (puntúm). Akgstúm = uno solo.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'En el mercado', null,
       'Comprar, vender y preguntar el precio',
       'Kama = voy a. Sta = vende; tamawá = compra; -lh = pasado: ktamawalh = compré (k- = yo). Nikulá = cuánto.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Pedir cosas', null,
       'Pedir algo y dar instrucciones',
       'Ka- da una orden: kaputsa = busca. Kimaxki = dame (ki- = a mí). Min- = tu: milhakgat (tu ropa), mimpuwilhta (tu puerta).', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3;

-- ─────────────────────────────────────────────
--  3.4 unidades — nivel 4: habla en tiempos (ayer/hoy/mañana)
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Hoy, mañana, ayer', null,
       'Decir cuándo pasa algo',
       'Chi = hoy, ahora; kgotán = ayer; chalí = mañana; tuxama = pasado mañana; tuxamatá = anteayer. -lh marca el pasado: milh = vino.', 0, 'Completar Nivel 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Lo que hago (presente)', null,
       'Decir lo que haces ahora',
       'El verbo solo es él o ella: chiwinán = habla. K- = yo: kchiwinán = yo hablo. Ta- = ellos: takgalhtawakgá = ellos estudian. -yáw = nosotros.', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Lo que hice (pasado)', null,
       'Decir lo que ya pasó',
       'El pasado termina en -lh: kwayalh = yo comí; kchiwinalh = yo hablé. Wakg = todos.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Lo que haré (futuro)', null,
       'Decir lo que vas a hacer',
       'Na- al inicio marca el futuro: nakwayán = comeré. También se usa ama (va a): xla ama skuja = él va a trabajar; kama = yo voy a.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'El tiempo (clima)', null,
       'Hablar de la lluvia, el sol y el viento',
       'Senán = llueve; snon = mucho; -nít = ya pasó y sigue: senanít = ha llovido. Akxni = cuando.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'Días, meses y años', null,
       'Nombrar el día, la noche, el mes y el año',
       'Chichiní es el sol y también el día; papá es la luna y el mes. Kata kata = cada año (se repite la palabra).', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4;

-- ─────────────────────────────────────────────
--  3.5 unidades — nivel 5: describe un día normal
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'La comida', null,
       'Nombrar alimentos y hablar de la comida',
       'Chaw = tortilla; kawáyanti = come (tú). Min- = tu: mintawá = tu comida. Kgama = sabroso.', 0, 'Completar Nivel 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'En la cocina', null,
       'Nombrar lo que se usa para cocinar',
       'Kgawit = nixtamal; xwati = metate; palhka = comal; tlamunk = olla. -ma = está haciéndolo: xtakganama = está echando tortilla.', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'La milpa y el trabajo', null,
       'Hablar del trabajo en el campo',
       'Katakuxtu = milpa; chan = siembra; skuja = trabaja. Kin- = mi: kintaskujut = mi trabajo.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'El cuerpo', null,
       'Nombrar partes del cuerpo',
       'Ix- = su: ixmakán (su mano). Kin- o ki- = mi: kilakán (mi cara). Sipán = duele.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'El agua y el baño', null,
       'Hablar de acarrear agua y bañarse',
       'Chuchut = agua; xkgatnán = acarrea agua; paxa = se baña. Nak = en: nak xakga = en el temascal.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'En el pueblo', null,
       'Hablar de lo que se hace en el pueblo',
       'Ju''ú = aquí; akxni = cuando; an = va. Nak- = a, en: nakkachikín = al pueblo. Ta- = ellos: ta''amana = van a.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5;

-- ─────────────────────────────────────────────
--  3.6 unidades — nivel 6: describe y expresa preferencias
-- ─────────────────────────────────────────────
insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 1, 'Animales de la casa', null,
       'Nombrar animales domésticos',
       'Ix- = su: ixchichí (su perro). -ma = está haciéndolo: mapinama = está poniendo (huevo).', 0, 'Completar Nivel 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 2, 'Animales del monte', null,
       'Nombrar animales silvestres',
       'Makgasa = antes; tanlhuwa = bastante (animales). Ta- = ellos: tatanumana = están (metidos).', 0, 'Completar Unidad 1'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 3, 'Lo que me gusta', null,
       'Decir lo que le gusta y lo que quiere alguien',
       'Lakgatí = le gusta; klakgatí = me gusta (k- = yo). Klakaskín = quiero. -putún = quiere hacer: kwayamputún = quiero comer.', 0, 'Completar Unidad 2'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 4, 'Los sabores', null,
       'Decir a qué sabe algo',
       'Snon = muy: snon sakgsi = muy dulce. Jaé, e = este, esta.', 0, 'Completar Unidad 3'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 5, 'Flores, frutas y árboles', null,
       'Nombrar plantas y frutas de la región',
       'Xanat es la flor y también la vainilla. Lhuwa = mucho. -ma = está haciéndolo: pakglhma = está floreando.', 0, 'Completar Unidad 4'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6;

insert into ct_units (level_id, unit_num, title, color, objective, grammar, is_free, unlock_req)
select l.id, 6, 'La naturaleza', null,
       'Nombrar el cielo, el cerro, el mar y el arroyo',
       'Amá = aquel, aquella. Akxni = cuando; tasí = se ve.', 0, 'Completar Unidad 5'
from ct_levels l join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6;

-- ─────────────────────────────────────────────
--  4. vocabulario (con desglose: pista al tocar una palabra subrayada)
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlen', 'buenos días, buenas tardes, buenas noches; adiós', 'tlen', null, 'tlen = saludo (a cualquier hora) o despedida' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kgalhén', 'buenos días, buenas tardes, buenas noches; adiós', 'kga-lhén', null, 'kgalhén = saludo (a cualquier hora) o despedida' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlen kumpali', 'buenos días, compadre', 'tlen kum-pa-li', null, 'tlen = saludo; kumpali = compadre' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Wila?', '¿estás?', 'wi-la', null, 'wila = estás (wi = está, se encuentra)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Katanu', 'entra (tú)', 'ka-ta-nu', null, 'ka- = mandato o invitación; tanu = entra' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Katawila', 'siéntate', 'ka-ta-wi-la', null, 'ka- = mandato o invitación; tawila = se sienta' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Katanu, katawila', 'entra, siéntate', 'ka-ta-nu ka-ta-wi-la', null, 'katanu = entra; katawila = siéntate' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Katalakatsuwi, katawila', 'acércate, siéntate', 'ka-ta-la-ka-tsu-wi ka-ta-wi-la', null, 'katalakatsuwi = acércate (lakatsú = cerca); katawila = siéntate' from ct_languages where code = 'top';

-- nivel 1 · unidad 2: ir y venir
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chalí', 'mañana (el día siguiente)', 'cha-lí', null, 'chalí = mañana' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Stachalí', 'hasta mañana', 'sta-cha-lí', null, 'sta- = hasta; chalí = mañana' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chalí chalí', 'día con día', 'cha-lí cha-lí', null, 'chalí chalí = mañana y mañana (cada día)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kaní', 'ven aquí', 'ka-ní', null, 'ka- = mandato; ní = aquí' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Puntsú puntsú min', 'cada rato viene', 'pun-tsú pun-tsú min', null, 'puntsú puntsú = cada rato; min = viene' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ninikapít, u katát', 'no vayas a otro lado, ven acá', 'ni-ni-ka-pít u ka-tát', null, 'ni- = no; nikapít = vayas; u = aquí; katát = ven acá' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wix kapít, katlawa litlán', 'vete tú, por favor', 'wish ka-pít ka-tla-wa li-tlán', null, 'wix = tú; kapít = vete; katlawa litlán = por favor' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kilachi chu tungán alh', 'vino y luego se fue', 'ki-la-chi chu tun-gán alh', null, 'kilachi = vino; chu = y; tungán = luego; alh = se fue' from ct_languages where code = 'top';

-- nivel 1 · unidad 3: ¿quién eres?
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit', 'yo (soy)', 'a-kit', null, 'akit = yo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wix', 'tú (eres)', 'wish', null, 'wix = tú, usted' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xla', 'él, ella (es)', 'shla', null, 'xla = él, ella' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Tiku wix?', '¿quién eres tú?', 'ti-ku wish', null, 'tiku = quién; wix = tú' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Tiku xla?', '¿quién es él, ella?', 'ti-ku shla', null, 'tiku = quién; xla = él, ella' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Nikulá wanikana?', '¿cómo te llamas?', 'ni-ku-lá wa-ni-ka-na', null, 'nikulá = cómo; wanikana = te llamas, te dicen' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit kiwanikán Juan', 'yo me llamo Juan', 'a-kit ki-wa-ni-kán juan', null, 'akit = yo; kiwanikán = me llamo (ki- = a mí; wanikán = le dicen); Juan = nombre de persona' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit chixkú', 'yo soy hombre', 'a-kit chish-kú', null, 'akit = yo (soy); chixkú = hombre' from ct_languages where code = 'top';

-- nivel 1 · unidad 4: agradecer y responder
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Paxkatkatsini', 'gracias', 'pash-kat-ka-tsi-ni', null, 'paxkatkatsini = gracias (paxkat-likatsí = agradece)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlan', 'bien, bueno; sí, está bien', 'tlan', null, 'tlan = bien, bueno' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Je, akgsanalh', 'sí, sanó', 'je akg-sa-nalh', null, 'je = sí; akgsanalh = sanó (akgsanán = sana, se alivia)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlan nawán', 'estará bien, mejorará', 'tlan na-wán', null, 'tlan = bien; na- = futuro; wán = se hace, será' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nitú', 'nada, no hay nada', 'ni-tú', null, 'nitú = nada' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chi nitú laj', 'ahora no pasa nada', 'chi ni-tú laj', null, 'chi = ahora; nitú = nada; laj = se da, pasa' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kana wan', 'dice la verdad', 'ka-na wan', null, 'kana = verdad; wan = dice' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ja, nikkgaxmatli tu wanti', '¿qué? no escuché lo que dijiste', 'ja nik-kgash-ma-tli tu wan-ti', null, 'ja = qué; ni- = no; kkgaxmatli = escuché (k- = yo; kgaxmata = oye); tu = lo que; wanti = dijiste' from ct_languages where code = 'top';

-- nivel 1 · unidad 5: cómo me siento
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sipán', 'duele', 'si-pán', null, 'sipán = duele' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sipama kimpán', 'me está doliendo la panza', 'si-pa-ma kim-pán', null, 'sipama = está doliendo; kim- = mi; pán = panza' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sipán ixpokgo', 'le duele el estómago', 'si-pán ish-po-kgo', null, 'sipán = duele; ix- = su; pokgo = estómago' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akatunu sipán kinkuxmún', 'a veces me duele el pecho', 'a-ka-tu-nu si-pán kin-kush-mún', null, 'akatunu = a veces; sipán = duele; kin- = mi; kuxmún = pecho' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit niklhkaaka', 'yo no tengo calor', 'a-kit niklh-kaa-ka', null, 'akit = yo; ni- = no; k- = yo; lhkaaka = tiene calor' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lakgaputsá', 'está triste', 'la-kga-pu-tsá', null, 'lakgaputsá = está triste' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jikwán', 'tiene miedo', 'jik-wán', null, 'jikwán = tiene miedo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lonkga', 'le da frío, tiene frío', 'lon-kga', null, 'lonkga = le da frío' from ct_languages where code = 'top';

-- nivel 1 · unidad 6: conversación básica
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Niku lapat?', '¿dónde vives?', 'ni-ku la-pat', null, 'niku = dónde; lapat = vives' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit klama lakatsú', 'yo vivo cerca', 'a-kit kla-ma la-ka-tsú', null, 'akit = yo; klama = vivo (k- = yo); lakatsú = cerca' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Niku pimpat?', '¿dónde vas?', 'ni-ku pim-pat', null, 'niku = dónde, a dónde; pimpat = vas' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kama paxialhnán nakkachikín', 'voy a pasear al pueblo', 'ka-ma pa-shialh-nán nak-ka-chi-kín', null, 'kama = voy a; paxialhnán = pasea; nak- = a, en; kachikín = pueblo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kachikín', 'pueblo, ciudad', 'ka-chi-kín', null, 'kachikín = pueblo, ciudad' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Makgat kama', 'voy lejos', 'ma-kgat ka-ma', null, 'makgat = lejos; kama = voy' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lichiwin', 'lengua, idioma', 'li-chi-win', null, 'lichiwin = lengua, idioma (chiwinán = habla)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tutunakú', 'totonaco (pueblo y lengua)', 'tu-tu-na-kú', null, 'tutunakú = totonaco' from ct_languages where code = 'top';

-- nivel 2 · unidad 1: pronombres
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akín', 'nosotros (somos)', 'a-kín', null, 'akín = nosotros' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wixín', 'ustedes (son)', 'wi-shín', null, 'wixín = ustedes' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xlakán', 'ellos, ellas (son)', 'shla-kán', null, 'xlakán = ellos, ellas' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit kskuja', 'yo trabajo', 'a-kit ksku-ja', null, 'akit = yo; k- = yo; skuja = trabaja' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xla skuja', 'él, ella trabaja', 'shla sku-ja', null, 'xla = él, ella; skuja = trabaja' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akín skujáw', 'nosotros trabajamos (todos)', 'a-kín sku-jáw', null, 'akín = nosotros; skuja = trabaja; -w = nosotros (incluye a quien escucha)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akín kskujáw', 'nosotros trabajamos (sin ti)', 'a-kín ksku-jáw', null, 'akín = nosotros; k- = sin el que escucha; skuja = trabaja; -w = nosotros' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xlakán taskuja', 'ellos, ellas trabajan', 'shla-kán tas-ku-ja', null, 'xlakán = ellos, ellas; ta- = ellos; skuja = trabaja' from ct_languages where code = 'top';

-- nivel 2 · unidad 2: la familia
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tse', 'madre', 'tse', null, 'tse = madre' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nana', 'madre (de cariño)', 'na-na', null, 'nana = madre (uso coloquial)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tikú', 'padre', 'ti-kú', null, 'tikú = padre' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kintsé xkgatma', 'mi madre está acarreando agua', 'kin-tsé shkgat-ma', null, 'kin- = mi; tse = madre; xkgatma = está acarreando agua' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kam', 'hijo, hija', 'kam', null, 'kam = hijo, hija' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kamanán', 'hijos', 'ka-ma-nán', null, 'kam = hijo; -anán = plural' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kinkamanankán snon takgamanán', 'nuestros hijos juegan mucho', 'kin-ka-ma-nan-kán snon ta-kga-ma-nán', null, 'kin- … -kán = nuestros; kamanán = hijos; snon = mucho; takgamanán = juegan (ta- = ellos)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kimpuskát', 'mi mujer, mi esposa', 'kim-pus-kát', null, 'kim- = mi; puskát = mujer' from ct_languages where code = 'top';

-- nivel 2 · unidad 3: hermanos, abuelos y tíos
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kintakám', 'mi hermano', 'kin-ta-kám', null, 'kin- = mi; takám = hermano' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tojó', 'hermano menor', 'to-jó', null, 'tojó = hermano menor' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Piipí', 'hermana mayor', 'pii-pí', null, 'piipí = hermana mayor' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tatita', 'abuelo', 'ta-ti-ta', null, 'tatita = abuelo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsiyuna', 'abuela', 'tsi-yu-na', null, 'tsiyuna = abuela' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Napa', 'tía', 'na-pa', null, 'napa = tía' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ju''ú wi kinapa', 'aquí vive (está) mi tía', 'ju''-ú wi ki-na-pa', null, 'ju''ú = aquí; wi = está, vive; kin- = mi; napa = tía' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kinkuku ama chikinán', 'mi tío va a construir casa', 'kin-ku-ku a-ma chi-ki-nán', null, 'kin- = mi; kuku = tío; ama = va a; chikinán = construye casa (chik = casa)' from ct_languages where code = 'top';

-- nivel 2 · unidad 4: personas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kgawasa', 'muchacho', 'kga-wa-sa', null, 'kgawasa = muchacho' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsumát', 'muchacha', 'tsu-mát', null, 'tsumát = muchacha' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Skgata', 'niño, criatura, bebé', 'skga-ta', null, 'skgata = niño, criatura, bebé' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kgoló', 'anciano, viejo', 'kgo-ló', null, 'kgoló = anciano' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chixkú', 'hombre', 'chish-kú', null, 'chixkú = hombre' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Puskát', 'mujer', 'pus-kát', null, 'puskát = mujer' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Aktsú kgawasa', 'niño', 'ak-tsú kga-wa-sa', null, 'aktsú = chico; kgawasa = muchacho' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Aktsú tsumát', 'niña', 'ak-tsú tsu-mát', null, 'aktsú = chica; tsumát = muchacha' from ct_languages where code = 'top';

-- nivel 2 · unidad 5: cómo es
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lan', 'bonito, hermoso', 'lan', null, 'lan = bonito' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lanka', 'grande', 'lan-ka', null, 'lanka = grande' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Aktsú', 'chico, pequeño, poco', 'ak-tsú', null, 'aktsú = chico' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lhman', 'largo', 'lhman', null, 'lhman = largo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sasti', 'nuevo', 'sas-ti', null, 'sasti = nuevo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lhman tijya', 'camino largo', 'lhman tij-ya', null, 'lhman = largo; tijya = camino' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Namá chiki sasti', 'esa casa está nueva', 'na-má chi-ki sas-ti', null, 'namá = esa; chiki = casa; sasti = nueva' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lanka xla kakilhtamakú', 'el mundo es grande', 'lan-ka shla ka-kilh-ta-ma-kú', null, 'lanka = grande; xla = es; kakilhtamakú = el mundo' from ct_languages where code = 'top';

-- nivel 2 · unidad 6: los colores
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sakgakga', 'blanco', 'sa-kga-kga', null, 'sakgakga = blanco' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsitsekge', 'negro', 'tsi-tse-kge', null, 'tsitsekge = negro' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsutsokgo', 'rojo', 'tsu-tso-kgo', null, 'tsutsokgo = rojo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Smukuku', 'amarillo', 'smu-ku-ku', null, 'smukuku = amarillo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtakni', 'verde', 'shtak-ni', null, 'xtakni = verde' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsutsokgo tiyat', 'tierra colorada', 'tsu-tso-kgo ti-yat', null, 'tsutsokgo = rojo; tiyat = tierra' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Smukuku kuxi', 'maíz amarillo', 'smu-ku-ku ku-shi', null, 'smukuku = amarillo; kuxi = maíz' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsitsekge puklhni', 'nube negra', 'tsi-tse-kge puklh-ni', null, 'tsitsekge = negro; puklhni = nube' from ct_languages where code = 'top';

-- nivel 3 · unidad 1: preguntas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Tuku?', '¿qué?, ¿qué cosa?', 'tu-ku', null, 'tuku = qué' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Tiku?', '¿quién?', 'ti-ku', null, 'tiku = quién' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Niku?', '¿dónde?, ¿a dónde?', 'ni-ku', null, 'niku = dónde' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Kxniku?', '¿cuándo?', 'kshni-ku', null, 'kxniku = cuándo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Nikulá?', '¿cuánto?, ¿cómo?', 'ni-ku-lá', null, 'nikulá = cuánto, cómo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Tiku milh chi?', '¿quién vino ahora?', 'ti-ku milh chi', null, 'tiku = quién; milh = vino (-lh = pasado); chi = ahora' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Kxniku milh?', '¿cuándo vino?', 'kshni-ku milh', null, 'kxniku = cuándo; milh = vino' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Tuku lakaskina?', '¿qué deseas?, ¿qué quieres?', 'tu-ku la-kas-ki-na', null, 'tuku = qué; lakaskina = deseas, quieres' from ct_languages where code = 'top';

-- nivel 3 · unidad 2: números del 1 al 6
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgtúm', 'uno', 'akg-túm', null, 'akg- = cosa entera; túm = uno' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgtúy', 'dos', 'akg-túy', null, 'akg- = cosa entera; túy = dos' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgtutu', 'tres', 'akg-tu-tu', null, 'akg- = cosa entera; tutu = tres' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgtati', 'cuatro', 'akg-ta-ti', null, 'akg- = cosa entera; tati = cuatro' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgkitsis', 'cinco', 'akg-ki-tsis', null, 'akg- = cosa entera; kitsis = cinco' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgchaxán', 'seis', 'akg-cha-shán', null, 'akg- = cosa entera; chaxán = seis' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgtúm kilhtamakú', 'un día, un período', 'akg-túm kilh-ta-ma-kú', null, 'akgtúm = uno; kilhtamakú = día' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgtutu kata', 'tres años', 'akg-tu-tu ka-ta', null, 'akgtutu = tres; kata = año' from ct_languages where code = 'top';

-- nivel 3 · unidad 3: números del 7 al 20
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgtujún', 'siete', 'akg-tu-jún', null, 'akg- = cosa entera; tujún = siete' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgtsayán', 'ocho', 'akg-tsa-yán', null, 'akg- = cosa entera; tsayán = ocho' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgnajatsa', 'nueve', 'akg-na-ja-tsa', null, 'akg- = cosa entera; najatsa = nueve' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgkáw', 'diez', 'akg-káw', null, 'akg- = cosa entera; káw = diez' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgpuxám', 'veinte', 'akg-pu-shám', null, 'akg- = cosa entera; puxám = veinte' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgkáw chichiní', 'diez días', 'akg-káw chi-chi-ní', null, 'akgkáw = diez; chichiní = sol, día' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgnajatsa kgalhwat', 'nueve huevos', 'akg-na-ja-tsa kgalh-wat', null, 'akgnajatsa = nueve; kgalhwat = huevo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Walh akgtujún laxix', 'se comió siete naranjas', 'walh akg-tu-jún la-shish', null, 'walh = se comió (-lh = pasado); akgtujún = siete; laxix = naranja' from ct_languages where code = 'top';

-- nivel 3 · unidad 4: contar personas y cosas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chatúm kgawasa', 'un muchacho', 'cha-túm kga-wa-sa', null, 'cha- = persona; túm = uno; kgawasa = muchacho' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chatúm chixkú skujma', 'un hombre (está) trabajando', 'cha-túm chish-kú skuj-ma', null, 'chatúm = una persona; chixkú = hombre; skujma = está trabajando' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgtúm chiwix', 'una piedra', 'akg-túm chi-wish', null, 'akgtúm = uno (cosa); chiwix = piedra' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Patúy tlamunk', 'dos ollas', 'pa-túy tla-munk', null, 'pa- = objeto cilíndrico; túy = dos; tlamunk = olla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Puntúm xwati', 'un metate', 'pun-túm shwa-ti', null, 'pun- = objeto; túm = uno; xwati = metate' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tantúm tsitsekge mistun', 'un gato negro', 'tan-túm tsi-tse-kge mis-tun', null, 'tan- = animal; túm = uno; tsitsekge = negro; mistun = gato' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Stalh tantúy chawilá', 'vendió dos guajolotes', 'stalh tan-túy cha-wi-lá', null, 'stalh = vendió (sta = vende); tan- = animal; túy = dos; chawilá = guajolote' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgstúm wi kgalhwat', 'un solo huevo hay', 'akgs-túm wi kgalh-wat', null, 'akgstúm = uno solo; wi = hay, está; kgalhwat = huevo' from ct_languages where code = 'top';

-- nivel 3 · unidad 5: en el mercado
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Litamáw', 'mercado', 'li-ta-máw', null, 'litamáw = mercado (tamawá = compra)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kama tamawanán naklitamáw', 'voy a comprar al mercado', 'ka-ma ta-ma-wa-nán nak-li-ta-máw', null, 'kama = voy a; tamawanán = compra, hace compras; nak- = a; litamáw = mercado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tamawá', 'lo compra', 'ta-ma-wá', null, 'tamawá = compra' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Pustan', 'tienda', 'pus-tan', null, 'pustan = tienda' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sta tantúm paxni', 'vende un puerco', 'sta tan-túm pash-ni', null, 'sta = vende; tantúm = uno (animal); paxni = puerco' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tuku sta kinkumpali', 'qué vende mi compadre', 'tu-ku sta kin-kum-pa-li', null, 'tuku = qué; sta = vende; kin- = mi; kumpali = compadre' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, '¿Nikulá txtapálh?', '¿cuánto vale?', 'ni-ku-lá tshta-pálh', null, 'nikulá = cuánto; txtapálh = vale (xtapálh = precio)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ktamawalh putúm lhakgat', 'compré una muda de ropa', 'kta-ma-walh pu-túm lha-kgat', null, 'k- = yo; tamawá = compra; -lh = pasado; putúm = una (muda); lhakgat = ropa' from ct_languages where code = 'top';

-- nivel 3 · unidad 6: pedir cosas
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kimaxki', 'dame, entrégamelo', 'ki-mash-ki', null, 'ki- = a mí; maxki = se lo entrega, le da' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kimasakwani kgantúm lítsokgni', 'préstame un lápiz o pluma', 'ki-ma-sak-wa-ni kgan-túm lí-tsokg-ni', null, 'ki- = a mí; masakwani = presta; kgantúm = uno (objeto largo); lítsokgni = lápiz (tsokga = escribe)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kiwani', 'dime, avísame', 'ki-wa-ni', null, 'ki- = a mí; wani = dile' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kiwani tuku lakpuwana', 'dime qué piensas', 'ki-wa-ni tu-ku lak-pu-wa-na', null, 'kiwani = dime; tuku = qué; lakpuwana = piensas' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kaputsa milhakgat', 'busca tu ropa', 'ka-pu-tsa mi-lha-kgat', null, 'ka- = mandato; putsa = busca; mi- = tu; lhakgat = ropa' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kamalakchawa mimpuwilhta', 'cierra tu puerta', 'ka-ma-lak-cha-wa mim-pu-wilh-ta', null, 'ka- = mandato; malakchawa = cierra; mim- = tu; puwilhta = puerta' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kaskgoyu minkantila', 'enciende tu vela', 'kas-kgo-yu min-kan-ti-la', null, 'ka- = mandato; skgoyu = enciende; min- = tu; kantila = vela' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'U wi minkapsnat', 'aquí está tu papel', 'u wi min-kaps-nat', null, 'u = aquí; wi = está; min- = tu; kapsnat = papel' from ct_languages where code = 'top';

-- nivel 4 · unidad 1: hoy, mañana, ayer
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chi', 'hoy, ahora', 'chi', null, 'chi = hoy, ahora' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kgotán', 'ayer', 'kgo-tán', null, 'kgotán = ayer' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tuxama', 'pasado mañana', 'tu-sha-ma', null, 'tuxama = pasado mañana' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tuxamatá', 'anteayer', 'tu-sha-ma-tá', null, 'tuxamatá = anteayer' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chi tungán', 'ahora mismo', 'chi tun-gán', null, 'chi = ahora; tungán = luego, mismo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chi, kama skuja', 'ahora, voy a trabajar', 'chi ka-ma sku-ja', null, 'chi = ahora; kama = voy a; skuja = trabaja' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wixín natanatit chalí', 'ustedes vendrán mañana', 'wi-shín na-ta-na-tit cha-lí', null, 'wixín = ustedes; na- = futuro; tanatit = vendrán (-tit = ustedes); chalí = mañana' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xla kintachiwinalh kgotán', '(él, ella) habló conmigo ayer', 'shla kin-ta-chi-wi-nalh kgo-tán', null, 'xla = él, ella; kin- = a mí; tachiwinalh = habló con (-lh = pasado); kgotán = ayer' from ct_languages where code = 'top';

-- nivel 4 · unidad 2: lo que hago (presente)
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kwayán', 'yo como', 'kwa-yán', null, 'k- = yo; wayán = come' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kway chaw', 'yo como tortilla', 'kway chaw', null, 'k- = yo; way = come (algo); chaw = tortilla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kchiwinán', 'yo hablo', 'kchi-wi-nán', null, 'k- = yo; chiwinán = habla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chiwinán', 'habla (él, ella)', 'chi-wi-nán', null, 'chiwinán = habla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit kkgalhtawakgá', 'yo estudio o leo', 'a-kit kkgalh-ta-wa-kgá', null, 'akit = yo; k- = yo; kgalhtawakgá = estudia, lee' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xla kgalhtawakgá', 'él, ella estudia o lee', 'shla kgalh-ta-wa-kgá', null, 'xla = él, ella; kgalhtawakgá = estudia, lee' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akín kkgalhtawakgayáw', 'nosotros estudiamos o leemos', 'a-kín kkgalh-ta-wa-kga-yáw', null, 'akín = nosotros; k- … -yáw = nosotros; kgalhtawakgá = estudia' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xlakán takgalhtawakgá', 'ellos, ellas estudian o leen', 'shla-kán ta-kgalh-ta-wa-kgá', null, 'xlakán = ellos; ta- = ellos; kgalhtawakgá = estudia' from ct_languages where code = 'top';

-- nivel 4 · unidad 3: lo que hice (pasado)
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kwayalh', 'yo comí', 'kwa-yalh', null, 'k- = yo; wayán = come; -lh = pasado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Klhtatalh', 'yo me dormí', 'klhta-talh', null, 'k- = yo; lhtatá = duerme; -lh = pasado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kwalh pin', 'yo comí chile', 'kwalh pin', null, 'k- = yo; walh = comió; pin = chile' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kchiwinalh', 'yo hablé', 'kchi-wi-nalh', null, 'k- = yo; chiwinán = habla; -lh = pasado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit kkgalhtawakgalh', 'yo estudié o leí', 'a-kit kkgalh-ta-wa-kgalh', null, 'akit = yo; k- = yo; kgalhtawakgá = estudia; -lh = pasado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xla kgalhtawakgalh', 'él, ella estudió o leyó', 'shla kgalh-ta-wa-kgalh', null, 'xla = él, ella; kgalhtawakgá = estudia; -lh = pasado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xlakán takgalhtawakgalh', 'ellos, ellas estudiaron o leyeron', 'shla-kán ta-kgalh-ta-wa-kgalh', null, 'xlakán = ellos; ta- = ellos; kgalhtawakgá = estudia; -lh = pasado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wakg tamilh', 'todos vinieron', 'wakg ta-milh', null, 'wakg = todos; ta- = ellos; milh = vino' from ct_languages where code = 'top';

-- nivel 4 · unidad 4: lo que haré (futuro)
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nakwayán', 'yo comeré', 'nak-wa-yán', null, 'na- = futuro; k- = yo; wayán = come' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nalhtataya', 'tú dormirás', 'nalh-ta-ta-ya', null, 'na- = futuro; lhtatá = duerme; -ya = tú' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nachiwinán', 'hablará (él, ella)', 'na-chi-wi-nán', null, 'na- = futuro; chiwinán = habla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit nakkgalhtawakgá', 'yo estudiaré o leeré', 'a-kit nak-kgalh-ta-wa-kgá', null, 'akit = yo; na- = futuro; k- = yo; kgalhtawakgá = estudia' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xlakán natakgalhtawakgá', 'ellos estudiarán o leerán', 'shla-kán na-ta-kgalh-ta-wa-kgá', null, 'xlakán = ellos; na- = futuro; ta- = ellos; kgalhtawakgá = estudia' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit kama skuja chalí', 'yo voy a trabajar mañana', 'a-kit ka-ma sku-ja cha-lí', null, 'akit = yo; kama = voy a; skuja = trabaja; chalí = mañana' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xla ama skuja chi', 'él va a trabajar ahora', 'shla a-ma sku-ja chi', null, 'xla = él; ama = va a; skuja = trabaja; chi = ahora' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xlakán ta''amana taskuja', 'ellos van a trabajar', 'shla-kán ta''-a-ma-na tas-ku-ja', null, 'xlakán = ellos; ta''amana = van a; taskuja = trabajan' from ct_languages where code = 'top';

-- nivel 4 · unidad 5: el tiempo (clima)
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Senán', 'llueve', 'se-nán', null, 'senán = llueve' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sen', 'lluvia', 'sen', null, 'sen = lluvia' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Snon senanít', 'ha llovido mucho', 'snon se-na-nít', null, 'snon = mucho; senanít = ha llovido' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Snon chichinán', 'hace mucho sol', 'snon chi-chi-nán', null, 'snon = mucho; chichinán = hace sol (chichiní = sol)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lhkaknán', 'hace calor', 'lhkak-nán', null, 'lhkaknán = hace calor' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Unán', 'hace viento', 'u-nán', null, 'unán = hace viento (un = viento)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akxni amaj senán jilí', 'cuando va a llover truena', 'aksh-ni a-maj se-nán ji-lí', null, 'akxni = cuando; amaj = va a; senán = llueve; jilí = truena' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chi swank wi akgapún', 'hoy está despejado el cielo', 'chi swank wi a-kga-pún', null, 'chi = hoy; swank = despejado; wi = está; akgapún = cielo' from ct_languages where code = 'top';

-- nivel 4 · unidad 6: días, meses y años
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chichiní', 'sol, día', 'chi-chi-ní', null, 'chichiní = sol, día' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kilhtamakú', 'día, tiempo', 'kilh-ta-ma-kú', null, 'kilhtamakú = día, tiempo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tsisní', 'noche', 'tsis-ní', null, 'tsisní = noche' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tastunut', 'mediodía', 'tas-tu-nut', null, 'tastunut = mediodía' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kata', 'año', 'ka-ta', null, 'kata = año' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kata kata', 'cada año, año con año', 'ka-ta ka-ta', null, 'kata kata = año y año' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ixpapá enero', 'mes de enero', 'ish-pa-pá e-ne-ro', null, 'ix- = su, de; papá = luna, mes; enero = enero' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgchaxán papá', 'seis meses', 'akg-cha-shán pa-pá', null, 'akgchaxán = seis; papá = mes' from ct_languages where code = 'top';

-- nivel 5 · unidad 1: la comida
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chaw', 'tortilla', 'chaw', null, 'chaw = tortilla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Liwa', 'carne', 'li-wa', null, 'liwa = carne' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Stapu', 'frijol', 'sta-pu', null, 'stapu = frijol' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kuxi', 'maíz', 'ku-shi', null, 'kuxi = maíz' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Pin', 'chile', 'pin', null, 'pin = chile' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kawáyanti', 'come, aliméntate (tú)', 'ka-wá-yan-ti', null, 'ka- = mandato; wáyanti = come (tú)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kgama mintawá', 'está sabrosa tu comida', 'kga-ma min-ta-wá', null, 'kgama = sabroso; min- = tu; tawá = comida' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlan kawáyanti, lakgasú', 'come bien, despacio', 'tlan ka-wá-yan-ti la-kga-sú', null, 'tlan = bien; kawáyanti = come (tú); lakgasú = despacio' from ct_languages where code = 'top';

-- nivel 5 · unidad 2: en la cocina
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kgawit', 'nixtamal', 'kga-wit', null, 'kgawit = nixtamal' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xwati', 'metate', 'shwa-ti', null, 'xwati = metate' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Palhka', 'comal', 'palh-ka', null, 'palhka = comal' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tlamunk', 'olla de barro', 'tla-munk', null, 'tlamunk = olla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kinapa xtakganama', 'mi tía está echando tortilla', 'ki-na-pa shta-kga-na-ma', null, 'kin- = mi; napa = tía; xtakganama = está echando tortilla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kama swakgá kimpín', 'voy a moler mi chile', 'ka-ma swa-kgá kim-pín', null, 'kama = voy a; swakgá = muele; kim- = mi; pin = chile' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kamachichi mincháw wajá jalanat', 'calienta tu tortilla, ya hay brasas', 'ka-ma-chi-chi min-cháw wa-já ja-la-nat', null, 'kamachichi = calienta; min- = tu; chaw = tortilla; wajá = ya hay; jalanat = brasas' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tamá palhka chichi', 'ese comal está caliente', 'ta-má palh-ka chi-chi', null, 'tamá = ese; palhka = comal; chichi = caliente' from ct_languages where code = 'top';

-- nivel 5 · unidad 3: la milpa y el trabajo
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Katakuxtu', 'milpa, sementera', 'ka-ta-kush-tu', null, 'katakuxtu = milpa' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chan', 'siembra (él, ella)', 'chan', null, 'chan = siembra' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Skuja', 'trabaja (él, ella)', 'sku-ja', null, 'skuja = trabaja' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chalhkatná', 'trabajador', 'chalh-kat-ná', null, 'chalhkatná = trabajador (chalhkatnán = trabaja)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kuxtú', 'limpia la milpa de hierba mala, escarda', 'kush-tú', null, 'kuxtú = limpia la milpa' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lucas chan kuxi kata kata', 'Lucas siembra maíz cada año', 'lu-cas chan ku-shi ka-ta ka-ta', null, 'Lucas = nombre de persona; chan = siembra; kuxi = maíz; kata kata = cada año' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ama tiyá xkuxi nakkatukuxtu', 'va a traer su maíz en la milpa', 'a-ma ti-yá shku-shi nak-ka-tu-kush-tu', null, 'ama = va a; tiyá = trae; x- = su; kuxi = maíz; nak- = en; katukuxtu = milpa' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit ikmakgtakgalha kintaskujut', 'yo cuido mi trabajo', 'a-kit ik-makg-ta-kga-lha kin-tas-ku-jut', null, 'akit = yo; ik- = yo; makgtakgalha = cuida; kin- = mi; taskujut = trabajo' from ct_languages where code = 'top';

-- nivel 5 · unidad 4: el cuerpo
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgxakga', 'cabeza', 'akg-sha-kga', null, 'akgxakga = cabeza' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Makán', 'mano', 'ma-kán', null, 'makán = mano' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Tujún', 'pie', 'tu-jún', null, 'tujún = pie' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lakgastapu', 'ojo', 'la-kgas-ta-pu', null, 'lakga- = cara; stapu = frijol (ojo)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kilhni', 'boca', 'kilh-ni', null, 'kilhni = boca' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Takgén', 'oreja', 'ta-kgén', null, 'takgén = oreja' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ixmakán', 'su mano', 'ish-ma-kán', null, 'ix- = su; makán = mano' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sipán kilakán', 'me duele la cara', 'si-pán ki-la-kán', null, 'sipán = duele; ki- = mi; lakán = cara' from ct_languages where code = 'top';

-- nivel 5 · unidad 5: el agua y el baño
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chuchut', 'agua', 'chu-chut', null, 'chuchut = agua' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Paxa', 'se baña', 'pa-sha', null, 'paxa = se baña' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kama xkgatnán', 'voy a acarrear agua', 'ka-ma shkgat-nán', null, 'kama = voy a; xkgatnán = acarrea agua' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nak puxkga ikxkgatnanáw', 'en el arroyo acarreamos agua', 'nak push-kga iksh-kgat-na-náw', null, 'nak = en; puxkga = arroyo; ik- … -náw = nosotros; xkgatnán = acarrea agua' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kama paxa nak xakga', 'me voy a bañar en temascal', 'ka-ma pa-sha nak sha-kga', null, 'kama = voy a; paxa = se baña; nak = en; xakga = temascal' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kama kgota aktsú minchuchut', 'voy a tomar un poco de tu agua', 'ka-ma kgo-ta ak-tsú min-chu-chut', null, 'kama = voy a; kgota = toma, bebe; aktsú = poco; min- = tu; chuchut = agua' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chuchut kgawiwi', 'el agua está fría', 'chu-chut kga-wi-wi', null, 'chuchut = agua; kgawiwi = fría' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chuchut chichi', 'el agua está caliente', 'chu-chut chi-chi', null, 'chuchut = agua; chichi = caliente' from ct_languages where code = 'top';

-- nivel 5 · unidad 6: en el pueblo
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kuchiná', 'doctor, curandero', 'ku-chi-ná', null, 'kuchiná = el que cura (kuchí = cura)' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xulalh', 'calle', 'shu-lalh', null, 'xulalh = calle' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ju''ú kpulatamán wi chatúm kuchiná', 'aquí en el pueblo hay un médico', 'ju''-ú kpu-la-ta-mán wi cha-túm ku-chi-ná', null, 'ju''ú = aquí; k- = en; pulatamán = pueblo, terruño; wi = hay; chatúm = una persona; kuchiná = médico' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kama tajú nan karru', 'me voy a subir al autobús', 'ka-ma ta-jú nan kar-ru', null, 'kama = voy a; tajú = se mete; nan = en; karru = autobús' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kama taktá', 'voy a bajar', 'ka-ma tak-tá', null, 'kama = voy a; taktá = baja' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Pedro tlan lhakganán akxni an nakkachikín', 'Pedro se viste bien cuando va al pueblo', 'ped-ro tlan lha-kga-nán aksh-ni an nak-ka-chi-kín', null, 'Pedro = nombre; tlan = bien; lhakganán = se viste; akxni = cuando; an = va; nak- = a; kachikín = pueblo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ta''amana tatlakgnán tlakgnanín', 'van a tocar los músicos', 'ta''-a-ma-na ta-tlakg-nán tlakg-na-nín', null, 'ta''amana = van a; tatlakgnán = tocan (ta- = ellos); tlakgnanín = músicos' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kama chalí nak putamakgáxtokgni', 'voy mañana al casamiento', 'ka-ma cha-lí nak pu-ta-ma-kgásh-tokg-ni', null, 'kama = voy; chalí = mañana; nak = a; putamakgáxtokgni = casamiento' from ct_languages where code = 'top';

-- nivel 6 · unidad 1: animales de la casa
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chichí', 'perro', 'chi-chí', null, 'chichí = perro' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Mistun', 'gato', 'mis-tun', null, 'mistun = gato' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Paxni', 'puerco, cerdo', 'pash-ni', null, 'paxni = puerco' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtilan', 'gallina', 'shti-lan', null, 'xtilan = gallina' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chawilá', 'guajolote', 'cha-wi-lá', null, 'chawilá = guajolote' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kawayu', 'caballo', 'ka-wa-yu', null, 'kawayu = caballo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Ixchichí xkanán', 'su perro muerde', 'ish-chi-chí shka-nán', null, 'ix- = su; chichí = perro; xkanán = muerde' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xtilan mapinama', 'la gallina está poniendo', 'shti-lan ma-pi-na-ma', null, 'xtilan = gallina; mapinama = está poniendo (huevo)' from ct_languages where code = 'top';

-- nivel 6 · unidad 2: animales del monte
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Juki', 'venado', 'ju-ki', null, 'juki = venado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Luwa', 'culebra, serpiente', 'lu-wa', null, 'luwa = culebra' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Staya', 'ardilla', 'sta-ya', null, 'staya = ardilla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kuyuj', 'armadillo', 'ku-yuj', null, 'kuyuj = armadillo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Muxni', 'mono', 'mush-ni', null, 'muxni = mono' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Skaw', 'conejo, liebre', 'skaw', null, 'skaw = conejo, liebre' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Makgasa xlama tanlhuwa juki', 'antes había bastante venado', 'ma-kga-sa shla-ma tan-lhu-wa ju-ki', null, 'makgasa = antes; xlama = había; tanlhuwa = bastante (animales); juki = venado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Nakkachiwixni tatanumana luwa', 'en el pedregal están las culebras', 'nak-ka-chi-wish-ni ta-ta-nu-ma-na lu-wa', null, 'nak- = en; kachiwixni = pedregal; tatanumana = están (metidas); luwa = culebra' from ct_languages where code = 'top';

-- nivel 6 · unidad 3: lo que me gusta
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lakgatí', 'le gusta, lo quiere', 'la-kga-tí', null, 'lakgatí = le gusta' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Klakaskín', 'quiero, deseo', 'kla-kas-kín', null, 'k- = yo; lakaskín = quiere' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kwayamputún', 'quiero comer', 'kwa-yam-pu-tún', null, 'k- = yo; waya = come; -putún = quiere' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akit klakgatí latamat', 'a mí me gusta la vida', 'a-kit kla-kga-tí la-ta-mat', null, 'akit = yo; k- = yo; lakgatí = le gusta; latamat = vida' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Je''é kgawasa lakgatí chakganán', 'a este muchacho le gusta pescar', 'je''-é kga-wa-sa la-kga-tí cha-kga-nán', null, 'je''é = este; kgawasa = muchacho; lakgatí = le gusta; chakganán = pesca' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xla lakgatí tsakganán', 'a ella le gusta masticar', 'shla la-kga-tí tsa-kga-nán', null, 'xla = ella; lakgatí = le gusta; tsakganán = mastica' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Namá skgata lan wayán', 'ese niño come bonito', 'na-má skga-ta lan wa-yán', null, 'namá = ese; skgata = niño; lan = bonito; wayán = come' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sakaj lakgatí wa xtankgaxekg xawat', 'a la tuza le gusta comer la raíz del maíz', 'sa-kaj la-kga-tí wa shtan-kga-shekg sha-wat', null, 'sakaj = tuza; lakgatí = le gusta; wa = come; xtankgaxekg = su raíz; xawat = mata de maíz' from ct_languages where code = 'top';

-- nivel 6 · unidad 4: los sabores
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sakgsi', 'dulce', 'sakg-si', null, 'sakgsi = dulce' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Skgokgo', 'salado', 'skgo-kgo', null, 'skgokgo = salado' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xun', 'amargo', 'shun', null, 'xun = amargo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Lhkaka', 'picoso, picante', 'lhka-ka', null, 'lhkaka = picoso' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kgama', 'sabroso', 'kga-ma', null, 'kgama = sabroso' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xkuta', 'agrio', 'shku-ta', null, 'xkuta = agrio' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jaé kawin snon sakgsi', 'este plátano es muy dulce', 'jaé ka-win snon sakg-si', null, 'jaé = este; kawin = plátano macho; snon = muy; sakgsi = dulce' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'E laxix xkuta', 'esta naranja está agria', 'e la-shish shku-ta', null, 'e = esta; laxix = naranja; xkuta = agria' from ct_languages where code = 'top';

-- nivel 6 · unidad 5: flores, frutas y árboles
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Xanat', 'flor; vainilla', 'sha-nat', null, 'xanat = flor, vainilla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Laxix', 'naranja', 'la-shish', null, 'laxix = naranja' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sekgna', 'plátano', 'sekg-na', null, 'sekgna = plátano' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jaka', 'zapote', 'ja-ka', null, 'jaka = zapote' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Kiwi', 'árbol', 'ki-wi', null, 'kiwi = árbol' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Wi lhuwa sekgna', 'hay mucho plátano', 'wi lhu-wa sekg-na', null, 'wi = hay; lhuwa = mucho; sekgna = plátano' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chi laan pakglhma xanat', 'ahora está floreando bonito la vainilla', 'chi laan pakglh-ma sha-nat', null, 'chi = ahora; laan = bonito; pakglhma = está floreando; xanat = vainilla' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Jun chalí chalí tatsutsumana xanat', 'los colibríes todos los días están chupando las flores', 'jun cha-lí cha-lí ta-tsu-tsu-ma-na sha-nat', null, 'jun = colibrí; chalí chalí = día con día; tatsutsumana = están chupando; xanat = flor' from ct_languages where code = 'top';

-- nivel 6 · unidad 6: la naturaleza
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akgapún', 'cielo', 'a-kga-pún', null, 'akgapún = cielo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Staku', 'estrella', 'sta-ku', null, 'staku = estrella' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Sipij', 'cerro', 'si-pij', null, 'sipij = cerro' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Pupunú', 'mar', 'pu-pu-nú', null, 'pupunú = mar' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Puxkga', 'arroyo', 'push-kga', null, 'puxkga = arroyo' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Chiwix', 'piedra', 'chi-wish', null, 'chiwix = piedra' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Amá staku tsutsokgo', 'aquella estrella es roja', 'a-má sta-ku tsu-tso-kgo', null, 'amá = aquella; staku = estrella; tsutsokgo = roja' from ct_languages where code = 'top';
insert into ct_vocabulary (language_id, word, translation, pronunciation, example, breakdown)
select id, 'Akxni senankgó tasí chamakgxkulit', 'cuando termina de llover se ve el arco iris', 'aksh-ni se-nan-kgó ta-sí cha-makgsh-ku-lit', null, 'akxni = cuando; senankgó = termina de llover; tasí = se ve; chamakgxkulit = arco iris' from ct_languages where code = 'top';

-- ─────────────────────────────────────────────
--  5. rl_unit_vocab — vocabulario por unidad
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 1
and v.word in ('Tlen', 'Kgalhén', 'Tlen kumpali', '¿Wila?', 'Katanu', 'Katawila', 'Katanu, katawila', 'Katalakatsuwi, katawila');

-- nivel 1 · unidad 2: ir y venir
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 2
and v.word in ('Chalí', 'Stachalí', 'Chalí chalí', 'Kaní', 'Puntsú puntsú min', 'Ninikapít, u katát', 'Wix kapít, katlawa litlán', 'Kilachi chu tungán alh');

-- nivel 1 · unidad 3: ¿quién eres?
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 3
and v.word in ('Akit', 'Wix', 'Xla', '¿Tiku wix?', '¿Tiku xla?', '¿Nikulá wanikana?', 'Akit kiwanikán Juan', 'Akit chixkú');

-- nivel 1 · unidad 4: agradecer y responder
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 4
and v.word in ('Paxkatkatsini', 'Tlan', 'Je, akgsanalh', 'Tlan nawán', 'Nitú', 'Chi nitú laj', 'Kana wan', 'Ja, nikkgaxmatli tu wanti');

-- nivel 1 · unidad 5: cómo me siento
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 5
and v.word in ('Sipán', 'Sipama kimpán', 'Sipán ixpokgo', 'Akatunu sipán kinkuxmún', 'Akit niklhkaaka', 'Lakgaputsá', 'Jikwán', 'Lonkga');

-- nivel 1 · unidad 6: conversación básica
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 6
and v.word in ('¿Niku lapat?', 'Akit klama lakatsú', '¿Niku pimpat?', 'Kama paxialhnán nakkachikín', 'Kachikín', 'Makgat kama', 'Lichiwin', 'Tutunakú');

-- nivel 2 · unidad 1: pronombres
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 1
and v.word in ('Akín', 'Wixín', 'Xlakán', 'Akit kskuja', 'Xla skuja', 'Akín skujáw', 'Akín kskujáw', 'Xlakán taskuja');

-- nivel 2 · unidad 2: la familia
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 2
and v.word in ('Tse', 'Nana', 'Tikú', 'Kintsé xkgatma', 'Kam', 'Kamanán', 'Kinkamanankán snon takgamanán', 'Kimpuskát');

-- nivel 2 · unidad 3: hermanos, abuelos y tíos
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 3
and v.word in ('Kintakám', 'Tojó', 'Piipí', 'Tatita', 'Tsiyuna', 'Napa', 'Ju''ú wi kinapa', 'Kinkuku ama chikinán');

-- nivel 2 · unidad 4: personas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 4
and v.word in ('Kgawasa', 'Tsumát', 'Skgata', 'Kgoló', 'Chixkú', 'Puskát', 'Aktsú kgawasa', 'Aktsú tsumát');

-- nivel 2 · unidad 5: cómo es
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 5
and v.word in ('Lan', 'Lanka', 'Aktsú', 'Lhman', 'Sasti', 'Lhman tijya', 'Namá chiki sasti', 'Lanka xla kakilhtamakú');

-- nivel 2 · unidad 6: los colores
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 6
and v.word in ('Sakgakga', 'Tsitsekge', 'Tsutsokgo', 'Smukuku', 'Xtakni', 'Tsutsokgo tiyat', 'Smukuku kuxi', 'Tsitsekge puklhni');

-- nivel 3 · unidad 1: preguntas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 1
and v.word in ('¿Tuku?', '¿Tiku?', '¿Niku?', '¿Kxniku?', '¿Nikulá?', '¿Tiku milh chi?', '¿Kxniku milh?', '¿Tuku lakaskina?');

-- nivel 3 · unidad 2: números del 1 al 6
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 2
and v.word in ('Akgtúm', 'Akgtúy', 'Akgtutu', 'Akgtati', 'Akgkitsis', 'Akgchaxán', 'Akgtúm kilhtamakú', 'Akgtutu kata');

-- nivel 3 · unidad 3: números del 7 al 20
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 3
and v.word in ('Akgtujún', 'Akgtsayán', 'Akgnajatsa', 'Akgkáw', 'Akgpuxám', 'Akgkáw chichiní', 'Akgnajatsa kgalhwat', 'Walh akgtujún laxix');

-- nivel 3 · unidad 4: contar personas y cosas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 4
and v.word in ('Chatúm kgawasa', 'Chatúm chixkú skujma', 'Akgtúm chiwix', 'Patúy tlamunk', 'Puntúm xwati', 'Tantúm tsitsekge mistun', 'Stalh tantúy chawilá', 'Akgstúm wi kgalhwat');

-- nivel 3 · unidad 5: en el mercado
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 5
and v.word in ('Litamáw', 'Kama tamawanán naklitamáw', 'Tamawá', 'Pustan', 'Sta tantúm paxni', 'Tuku sta kinkumpali', '¿Nikulá txtapálh?', 'Ktamawalh putúm lhakgat');

-- nivel 3 · unidad 6: pedir cosas
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 6
and v.word in ('Kimaxki', 'Kimasakwani kgantúm lítsokgni', 'Kiwani', 'Kiwani tuku lakpuwana', 'Kaputsa milhakgat', 'Kamalakchawa mimpuwilhta', 'Kaskgoyu minkantila', 'U wi minkapsnat');

-- nivel 4 · unidad 1: hoy, mañana, ayer
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 1
and v.word in ('Chi', 'Kgotán', 'Tuxama', 'Tuxamatá', 'Chi tungán', 'Chi, kama skuja', 'Wixín natanatit chalí', 'Xla kintachiwinalh kgotán');

-- nivel 4 · unidad 2: lo que hago (presente)
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 2
and v.word in ('Kwayán', 'Kway chaw', 'Kchiwinán', 'Chiwinán', 'Akit kkgalhtawakgá', 'Xla kgalhtawakgá', 'Akín kkgalhtawakgayáw', 'Xlakán takgalhtawakgá');

-- nivel 4 · unidad 3: lo que hice (pasado)
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 3
and v.word in ('Kwayalh', 'Klhtatalh', 'Kwalh pin', 'Kchiwinalh', 'Akit kkgalhtawakgalh', 'Xla kgalhtawakgalh', 'Xlakán takgalhtawakgalh', 'Wakg tamilh');

-- nivel 4 · unidad 4: lo que haré (futuro)
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 4
and v.word in ('Nakwayán', 'Nalhtataya', 'Nachiwinán', 'Akit nakkgalhtawakgá', 'Xlakán natakgalhtawakgá', 'Akit kama skuja chalí', 'Xla ama skuja chi', 'Xlakán ta''amana taskuja');

-- nivel 4 · unidad 5: el tiempo (clima)
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 5
and v.word in ('Senán', 'Sen', 'Snon senanít', 'Snon chichinán', 'Lhkaknán', 'Unán', 'Akxni amaj senán jilí', 'Chi swank wi akgapún');

-- nivel 4 · unidad 6: días, meses y años
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 6
and v.word in ('Chichiní', 'Kilhtamakú', 'Tsisní', 'Tastunut', 'Kata', 'Kata kata', 'Ixpapá enero', 'Akgchaxán papá');

-- nivel 5 · unidad 1: la comida
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 1
and v.word in ('Chaw', 'Liwa', 'Stapu', 'Kuxi', 'Pin', 'Kawáyanti', 'Kgama mintawá', 'Tlan kawáyanti, lakgasú');

-- nivel 5 · unidad 2: en la cocina
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 2
and v.word in ('Kgawit', 'Xwati', 'Palhka', 'Tlamunk', 'Kinapa xtakganama', 'Kama swakgá kimpín', 'Kamachichi mincháw wajá jalanat', 'Tamá palhka chichi');

-- nivel 5 · unidad 3: la milpa y el trabajo
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 3
and v.word in ('Katakuxtu', 'Chan', 'Skuja', 'Chalhkatná', 'Kuxtú', 'Lucas chan kuxi kata kata', 'Ama tiyá xkuxi nakkatukuxtu', 'Akit ikmakgtakgalha kintaskujut');

-- nivel 5 · unidad 4: el cuerpo
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 4
and v.word in ('Akgxakga', 'Makán', 'Tujún', 'Lakgastapu', 'Kilhni', 'Takgén', 'Ixmakán', 'Sipán kilakán');

-- nivel 5 · unidad 5: el agua y el baño
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 5
and v.word in ('Chuchut', 'Paxa', 'Kama xkgatnán', 'Nak puxkga ikxkgatnanáw', 'Kama paxa nak xakga', 'Kama kgota aktsú minchuchut', 'Chuchut kgawiwi', 'Chuchut chichi');

-- nivel 5 · unidad 6: en el pueblo
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 6
and v.word in ('Kuchiná', 'Xulalh', 'Ju''ú kpulatamán wi chatúm kuchiná', 'Kama tajú nan karru', 'Kama taktá', 'Pedro tlan lhakganán akxni an nakkachikín', 'Ta''amana tatlakgnán tlakgnanín', 'Kama chalí nak putamakgáxtokgni');

-- nivel 6 · unidad 1: animales de la casa
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 1
and v.word in ('Chichí', 'Mistun', 'Paxni', 'Xtilan', 'Chawilá', 'Kawayu', 'Ixchichí xkanán', 'Xtilan mapinama');

-- nivel 6 · unidad 2: animales del monte
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 2
and v.word in ('Juki', 'Luwa', 'Staya', 'Kuyuj', 'Muxni', 'Skaw', 'Makgasa xlama tanlhuwa juki', 'Nakkachiwixni tatanumana luwa');

-- nivel 6 · unidad 3: lo que me gusta
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 3
and v.word in ('Lakgatí', 'Klakaskín', 'Kwayamputún', 'Akit klakgatí latamat', 'Je''é kgawasa lakgatí chakganán', 'Xla lakgatí tsakganán', 'Namá skgata lan wayán', 'Sakaj lakgatí wa xtankgaxekg xawat');

-- nivel 6 · unidad 4: los sabores
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 4
and v.word in ('Sakgsi', 'Skgokgo', 'Xun', 'Lhkaka', 'Kgama', 'Xkuta', 'Jaé kawin snon sakgsi', 'E laxix xkuta');

-- nivel 6 · unidad 5: flores, frutas y árboles
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 5
and v.word in ('Xanat', 'Laxix', 'Sekgna', 'Jaka', 'Kiwi', 'Wi lhuwa sekgna', 'Chi laan pakglhma xanat', 'Jun chalí chalí tatsutsumana xanat');

-- nivel 6 · unidad 6: la naturaleza
insert into rl_unit_vocab (unit_id, vocab_id)
select u.id, v.id from ct_units u
join ct_levels l on u.level_id = l.id
join ct_languages la on l.language_id = la.id
join ct_vocabulary v on v.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 6
and v.word in ('Akgapún', 'Staku', 'Sipij', 'Pupunú', 'Puxkga', 'Chiwix', 'Amá staku tsutsokgo', 'Akxni senankgó tasí chamakgxkulit');

-- ─────────────────────────────────────────────
--  6. ejercicios (6 por unidad: 4 opción múltiple + 2 completar)
--     las opciones incorrectas salen de la misma unidad o de unidades anteriores
-- ─────────────────────────────────────────────
-- nivel 1 · unidad 1: saludos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Buenos días, buenas tardes, buenas noches; adiós',
       '["Tlen"]',
       '["Tlen", "¿Wila?", "Tlen kumpali", "Katawila"]',
       'citlali',
       'Tlen significa buenos días, buenas tardes, buenas noches; adiós',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Estás?',
       '["¿Wila?"]',
       '["¿Wila?", "Katanu, katawila", "Katalakatsuwi, katawila", "Tlen"]',
       'coltzin',
       '¿Wila? significa ¿estás?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Entra (tú)',
       '["Katanu"]',
       '["Katawila", "Katalakatsuwi, katawila", "Katanu, katawila", "Katanu"]',
       'neza',
       'Katanu: ka- (mandato o invitación) + tanu (entra)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Siéntate',
       '["Katawila"]',
       '["¿Wila?", "Katalakatsuwi, katawila", "Katawila", "Tlen kumpali"]',
       'tonatiuh',
       'Katawila: ka- (mandato o invitación) + tawila (se sienta)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tlen ______',
       '["kumpali", "Tlen kumpali"]',
       null,
       'xochitl',
       'kumpali = compadre',
       20, 'medium',
       'Buenos días, compadre'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Katanu, ______',
       '["katawila", "Katanu, katawila"]',
       null,
       'aquetzalli',
       'katawila = siéntate',
       20, 'medium',
       'Entra, siéntate'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 1;

-- nivel 1 · unidad 2: ir y venir
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mañana (el día siguiente)',
       '["Chalí"]',
       '["Chalí", "Katanu", "Kaní", "Puntsú puntsú min"]',
       'yohualli',
       'Chalí significa mañana (el día siguiente)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hasta mañana',
       '["Stachalí"]',
       '["Wix kapít, katlawa litlán", "Stachalí", "Katanu, katawila", "Puntsú puntsú min"]',
       'citlali',
       'Stachalí: sta- (hasta) + chalí (mañana)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Día con día',
       '["Chalí chalí"]',
       '["Chalí chalí", "Ninikapít, u katát", "Katanu", "Kaní"]',
       'coltzin',
       'Chalí chalí significa día con día',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ven aquí',
       '["Kaní"]',
       '["Stachalí", "Kaní", "Tlen", "Chalí chalí"]',
       'neza',
       'Kaní: ka- (mandato) + ní (aquí)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Puntsú puntsú ______',
       '["min", "Puntsú puntsú min", "Puntsu puntsu min"]',
       null,
       'tonatiuh',
       'min = viene',
       20, 'medium',
       'Cada rato viene'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kilachi chu tungán ______',
       '["alh", "Kilachi chu tungán alh", "Kilachi chu tungan alh"]',
       null,
       'xochitl',
       'alh = se fue',
       20, 'medium',
       'Vino y luego se fue'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 2;

-- nivel 1 · unidad 3: ¿quién eres?
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo (soy)',
       '["Akit"]',
       '["Stachalí", "Akit", "Akit chixkú", "Akit kiwanikán Juan"]',
       'aquetzalli',
       'Akit significa yo (soy)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tú (eres)',
       '["Wix"]',
       '["Puntsú puntsú min", "Akit kiwanikán Juan", "Wix", "¿Tiku xla?"]',
       'yohualli',
       'Wix significa tú (eres)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Él, ella (es)',
       '["Xla"]',
       '["Akit kiwanikán Juan", "Akit chixkú", "Xla", "Kaní"]',
       'citlali',
       'Xla significa él, ella (es)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo soy hombre',
       '["Akit chixkú"]',
       '["Akit kiwanikán Juan", "Stachalí", "¿Tiku xla?", "Akit chixkú"]',
       'coltzin',
       'Akit chixkú: akit (yo (soy)) + chixkú (hombre)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '¿Tiku ______?',
       '["wix", "¿Tiku wix?"]',
       null,
       'neza',
       'wix = tú',
       20, 'medium',
       '¿Quién eres tú?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Akit ______ Juan',
       '["kiwanikán", "Akit kiwanikán Juan", "kiwanikan", "Akit kiwanikan Juan"]',
       null,
       'tonatiuh',
       'kiwanikán = me llamo (ki- = a mí',
       20, 'medium',
       'Yo me llamo Juan'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 3;

-- nivel 1 · unidad 4: agradecer y responder
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Gracias',
       '["Paxkatkatsini"]',
       '["Kana wan", "Tlan", "Paxkatkatsini", "Katanu, katawila"]',
       'xochitl',
       'Paxkatkatsini significa gracias',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bien, bueno; sí, está bien',
       '["Tlan"]',
       '["Nitú", "Tlan", "Je, akgsanalh", "Chalí"]',
       'aquetzalli',
       'Tlan significa bien, bueno; sí, está bien',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nada, no hay nada',
       '["Nitú"]',
       '["Kana wan", "Nitú", "Tlen", "Paxkatkatsini"]',
       'yohualli',
       'Nitú significa nada, no hay nada',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dice la verdad',
       '["Kana wan"]',
       '["Chi nitú laj", "Ja, nikkgaxmatli tu wanti", "Akit chixkú", "Kana wan"]',
       'citlali',
       'Kana wan: kana (verdad) + wan (dice)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Chi ______ laj',
       '["nitú", "Chi nitú laj", "nitu", "Chi nitu laj"]',
       null,
       'coltzin',
       'nitú = nada',
       20, 'medium',
       'Ahora no pasa nada'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ nawán',
       '["Tlan", "Tlan nawán", "Tlan nawan"]',
       null,
       'neza',
       'tlan = bien',
       20, 'medium',
       'Estará bien, mejorará'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 4;

-- nivel 1 · unidad 5: cómo me siento
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Duele',
       '["Sipán"]',
       '["Sipama kimpán", "Sipán", "Akit niklhkaaka", "Katawila"]',
       'tonatiuh',
       'Sipán significa duele',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Está triste',
       '["Lakgaputsá"]',
       '["Puntsú puntsú min", "Lakgaputsá", "Lonkga", "Akatunu sipán kinkuxmún"]',
       'xochitl',
       'Lakgaputsá significa está triste',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tiene miedo',
       '["Jikwán"]',
       '["Ninikapít, u katát", "Lonkga", "Jikwán", "Akit niklhkaaka"]',
       'aquetzalli',
       'Jikwán significa tiene miedo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Le da frío, tiene frío',
       '["Lonkga"]',
       '["Akatunu sipán kinkuxmún", "Chalí chalí", "Akit niklhkaaka", "Lonkga"]',
       'yohualli',
       'Lonkga significa le da frío, tiene frío',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Sipán ______',
       '["ixpokgo", "Sipán ixpokgo", "Sipan ixpokgo"]',
       null,
       'citlali',
       'Sipán ixpokgo: le duele el estómago',
       20, 'medium',
       'Le duele el estómago'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Akatunu ______ kinkuxmún',
       '["sipán", "Akatunu sipán kinkuxmún", "sipan", "Akatunu sipan kinkuxmun"]',
       null,
       'coltzin',
       'sipán = duele',
       20, 'medium',
       'A veces me duele el pecho'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 5;

-- nivel 1 · unidad 6: conversación básica
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo vivo cerca',
       '["Akit klama lakatsú"]',
       '["Lichiwin", "Je, akgsanalh", "Akit klama lakatsú", "Kachikín"]',
       'neza',
       'Akit klama lakatsú: akit (yo) + klama (vivo (k- = yo)) + lakatsú (cerca)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pueblo, ciudad',
       '["Kachikín"]',
       '["Kachikín", "¿Niku pimpat?", "Lichiwin", "¿Tiku xla?"]',
       'tonatiuh',
       'Kachikín significa pueblo, ciudad',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lengua, idioma',
       '["Lichiwin"]',
       '["Lichiwin", "Kilachi chu tungán alh", "Kachikín", "Tutunakú"]',
       'xochitl',
       'Lichiwin significa lengua, idioma',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Totonaco (pueblo y lengua)',
       '["Tutunakú"]',
       '["Kama paxialhnán nakkachikín", "Akit klama lakatsú", "Tutunakú", "Xla"]',
       'aquetzalli',
       'Tutunakú significa totonaco (pueblo y lengua)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '¿Niku ______?',
       '["lapat", "¿Niku lapat?"]',
       null,
       'yohualli',
       'lapat = vives',
       20, 'medium',
       '¿Dónde vives?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ kama',
       '["Makgat", "Makgat kama"]',
       null,
       'citlali',
       'makgat = lejos',
       20, 'medium',
       'Voy lejos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 1 and u.unit_num = 6;

-- nivel 2 · unidad 1: pronombres
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nosotros (somos)',
       '["Akín"]',
       '["Ja, nikkgaxmatli tu wanti", "Wixín", "Akín", "Akín kskujáw"]',
       'coltzin',
       'Akín significa nosotros (somos)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ustedes (son)',
       '["Wixín"]',
       '["Wixín", "Akín", "Akit kskuja", "Xla"]',
       'neza',
       'Wixín significa ustedes (son)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ellos, ellas (son)',
       '["Xlakán"]',
       '["Xlakán taskuja", "Chi nitú laj", "Akín skujáw", "Xlakán"]',
       'tonatiuh',
       'Xlakán significa ellos, ellas (son)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Él, ella trabaja',
       '["Xla skuja"]',
       '["Wix", "Xla skuja", "Xlakán", "Akit kskuja"]',
       'xochitl',
       'Xla skuja: xla (él, ella) + skuja (trabaja)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Akit ______',
       '["kskuja", "Akit kskuja"]',
       null,
       'aquetzalli',
       'Akit kskuja: yo trabajo',
       20, 'medium',
       'Yo trabajo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ taskuja',
       '["Xlakán", "Xlakán taskuja", "Xlakan", "Xlakan taskuja"]',
       null,
       'yohualli',
       'xlakán = ellos, ellas',
       20, 'medium',
       'Ellos, ellas trabajan'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 1;

-- nivel 2 · unidad 2: la familia
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Madre',
       '["Tse"]',
       '["Tse", "Kamanán", "Kam", "Akit kskuja"]',
       'citlali',
       'Tse significa madre',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Padre',
       '["Tikú"]',
       '["Kintsé xkgatma", "Tse", "Puntsú puntsú min", "Tikú"]',
       'coltzin',
       'Tikú significa padre',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hijo, hija',
       '["Kam"]',
       '["Kam", "Akit chixkú", "Kamanán", "Tikú"]',
       'neza',
       'Kam significa hijo, hija',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi mujer, mi esposa',
       '["Kimpuskát"]',
       '["Xla skuja", "Kamanán", "Kimpuskát", "Tse"]',
       'tonatiuh',
       'Kimpuskát: kim- (mi) + puskát (mujer)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kintsé ______',
       '["xkgatma", "Kintsé xkgatma", "Kintse xkgatma"]',
       null,
       'xochitl',
       'xkgatma = está acarreando agua',
       20, 'medium',
       'Mi madre está acarreando agua'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kinkamanankán ______ takgamanán',
       '["snon", "Kinkamanankán snon takgamanán", "Kinkamanankan snon takgamanan"]',
       null,
       'aquetzalli',
       'snon = mucho',
       20, 'medium',
       'Nuestros hijos juegan mucho'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 2;

-- nivel 2 · unidad 3: hermanos, abuelos y tíos
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mi hermano',
       '["Kintakám"]',
       '["Napa", "Tatita", "Xlakán taskuja", "Kintakám"]',
       'yohualli',
       'Kintakám: kin- (mi) + takám (hermano)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hermano menor',
       '["Tojó"]',
       '["¿Wila?", "Tojó", "Tsiyuna", "Kintakám"]',
       'citlali',
       'Tojó significa hermano menor',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Abuelo',
       '["Tatita"]',
       '["Sipama kimpán", "Tatita", "Tojó", "Kintakám"]',
       'coltzin',
       'Tatita significa abuelo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Abuela',
       '["Tsiyuna"]',
       '["Tatita", "¿Niku pimpat?", "Kintakám", "Tsiyuna"]',
       'neza',
       'Tsiyuna significa abuela',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ju''ú ______ kinapa',
       '["wi", "Ju''ú wi kinapa", "Ju''u wi kinapa"]',
       null,
       'tonatiuh',
       'wi = está, vive',
       20, 'medium',
       'Aquí vive (está) mi tía'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kinkuku ______ chikinán',
       '["ama", "Kinkuku ama chikinán", "Kinkuku ama chikinan"]',
       null,
       'xochitl',
       'ama = va a',
       20, 'medium',
       'Mi tío va a construir casa'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 3;

-- nivel 2 · unidad 4: personas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Muchacho',
       '["Kgawasa"]',
       '["Kgawasa", "Akatunu sipán kinkuxmún", "Skgata", "Tsumát"]',
       'aquetzalli',
       'Kgawasa significa muchacho',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Muchacha',
       '["Tsumát"]',
       '["Aktsú kgawasa", "Skgata", "Tsumát", "¿Niku lapat?"]',
       'yohualli',
       'Tsumát significa muchacha',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Niño, criatura, bebé',
       '["Skgata"]',
       '["Skgata", "Kgoló", "Aktsú tsumát", "Kama paxialhnán nakkachikín"]',
       'citlali',
       'Skgata significa niño, criatura, bebé',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Anciano, viejo',
       '["Kgoló"]',
       '["Katanu", "Skgata", "Puskát", "Kgoló"]',
       'coltzin',
       'Kgoló significa anciano, viejo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Aktsú ______',
       '["kgawasa", "Aktsú kgawasa", "Aktsu kgawasa"]',
       null,
       'neza',
       'kgawasa = muchacho',
       20, 'medium',
       'Niño'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tsumát',
       '["Aktsú", "Aktsú tsumát", "Aktsu", "Aktsu tsumat"]',
       null,
       'tonatiuh',
       'aktsú = chica',
       20, 'medium',
       'Niña'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 4;

-- nivel 2 · unidad 5: cómo es
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Bonito, hermoso',
       '["Lan"]',
       '["Lan", "Lanka", "Lhman tijya", "Stachalí"]',
       'xochitl',
       'Lan significa bonito, hermoso',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Grande',
       '["Lanka"]',
       '["Lan", "Kilachi chu tungán alh", "Lanka xla kakilhtamakú", "Lanka"]',
       'aquetzalli',
       'Lanka significa grande',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Chico, pequeño, poco',
       '["Aktsú"]',
       '["Namá chiki sasti", "Akit klama lakatsú", "Lhman tijya", "Aktsú"]',
       'yohualli',
       'Aktsú significa chico, pequeño, poco',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nuevo',
       '["Sasti"]',
       '["Lan", "Sasti", "Aktsú", "Kgalhén"]',
       'citlali',
       'Sasti significa nuevo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tijya',
       '["Lhman", "Lhman tijya"]',
       null,
       'coltzin',
       'lhman = largo',
       20, 'medium',
       'Camino largo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Namá chiki ______',
       '["sasti", "Namá chiki sasti", "Nama chiki sasti"]',
       null,
       'neza',
       'sasti = nueva',
       20, 'medium',
       'Esa casa está nueva'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 5;

-- nivel 2 · unidad 6: los colores
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Blanco',
       '["Sakgakga"]',
       '["Tsitsekge puklhni", "Smukuku kuxi", "Aktsú kgawasa", "Sakgakga"]',
       'tonatiuh',
       'Sakgakga significa blanco',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Rojo',
       '["Tsutsokgo"]',
       '["¿Tiku xla?", "Sakgakga", "Tsutsokgo", "Smukuku kuxi"]',
       'xochitl',
       'Tsutsokgo significa rojo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Amarillo',
       '["Smukuku"]',
       '["Kinkamanankán snon takgamanán", "Tsitsekge", "Smukuku", "Xtakni"]',
       'aquetzalli',
       'Smukuku significa amarillo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Verde',
       '["Xtakni"]',
       '["Wix kapít, katlawa litlán", "Sakgakga", "Tsitsekge puklhni", "Xtakni"]',
       'yohualli',
       'Xtakni significa verde',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ kuxi',
       '["Smukuku", "Smukuku kuxi"]',
       null,
       'citlali',
       'smukuku = amarillo',
       20, 'medium',
       'Maíz amarillo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ puklhni',
       '["Tsitsekge", "Tsitsekge puklhni"]',
       null,
       'coltzin',
       'tsitsekge = negro',
       20, 'medium',
       'Nube negra'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 2 and u.unit_num = 6;

-- nivel 3 · unidad 1: preguntas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Qué?, ¿qué cosa?',
       '["¿Tuku?"]',
       '["¿Nikulá?", "¿Tiku milh chi?", "Akit niklhkaaka", "¿Tuku?"]',
       'neza',
       '¿Tuku? significa ¿qué?, ¿qué cosa?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Quién?',
       '["¿Tiku?"]',
       '["Kam", "¿Niku?", "¿Tiku?", "¿Tiku milh chi?"]',
       'tonatiuh',
       '¿Tiku? significa ¿quién?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Dónde?, ¿a dónde?',
       '["¿Niku?"]',
       '["¿Tiku?", "¿Niku?", "Tlen", "¿Kxniku?"]',
       'xochitl',
       '¿Niku? significa ¿dónde?, ¿a dónde?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cuándo?',
       '["¿Kxniku?"]',
       '["¿Tiku milh chi?", "¿Niku?", "¿Kxniku?", "Akatunu sipán kinkuxmún"]',
       'aquetzalli',
       '¿Kxniku? significa ¿cuándo?',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '¿Tiku ______ chi?',
       '["milh", "¿Tiku milh chi?"]',
       null,
       'yohualli',
       'milh = vino (-lh = pasado)',
       20, 'medium',
       '¿Quién vino ahora?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '¿Tuku ______?',
       '["lakaskina", "¿Tuku lakaskina?"]',
       null,
       'citlali',
       'lakaskina = deseas, quieres',
       20, 'medium',
       '¿Qué deseas?, ¿qué quieres?'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 1;

-- nivel 3 · unidad 2: números del 1 al 6
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dos',
       '["Akgtúy"]',
       '["Akgtúy", "Kilachi chu tungán alh", "Akgchaxán", "Akgtutu kata"]',
       'coltzin',
       'Akgtúy: akg- (cosa entera) + túy (dos)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cuatro',
       '["Akgtati"]',
       '["Akgtúm", "Akgtati", "Lan", "Akgtúm kilhtamakú"]',
       'neza',
       'Akgtati: akg- (cosa entera) + tati (cuatro)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cinco',
       '["Akgkitsis"]',
       '["Akgkitsis", "Akgtutu", "Tse", "Akgtúm kilhtamakú"]',
       'tonatiuh',
       'Akgkitsis: akg- (cosa entera) + kitsis (cinco)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Seis',
       '["Akgchaxán"]',
       '["Akgtúm kilhtamakú", "Puntsú puntsú min", "Akgtutu", "Akgchaxán"]',
       'xochitl',
       'Akgchaxán: akg- (cosa entera) + chaxán (seis)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ kilhtamakú',
       '["Akgtúm", "Akgtúm kilhtamakú", "Akgtum", "Akgtum kilhtamaku"]',
       null,
       'aquetzalli',
       'akgtúm = uno',
       20, 'medium',
       'Un día, un período'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ kata',
       '["Akgtutu", "Akgtutu kata"]',
       null,
       'yohualli',
       'akgtutu = tres',
       20, 'medium',
       'Tres años'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 2;

-- nivel 3 · unidad 3: números del 7 al 20
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Siete',
       '["Akgtujún"]',
       '["Akgtujún", "Sipama kimpán", "Akgnajatsa kgalhwat", "Akgkáw"]',
       'citlali',
       'Akgtujún: akg- (cosa entera) + tujún (siete)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ocho',
       '["Akgtsayán"]',
       '["Akgnajatsa", "Akgtsayán", "Akgpuxám", "Tlen"]',
       'coltzin',
       'Akgtsayán: akg- (cosa entera) + tsayán (ocho)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Diez',
       '["Akgkáw"]',
       '["Akgkáw", "Walh akgtujún laxix", "Akgkáw chichiní", "Akgtutu kata"]',
       'neza',
       'Akgkáw: akg- (cosa entera) + káw (diez)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Veinte',
       '["Akgpuxám"]',
       '["Akgkáw", "Akgpuxám", "Akit niklhkaaka", "Akgkáw chichiní"]',
       'tonatiuh',
       'Akgpuxám: akg- (cosa entera) + puxám (veinte)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ kgalhwat',
       '["Akgnajatsa", "Akgnajatsa kgalhwat"]',
       null,
       'xochitl',
       'akgnajatsa = nueve',
       20, 'medium',
       'Nueve huevos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Walh ______ laxix',
       '["akgtujún", "Walh akgtujún laxix", "akgtujun", "Walh akgtujun laxix"]',
       null,
       'aquetzalli',
       'akgtujún = siete',
       20, 'medium',
       'Se comió siete naranjas'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 3;

-- nivel 3 · unidad 4: contar personas y cosas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Un muchacho',
       '["Chatúm kgawasa"]',
       '["Stalh tantúy chawilá", "Akgstúm wi kgalhwat", "Chatúm kgawasa", "Kaní"]',
       'yohualli',
       'Chatúm kgawasa: cha- (persona) + túm (uno) + kgawasa (muchacho)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Una piedra',
       '["Akgtúm chiwix"]',
       '["Tlan nawán", "Chatúm kgawasa", "Akgtúm chiwix", "Puntúm xwati"]',
       'citlali',
       'Akgtúm chiwix: akgtúm (uno (cosa)) + chiwix (piedra)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dos ollas',
       '["Patúy tlamunk"]',
       '["Akgtúm chiwix", "Patúy tlamunk", "Puntúm xwati", "Tikú"]',
       'coltzin',
       'Patúy tlamunk: pa- (objeto cilíndrico) + túy (dos) + tlamunk (olla)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Un metate',
       '["Puntúm xwati"]',
       '["¿Tiku?", "Chatúm kgawasa", "Stalh tantúy chawilá", "Puntúm xwati"]',
       'neza',
       'Puntúm xwati: pun- (objeto) + túm (uno) + xwati (metate)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Patúy ______',
       '["tlamunk", "Patúy tlamunk", "Patuy tlamunk"]',
       null,
       'tonatiuh',
       'tlamunk = olla',
       20, 'medium',
       'Dos ollas'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tantúm tsitsekge ______',
       '["mistun", "Tantúm tsitsekge mistun", "Tantum tsitsekge mistun"]',
       null,
       'xochitl',
       'mistun = gato',
       20, 'medium',
       'Un gato negro'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 4;

-- nivel 3 · unidad 5: en el mercado
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mercado',
       '["Litamáw"]',
       '["Litamáw", "¿Nikulá txtapálh?", "Sta tantúm paxni", "Akgkáw chichiní"]',
       'aquetzalli',
       'Litamáw significa mercado',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lo compra',
       '["Tamawá"]',
       '["Tuku sta kinkumpali", "¿Tiku?", "Sta tantúm paxni", "Tamawá"]',
       'yohualli',
       'Tamawá significa lo compra',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tienda',
       '["Pustan"]',
       '["¿Nikulá txtapálh?", "Tatita", "Pustan", "Kama tamawanán naklitamáw"]',
       'citlali',
       'Pustan significa tienda',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       '¿Cuánto vale?',
       '["¿Nikulá txtapálh?"]',
       '["¿Nikulá txtapálh?", "Kama tamawanán naklitamáw", "Ktamawalh putúm lhakgat", "Chi nitú laj"]',
       'coltzin',
       '¿Nikulá txtapálh?: nikulá (cuánto) + txtapálh (vale (xtapálh = precio))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Sta tantúm ______',
       '["paxni", "Sta tantúm paxni", "Sta tantum paxni"]',
       null,
       'neza',
       'paxni = puerco',
       20, 'medium',
       'Vende un puerco'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tuku ______ kinkumpali',
       '["sta", "Tuku sta kinkumpali"]',
       null,
       'tonatiuh',
       'sta = vende',
       20, 'medium',
       'Qué vende mi compadre'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 5;

-- nivel 3 · unidad 6: pedir cosas
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dame, entrégamelo',
       '["Kimaxki"]',
       '["Kimaxki", "Kiwani tuku lakpuwana", "Kimasakwani kgantúm lítsokgni", "¿Tuku lakaskina?"]',
       'xochitl',
       'Kimaxki: ki- (a mí) + maxki (se lo entrega, le da)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dime, avísame',
       '["Kiwani"]',
       '["Kiwani", "U wi minkapsnat", "Kaskgoyu minkantila", "Kama paxialhnán nakkachikín"]',
       'aquetzalli',
       'Kiwani: ki- (a mí) + wani (dile)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Busca tu ropa',
       '["Kaputsa milhakgat"]',
       '["Kaskgoyu minkantila", "Kimaxki", "¿Niku?", "Kaputsa milhakgat"]',
       'yohualli',
       'Kaputsa milhakgat: ka- (mandato) + putsa (busca) + mi- (tu) + lhakgat (ropa)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cierra tu puerta',
       '["Kamalakchawa mimpuwilhta"]',
       '["U wi minkapsnat", "Kamalakchawa mimpuwilhta", "Ja, nikkgaxmatli tu wanti", "Kimasakwani kgantúm lítsokgni"]',
       'citlali',
       'Kamalakchawa mimpuwilhta: ka- (mandato) + malakchawa (cierra) + mim- (tu) + puwilhta (puerta)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kaputsa ______',
       '["milhakgat", "Kaputsa milhakgat"]',
       null,
       'coltzin',
       'Kaputsa milhakgat: busca tu ropa',
       20, 'medium',
       'Busca tu ropa'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'U wi ______',
       '["minkapsnat", "U wi minkapsnat"]',
       null,
       'neza',
       'U wi minkapsnat: aquí está tu papel',
       20, 'medium',
       'Aquí está tu papel'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 3 and u.unit_num = 6;

-- nivel 4 · unidad 1: hoy, mañana, ayer
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hoy, ahora',
       '["Chi"]',
       '["Kgotán", "Chi", "Tatita", "Wixín natanatit chalí"]',
       'tonatiuh',
       'Chi significa hoy, ahora',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ayer',
       '["Kgotán"]',
       '["¿Tuku?", "Kgotán", "Tuxama", "Wixín natanatit chalí"]',
       'xochitl',
       'Kgotán significa ayer',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pasado mañana',
       '["Tuxama"]',
       '["Akgkáw chichiní", "Xla kintachiwinalh kgotán", "Kgotán", "Tuxama"]',
       'aquetzalli',
       'Tuxama significa pasado mañana',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ahora mismo',
       '["Chi tungán"]',
       '["Sipán ixpokgo", "Xla kintachiwinalh kgotán", "Chi", "Chi tungán"]',
       'yohualli',
       'Chi tungán: chi (ahora) + tungán (luego, mismo)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Chi, ______ skuja',
       '["kama", "Chi, kama skuja"]',
       null,
       'citlali',
       'kama = voy a',
       20, 'medium',
       'Ahora, voy a trabajar'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Xla kintachiwinalh ______',
       '["kgotán", "Xla kintachiwinalh kgotán", "kgotan", "Xla kintachiwinalh kgotan"]',
       null,
       'coltzin',
       'kgotán = ayer',
       20, 'medium',
       '(él, ella) habló conmigo ayer'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 1;

-- nivel 4 · unidad 2: lo que hago (presente)
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo como',
       '["Kwayán"]',
       '["Chatúm chixkú skujma", "Kway chaw", "Kwayán", "Akín kkgalhtawakgayáw"]',
       'neza',
       'Kwayán: k- (yo) + wayán (come)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo hablo',
       '["Kchiwinán"]',
       '["Tsumát", "Chiwinán", "Xlakán takgalhtawakgá", "Kchiwinán"]',
       'tonatiuh',
       'Kchiwinán: k- (yo) + chiwinán (habla)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Habla (él, ella)',
       '["Chiwinán"]',
       '["Kway chaw", "Xlakán takgalhtawakgá", "Chiwinán", "Akatunu sipán kinkuxmún"]',
       'xochitl',
       'Chiwinán significa habla (él, ella)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Él, ella estudia o lee',
       '["Xla kgalhtawakgá"]',
       '["Akgnajatsa", "Akit kkgalhtawakgá", "Akín kkgalhtawakgayáw", "Xla kgalhtawakgá"]',
       'aquetzalli',
       'Xla kgalhtawakgá: xla (él, ella) + kgalhtawakgá (estudia, lee)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kway ______',
       '["chaw", "Kway chaw"]',
       null,
       'yohualli',
       'chaw = tortilla',
       20, 'medium',
       'Yo como tortilla'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Xla ______',
       '["kgalhtawakgá", "Xla kgalhtawakgá", "kgalhtawakga", "Xla kgalhtawakga"]',
       null,
       'citlali',
       'kgalhtawakgá = estudia, lee',
       20, 'medium',
       'Él, ella estudia o lee'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 2;

-- nivel 4 · unidad 3: lo que hice (pasado)
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo comí',
       '["Kwayalh"]',
       '["Kchiwinalh", "Chi tungán", "Xla kgalhtawakgalh", "Kwayalh"]',
       'coltzin',
       'Kwayalh: k- (yo) + wayán (come) + -lh (pasado)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo me dormí',
       '["Klhtatalh"]',
       '["Wakg tamilh", "Kwayalh", "Klhtatalh", "Tlan nawán"]',
       'neza',
       'Klhtatalh: k- (yo) + lhtatá (duerme) + -lh (pasado)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo hablé',
       '["Kchiwinalh"]',
       '["Kchiwinalh", "Kamanán", "Xla kgalhtawakgalh", "Wakg tamilh"]',
       'tonatiuh',
       'Kchiwinalh: k- (yo) + chiwinán (habla) + -lh (pasado)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Él, ella estudió o leyó',
       '["Xla kgalhtawakgalh"]',
       '["Xlakán takgalhtawakgalh", "Ktamawalh putúm lhakgat", "Xla kgalhtawakgalh", "Wakg tamilh"]',
       'xochitl',
       'Xla kgalhtawakgalh: xla (él, ella) + kgalhtawakgá (estudia) + -lh (pasado)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kwalh ______',
       '["pin", "Kwalh pin"]',
       null,
       'aquetzalli',
       'pin = chile',
       20, 'medium',
       'Yo comí chile'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ tamilh',
       '["Wakg", "Wakg tamilh"]',
       null,
       'yohualli',
       'wakg = todos',
       20, 'medium',
       'Todos vinieron'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 3;

-- nivel 4 · unidad 4: lo que haré (futuro)
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo comeré',
       '["Nakwayán"]',
       '["Nakwayán", "Akit nakkgalhtawakgá", "Akgtujún", "Xla ama skuja chi"]',
       'citlali',
       'Nakwayán: na- (futuro) + k- (yo) + wayán (come)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tú dormirás',
       '["Nalhtataya"]',
       '["Nalhtataya", "Akit klama lakatsú", "Nachiwinán", "Xlakán ta''amana taskuja"]',
       'coltzin',
       'Nalhtataya: na- (futuro) + lhtatá (duerme) + -ya (tú)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hablará (él, ella)',
       '["Nachiwinán"]',
       '["Xlakán ta''amana taskuja", "¿Niku lapat?", "Nachiwinán", "Nakwayán"]',
       'neza',
       'Nachiwinán: na- (futuro) + chiwinán (habla)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Yo estudiaré o leeré',
       '["Akit nakkgalhtawakgá"]',
       '["Akit nakkgalhtawakgá", "Xla ama skuja chi", "Kimasakwani kgantúm lítsokgni", "Nakwayán"]',
       'tonatiuh',
       'Akit nakkgalhtawakgá: akit (yo) + na- (futuro) + k- (yo) + kgalhtawakgá (estudia)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Akit kama skuja ______',
       '["chalí", "Akit kama skuja chalí", "chali", "Akit kama skuja chali"]',
       null,
       'xochitl',
       'chalí = mañana',
       20, 'medium',
       'Yo voy a trabajar mañana'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Xla ______ skuja chi',
       '["ama", "Xla ama skuja chi"]',
       null,
       'aquetzalli',
       'ama = va a',
       20, 'medium',
       'Él va a trabajar ahora'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 4;

-- nivel 4 · unidad 5: el tiempo (clima)
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Llueve',
       '["Senán"]',
       '["Kgoló", "Snon chichinán", "Senán", "Akxni amaj senán jilí"]',
       'yohualli',
       'Senán significa llueve',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Lluvia',
       '["Sen"]',
       '["Snon chichinán", "Sen", "Sipán ixpokgo", "Senán"]',
       'citlali',
       'Sen significa lluvia',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hace calor',
       '["Lhkaknán"]',
       '["Lhkaknán", "Akxni amaj senán jilí", "Xlakán taskuja", "Snon chichinán"]',
       'coltzin',
       'Lhkaknán significa hace calor',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Hace viento',
       '["Unán"]',
       '["Sen", "Chi swank wi akgapún", "Lonkga", "Unán"]',
       'neza',
       'Unán significa hace viento',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Snon ______',
       '["senanít", "Snon senanít", "senanit", "Snon senanit"]',
       null,
       'tonatiuh',
       'senanít = ha llovido',
       20, 'medium',
       'Ha llovido mucho'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ chichinán',
       '["Snon", "Snon chichinán", "Snon chichinan"]',
       null,
       'xochitl',
       'snon = mucho',
       20, 'medium',
       'Hace mucho sol'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 5;

-- nivel 4 · unidad 6: días, meses y años
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Sol, día',
       '["Chichiní"]',
       '["Ixpapá enero", "Chichiní", "Kata", "Jikwán"]',
       'aquetzalli',
       'Chichiní significa sol, día',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Noche',
       '["Tsisní"]',
       '["Chichiní", "Nalhtataya", "Kata", "Tsisní"]',
       'yohualli',
       'Tsisní significa noche',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mediodía',
       '["Tastunut"]',
       '["Akgtsayán", "Tastunut", "Kata kata", "Chichiní"]',
       'citlali',
       'Tastunut significa mediodía',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Año',
       '["Kata"]',
       '["Akit kkgalhtawakgalh", "Ixpapá enero", "Kata", "Chichiní"]',
       'coltzin',
       'Kata significa año',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ixpapá ______',
       '["enero", "Ixpapá enero", "Ixpapa enero"]',
       null,
       'neza',
       'enero = enero',
       20, 'medium',
       'Mes de enero'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ papá',
       '["Akgchaxán", "Akgchaxán papá", "Akgchaxan", "Akgchaxan papa"]',
       null,
       'tonatiuh',
       'akgchaxán = seis',
       20, 'medium',
       'Seis meses'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 4 and u.unit_num = 6;

-- nivel 5 · unidad 1: la comida
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Tortilla',
       '["Chaw"]',
       '["Liwa", "Chaw", "Tse", "Pin"]',
       'xochitl',
       'Chaw significa tortilla',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Carne',
       '["Liwa"]',
       '["Liwa", "Kgama mintawá", "Aktsú kgawasa", "Stapu"]',
       'aquetzalli',
       'Liwa significa carne',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Frijol',
       '["Stapu"]',
       '["Stapu", "Kintsé xkgatma", "Pin", "Chaw"]',
       'yohualli',
       'Stapu significa frijol',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Maíz',
       '["Kuxi"]',
       '["Kuxi", "Stapu", "Xlakán taskuja", "Tlan kawáyanti, lakgasú"]',
       'citlali',
       'Kuxi significa maíz',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ mintawá',
       '["Kgama", "Kgama mintawá", "Kgama mintawa"]',
       null,
       'coltzin',
       'kgama = sabroso',
       20, 'medium',
       'Está sabrosa tu comida'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tlan ______, lakgasú',
       '["kawáyanti", "Tlan kawáyanti, lakgasú", "kawayanti", "Tlan kawayanti, lakgasu"]',
       null,
       'neza',
       'kawáyanti = come (tú)',
       20, 'medium',
       'Come bien, despacio'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 1;

-- nivel 5 · unidad 2: en la cocina
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Nixtamal',
       '["Kgawit"]',
       '["Tlamunk", "Tsitsekge puklhni", "Kgawit", "Kama swakgá kimpín"]',
       'tonatiuh',
       'Kgawit significa nixtamal',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Metate',
       '["Xwati"]',
       '["Kinapa xtakganama", "Kgawit", "Xwati", "Tlan nawán"]',
       'xochitl',
       'Xwati significa metate',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Comal',
       '["Palhka"]',
       '["Palhka", "Tikú", "Xwati", "Tlamunk"]',
       'aquetzalli',
       'Palhka significa comal',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Olla de barro',
       '["Tlamunk"]',
       '["Kinapa xtakganama", "Wix kapít, katlawa litlán", "Tlamunk", "Kamachichi mincháw wajá jalanat"]',
       'yohualli',
       'Tlamunk significa olla de barro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kama swakgá ______',
       '["kimpín", "Kama swakgá kimpín", "kimpin", "Kama swakga kimpin"]',
       null,
       'citlali',
       'Kama swakgá kimpín: voy a moler mi chile',
       20, 'medium',
       'Voy a moler mi chile'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Tamá palhka ______',
       '["chichi", "Tamá palhka chichi", "Tama palhka chichi"]',
       null,
       'coltzin',
       'chichi = caliente',
       20, 'medium',
       'Ese comal está caliente'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 2;

-- nivel 5 · unidad 3: la milpa y el trabajo
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Milpa, sementera',
       '["Katakuxtu"]',
       '["Katakuxtu", "Chalhkatná", "Paxkatkatsini", "Akit ikmakgtakgalha kintaskujut"]',
       'neza',
       'Katakuxtu significa milpa, sementera',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Siembra (él, ella)',
       '["Chan"]',
       '["Lucas chan kuxi kata kata", "Xlakán", "Chan", "Kuxtú"]',
       'tonatiuh',
       'Chan significa siembra (él, ella)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Trabaja (él, ella)',
       '["Skuja"]',
       '["Liwa", "Skuja", "Katakuxtu", "Akit ikmakgtakgalha kintaskujut"]',
       'xochitl',
       'Skuja significa trabaja (él, ella)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Limpia la milpa de hierba mala, escarda',
       '["Kuxtú"]',
       '["Akit kkgalhtawakgalh", "Chan", "Kuxtú", "Chalhkatná"]',
       'aquetzalli',
       'Kuxtú significa limpia la milpa de hierba mala, escarda',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Lucas ______ kuxi kata kata',
       '["chan", "Lucas chan kuxi kata kata"]',
       null,
       'yohualli',
       'chan = siembra',
       20, 'medium',
       'Lucas siembra maíz cada año'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Akit ikmakgtakgalha ______',
       '["kintaskujut", "Akit ikmakgtakgalha kintaskujut"]',
       null,
       'citlali',
       'Akit ikmakgtakgalha kintaskujut: yo cuido mi trabajo',
       20, 'medium',
       'Yo cuido mi trabajo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 3;

-- nivel 5 · unidad 4: el cuerpo
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cabeza',
       '["Akgxakga"]',
       '["Xla ama skuja chi", "Akgxakga", "Sipán kilakán", "Takgén"]',
       'coltzin',
       'Akgxakga significa cabeza',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Pie',
       '["Tujún"]',
       '["Kilhni", "Sipán kilakán", "Aktsú kgawasa", "Tujún"]',
       'neza',
       'Tujún significa pie',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ojo',
       '["Lakgastapu"]',
       '["Wakg tamilh", "Tujún", "Kilhni", "Lakgastapu"]',
       'tonatiuh',
       'Lakgastapu: lakga- (cara) + stapu (frijol (ojo))',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Boca',
       '["Kilhni"]',
       '["Akgtujún", "Lakgastapu", "Takgén", "Kilhni"]',
       'xochitl',
       'Kilhni significa boca',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ix______',
       '["makán", "Ixmakán", "makan", "Ixmakan"]',
       null,
       'aquetzalli',
       'makán = mano',
       20, 'medium',
       'Su mano'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Sipán ______',
       '["kilakán", "Sipán kilakán", "kilakan", "Sipan kilakan"]',
       null,
       'yohualli',
       'Sipán kilakán: me duele la cara',
       20, 'medium',
       'Me duele la cara'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 4;

-- nivel 5 · unidad 5: el agua y el baño
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Agua',
       '["Chuchut"]',
       '["Wixín natanatit chalí", "Chuchut", "Paxa", "Kama xkgatnán"]',
       'citlali',
       'Chuchut significa agua',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Se baña',
       '["Paxa"]',
       '["Xlakán", "Paxa", "Chuchut chichi", "Kama kgota aktsú minchuchut"]',
       'coltzin',
       'Paxa significa se baña',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Voy a acarrear agua',
       '["Kama xkgatnán"]',
       '["Kama xkgatnán", "Chuchut chichi", "Kuxi", "Kama paxa nak xakga"]',
       'neza',
       'Kama xkgatnán: kama (voy a) + xkgatnán (acarrea agua)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'El agua está fría',
       '["Chuchut kgawiwi"]',
       '["Chuchut kgawiwi", "Kama paxa nak xakga", "Nak puxkga ikxkgatnanáw", "¿Tiku xla?"]',
       'tonatiuh',
       'Chuchut kgawiwi: chuchut (agua) + kgawiwi (fría)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Chuchut ______',
       '["kgawiwi", "Chuchut kgawiwi"]',
       null,
       'xochitl',
       'kgawiwi = fría',
       20, 'medium',
       'El agua está fría'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kama ______ nak xakga',
       '["paxa", "Kama paxa nak xakga"]',
       null,
       'aquetzalli',
       'paxa = se baña',
       20, 'medium',
       'Me voy a bañar en temascal'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 5;

-- nivel 5 · unidad 6: en el pueblo
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Doctor, curandero',
       '["Kuchiná"]',
       '["Akgkitsis", "Kama taktá", "Kuchiná", "Ju''ú kpulatamán wi chatúm kuchiná"]',
       'yohualli',
       'Kuchiná significa doctor, curandero',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Calle',
       '["Xulalh"]',
       '["Ixpapá enero", "Kama tajú nan karru", "Kama chalí nak putamakgáxtokgni", "Xulalh"]',
       'citlali',
       'Xulalh significa calle',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Voy a bajar',
       '["Kama taktá"]',
       '["Kama taktá", "Kiwani tuku lakpuwana", "Kuchiná", "Kama chalí nak putamakgáxtokgni"]',
       'coltzin',
       'Kama taktá: kama (voy a) + taktá (baja)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Van a tocar los músicos',
       '["Ta''amana tatlakgnán tlakgnanín"]',
       '["Lichiwin", "Ta''amana tatlakgnán tlakgnanín", "Kama taktá", "Pedro tlan lhakganán akxni an nakkachikín"]',
       'neza',
       'Ta''amana tatlakgnán tlakgnanín: ta''amana (van a) + tatlakgnán (tocan (ta- = ellos)) + tlakgnanín (músicos)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Kama ______',
       '["taktá", "Kama taktá", "takta", "Kama takta"]',
       null,
       'tonatiuh',
       'taktá = baja',
       20, 'medium',
       'Voy a bajar'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ta''amana tatlakgnán ______',
       '["tlakgnanín", "Ta''amana tatlakgnán tlakgnanín", "tlakgnanin", "Ta''amana tatlakgnan tlakgnanin"]',
       null,
       'xochitl',
       'tlakgnanín = músicos',
       20, 'medium',
       'Van a tocar los músicos'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 5 and u.unit_num = 6;

-- nivel 6 · unidad 1: animales de la casa
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Perro',
       '["Chichí"]',
       '["Chichí", "Mistun", "Paxni", "Stachalí"]',
       'aquetzalli',
       'Chichí significa perro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Gato',
       '["Mistun"]',
       '["Xtilan", "Chi swank wi akgapún", "Kawayu", "Mistun"]',
       'yohualli',
       'Mistun significa gato',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Puerco, cerdo',
       '["Paxni"]',
       '["Paxni", "Ixchichí xkanán", "Xtilan mapinama", "Tuxama"]',
       'citlali',
       'Paxni significa puerco, cerdo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Caballo',
       '["Kawayu"]',
       '["Chichí", "Kaskgoyu minkantila", "Xtilan", "Kawayu"]',
       'coltzin',
       'Kawayu significa caballo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Ixchichí ______',
       '["xkanán", "Ixchichí xkanán", "xkanan", "Ixchichi xkanan"]',
       null,
       'neza',
       'xkanán = muerde',
       20, 'medium',
       'Su perro muerde'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 1;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       '______ mapinama',
       '["Xtilan", "Xtilan mapinama"]',
       null,
       'tonatiuh',
       'xtilan = gallina',
       20, 'medium',
       'La gallina está poniendo'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 1;

-- nivel 6 · unidad 2: animales del monte
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Venado',
       '["Juki"]',
       '["Makgasa xlama tanlhuwa juki", "Akgtúm", "Kuyuj", "Juki"]',
       'xochitl',
       'Juki significa venado',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Culebra, serpiente',
       '["Luwa"]',
       '["Nana", "Kuyuj", "Muxni", "Luwa"]',
       'aquetzalli',
       'Luwa significa culebra, serpiente',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Armadillo',
       '["Kuyuj"]',
       '["Juki", "Kuyuj", "Muxni", "¿Nikulá?"]',
       'yohualli',
       'Kuyuj significa armadillo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mono',
       '["Muxni"]',
       '["Nakkachiwixni tatanumana luwa", "Kuyuj", "Makán", "Muxni"]',
       'citlali',
       'Muxni significa mono',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Makgasa xlama tanlhuwa ______',
       '["juki", "Makgasa xlama tanlhuwa juki"]',
       null,
       'coltzin',
       'juki = venado',
       20, 'medium',
       'Antes había bastante venado'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 2;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Nakkachiwixni tatanumana ______',
       '["luwa", "Nakkachiwixni tatanumana luwa"]',
       null,
       'neza',
       'luwa = culebra',
       20, 'medium',
       'En el pedregal están las culebras'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 2;

-- nivel 6 · unidad 3: lo que me gusta
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Le gusta, lo quiere',
       '["Lakgatí"]',
       '["Akit klakgatí latamat", "Lakgatí", "Xtilan", "Je''é kgawasa lakgatí chakganán"]',
       'tonatiuh',
       'Lakgatí significa le gusta, lo quiere',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero, deseo',
       '["Klakaskín"]',
       '["Kwayamputún", "Klakaskín", "Aktsú tsumát", "Lakgatí"]',
       'xochitl',
       'Klakaskín: k- (yo) + lakaskín (quiere)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Quiero comer',
       '["Kwayamputún"]',
       '["Kwayamputún", "Sta tantúm paxni", "Namá skgata lan wayán", "Lakgatí"]',
       'aquetzalli',
       'Kwayamputún: k- (yo) + waya (come) + -putún (quiere)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Ese niño come bonito',
       '["Namá skgata lan wayán"]',
       '["Namá skgata lan wayán", "Sakaj lakgatí wa xtankgaxekg xawat", "Kamalakchawa mimpuwilhta", "Akit klakgatí latamat"]',
       'yohualli',
       'Namá skgata lan wayán: namá (ese) + skgata (niño) + lan (bonito) + wayán (come)',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Akit ______ latamat',
       '["klakgatí", "Akit klakgatí latamat", "klakgati", "Akit klakgati latamat"]',
       null,
       'citlali',
       'Akit klakgatí latamat: a mí me gusta la vida',
       20, 'medium',
       'A mí me gusta la vida'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 3;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Xla ______ tsakganán',
       '["lakgatí", "Xla lakgatí tsakganán", "lakgati", "Xla lakgati tsakganan"]',
       null,
       'coltzin',
       'lakgatí = le gusta',
       20, 'medium',
       'A ella le gusta masticar'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 3;

-- nivel 6 · unidad 4: los sabores
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Dulce',
       '["Sakgsi"]',
       '["Kgama", "E laxix xkuta", "Tatita", "Sakgsi"]',
       'neza',
       'Sakgsi significa dulce',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Salado',
       '["Skgokgo"]',
       '["Kama paxialhnán nakkachikín", "Skgokgo", "Kgama", "Xun"]',
       'tonatiuh',
       'Skgokgo significa salado',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Amargo',
       '["Xun"]',
       '["Xkuta", "Sakgsi", "Xun", "Katawila"]',
       'xochitl',
       'Xun significa amargo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Picoso, picante',
       '["Lhkaka"]',
       '["Lhkaka", "Jaé kawin snon sakgsi", "Skgokgo", "Lhkaknán"]',
       'aquetzalli',
       'Lhkaka significa picoso, picante',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Jaé kawin snon ______',
       '["sakgsi", "Jaé kawin snon sakgsi", "Jae kawin snon sakgsi"]',
       null,
       'yohualli',
       'sakgsi = dulce',
       20, 'medium',
       'Este plátano es muy dulce'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 4;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'E ______ xkuta',
       '["laxix", "E laxix xkuta"]',
       null,
       'citlali',
       'laxix = naranja',
       20, 'medium',
       'Esta naranja está agria'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 4;

-- nivel 6 · unidad 5: flores, frutas y árboles
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Flor; vainilla',
       '["Xanat"]',
       '["Jun chalí chalí tatsutsumana xanat", "Xanat", "E laxix xkuta", "Laxix"]',
       'coltzin',
       'Xanat significa flor; vainilla',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Naranja',
       '["Laxix"]',
       '["Kiwi", "Jaka", "Laxix", "Akgchaxán papá"]',
       'neza',
       'Laxix significa naranja',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Plátano',
       '["Sekgna"]',
       '["Kiwi", "Kgawasa", "Sekgna", "Xanat"]',
       'tonatiuh',
       'Sekgna significa plátano',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Árbol',
       '["Kiwi"]',
       '["Wi lhuwa sekgna", "Kiwi", "Chi laan pakglhma xanat", "¿Niku pimpat?"]',
       'xochitl',
       'Kiwi significa árbol',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Wi ______ sekgna',
       '["lhuwa", "Wi lhuwa sekgna"]',
       null,
       'aquetzalli',
       'lhuwa = mucho',
       20, 'medium',
       'Hay mucho plátano'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 5;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Chi laan pakglhma ______',
       '["xanat", "Chi laan pakglhma xanat"]',
       null,
       'yohualli',
       'xanat = vainilla',
       20, 'medium',
       'Ahora está floreando bonito la vainilla'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 5;

-- nivel 6 · unidad 6: la naturaleza
insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cielo',
       '["Akgapún"]',
       '["Sipij", "Akgapún", "Luwa", "Pupunú"]',
       'citlali',
       'Akgapún significa cielo',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Estrella',
       '["Staku"]',
       '["Pupunú", "¿Kxniku?", "Staku", "Sipij"]',
       'coltzin',
       'Staku significa estrella',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Cerro',
       '["Sipij"]',
       '["Puxkga", "Xla kgalhtawakgalh", "Staku", "Sipij"]',
       'neza',
       'Sipij significa cerro',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'multiple-choice', 'Selecciona la traducción correcta',
       'Mar',
       '["Pupunú"]',
       '["Amá staku tsutsokgo", "Akgapún", "E laxix xkuta", "Pupunú"]',
       'tonatiuh',
       'Pupunú significa mar',
       15, 'medium', null
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Amá ______ tsutsokgo',
       '["staku", "Amá staku tsutsokgo", "Ama staku tsutsokgo"]',
       null,
       'xochitl',
       'staku = estrella',
       20, 'medium',
       'Aquella estrella es roja'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 6;

insert into ct_exercises (unit_id, exercise_type, question, answer, correct_ans, options, character_ref, explanation, points, difficulty, placeholder)
select u.id, 'fill-blank', 'Completa la frase:',
       'Akxni senankgó ______ chamakgxkulit',
       '["tasí", "Akxni senankgó tasí chamakgxkulit", "tasi", "Akxni senankgo tasi chamakgxkulit"]',
       null,
       'aquetzalli',
       'tasí = se ve',
       20, 'medium',
       'Cuando termina de llover se ve el arco iris'
from ct_units u join ct_levels l on u.level_id = l.id join ct_languages la on l.language_id = la.id
where la.code = 'top' and l.level_num = 6 and u.unit_num = 6;

-- ─────────────────────────────────────────────
--  7. sistema de escritura (alfabeto de la norma INALI 2017)
-- ─────────────────────────────────────────────
insert into ct_writing_systems (language_id, system_type, system_name, description, characters, notes)
select id, 'alphabet', 'alfabeto tutunakú',
       'Norma de escritura de la lengua tutunakú (INALI 2017). Variante: totonaco de la costa (Papantla). Borrador de prueba, pendiente de validar con hablantes.',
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
        "example": "Akit"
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
        "example": "Tse"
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
        "example": "Kiwi"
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
        "example": "Tojó"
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
        "example": "Luwa"
    },
    {
        "type": "cutVowel",
        "letter": "a''",
        "pronunciation": "a + pausa",
        "syllables": {
            "a": "a''"
        },
        "example": "Ta''amana",
        "hint": "La a se corta con una pausa breve en la garganta; solo se escribe entre dos vocales"
    },
    {
        "type": "cutVowel",
        "letter": "e''",
        "pronunciation": "e + pausa",
        "syllables": {
            "e": "e''"
        },
        "example": "Je''é",
        "hint": "La e se corta con una pausa breve en la garganta; solo se escribe entre dos vocales"
    },
    {
        "type": "cutVowel",
        "letter": "u''",
        "pronunciation": "u + pausa",
        "syllables": {
            "u": "u''"
        },
        "example": "Ju''ú",
        "hint": "La u se corta con una pausa breve en la garganta; solo se escribe entre dos vocales"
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
        "example": "Juki",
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
        "example": "Kuxi"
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
        "example": "Laxix"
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
        "example": "Makán"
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
        "example": "Napa"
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
        "example": "Pin"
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
        "example": "Rankga",
        "hint": "solo en préstamos y en sonidos que imitan algo (rankga, canto del sapo)"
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
        "example": "Staku"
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
        "example": "Tikú"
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
        "example": "Wix"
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
        "example": "Xanat"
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
        "example": "Staya"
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
            "u": "chu"
        },
        "example": "Chichí"
    },
    {
        "type": "digraph",
        "letter": "kg",
        "pronunciation": "k de garganta",
        "syllables": {
            "a": "kga",
            "e": "kge",
            "i": "kgi",
            "o": "kgo",
            "u": "kgu"
        },
        "example": "Kgawasa",
        "hint": "k pronunciada atrás, en la garganta (k uvular)"
    },
    {
        "type": "digraph",
        "letter": "lh",
        "pronunciation": "l soplada",
        "syllables": {
            "a": "lha",
            "e": "lhe",
            "i": "lhi",
            "o": "lho",
            "u": "lhu"
        },
        "example": "Lhman",
        "hint": "l sin voz: se sopla el aire por los lados de la lengua"
    },
    {
        "type": "digraph",
        "letter": "tl",
        "pronunciation": "tl",
        "syllables": {
            "a": "tla",
            "e": "tle",
            "i": "tli",
            "o": "tlo",
            "u": "tlu"
        },
        "example": "Tlan",
        "hint": "un solo sonido, como en «tlapalería»"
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
            "u": "tsu"
        },
        "example": "Tsumát",
        "hint": "un solo sonido, como en «tsetse»"
    }
]',
       '["Norma de escritura de la lengua tutunakú (INALI 2017): 23 letras", "kg es una k pronunciada en la garganta: kgawasa (muchacho), kgama (sabroso)", "lh es una l soplada, sin voz: lhman (largo), lhakgat (ropa)", "ch, kg, lh, tl y ts son un solo sonido y no se separan al dividir sílabas", "x suena como sh: xanat (flor), xtilan (gallina)", "La comilla es un corte de la voz y solo va entre dos vocales: ju''ú (aquí), je''é (este)", "Se pone acento en la sílaba fuerte de las palabras agudas y esdrújulas: chichí (perro), kgalhén (saludo)", "Si no puedes escribir el acento, el curso acepta la palabra sin acento"]'
from ct_languages where code = 'top';

-- glosario en otros idiomas de la app (en | pt): nombre, descripción, notas y explicación de cada letra
insert into ct_writing_system_desc (writing_system_id, locale, system_name, description, notes, hints)
select w.id, x.locale, x.system_name, x.description, x.notes, x.hints
  from ct_writing_systems w
  join ct_languages l on l.id = w.language_id and l.code = 'top'
  cross join (values
       ('en', 'Tutunakú alphabet', 'Writing standard of the Tutunakú language (INALI 2017). Variant: Coastal Totonac (Papantla). Test draft, pending validation with speakers.',
        '["Writing standard of the Tutunakú language (INALI 2017): 23 letters", "kg is a k pronounced in the throat: kgawasa (young man), kgama (tasty)", "lh is a blown, voiceless l: lhman (long), lhakgat (clothes)", "ch, kg, lh, tl and ts are single sounds and are not split when dividing syllables", "x sounds like sh: xanat (flower), xtilan (hen)", "The quote mark is a break in the voice and only goes between two vowels: ju''ú (here), je''é (this)", "An accent marks the stressed syllable of words stressed on the last or third-to-last syllable: chichí (dog), kgalhén (greeting)", "If you can''t type the accent, the course accepts the word without it"]',
        '{"a''": "The a is cut with a brief pause in the throat; written only between two vowels", "e''": "The e is cut with a brief pause in the throat; written only between two vowels", "u''": "The u is cut with a brief pause in the throat; written only between two vowels", "j": "A soft h, like the Spanish j in «jarro» said lightly", "r": "Only in loanwords and in words that imitate a sound (rankga, a frog''s croak)", "kg": "A k pronounced far back, in the throat (uvular k)", "lh": "A voiceless l: air is blown along the sides of the tongue", "tl": "A single sound, like in «tlapalería»", "ts": "A single sound, like ts in «cats»"}'),
       ('pt', 'alfabeto tutunakú', 'Norma de escrita da língua tutunakú (INALI 2017). Variante: totonaco da costa (Papantla). Rascunho de teste, pendente de validação com falantes.',
        '["Norma de escrita da língua tutunakú (INALI 2017): 23 letras", "kg é um k pronunciado na garganta: kgawasa (rapaz), kgama (saboroso)", "lh é um l soprado, sem voz: lhman (comprido), lhakgat (roupa)", "ch, kg, lh, tl e ts são um único som e não se separam na divisão silábica", "x soa como o x de «xícara»: xanat (flor), xtilan (galinha)", "O apóstrofo é um corte da voz e só aparece entre duas vogais: ju''ú (aqui), je''é (este)", "O acento marca a sílaba forte das palavras oxítonas e proparoxítonas: chichí (cachorro), kgalhén (saudação)", "Se você não conseguir escrever o acento, o curso aceita a palavra sem ele"]',
        '{"a''": "O a é cortado com uma pausa breve na garganta; só se escreve entre duas vogais", "e''": "O e é cortado com uma pausa breve na garganta; só se escreve entre duas vogais", "u''": "O u é cortado com uma pausa breve na garganta; só se escreve entre duas vogais", "j": "Um h aspirado suave, como o j espanhol de «jarro» dito sem força", "r": "Só em empréstimos e em palavras que imitam um som (rankga, canto do sapo)", "kg": "Um k pronunciado lá atrás, na garganta (k uvular)", "lh": "Um l sem voz: o ar sai soprado pelos lados da língua", "tl": "Um único som, como em «tlapalería»", "ts": "Um único som, como o ts de «tsé-tsé»"}')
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
    where la.code = 'top' and l.level_num = 1 and u.unit_num = 1
) u
where usr.username = 'tetecuhtli';

-- ─────────────────────────────────────────────
--  9. ta_user_stats — registro inicial para el usuario demo
-- ─────────────────────────────────────────────
insert into ta_user_stats (user_id, language_id, words_learned, lessons_done, perfect_less, days_studied, best_streak, total_mins)
select usr.id, la.id, 0, 0, 0, 0, 0, 0
from ta_users usr
cross join ct_languages la
where usr.username = 'tetecuhtli' and la.code = 'top';

commit;

-- ─────────────────────────────────────────────
--  verificación
--  esperado: ct_levels 6 · ct_units 36 · ct_vocabulary 288 · ct_exercises 216 · desglose 288 · status 1 (draft)
-- ─────────────────────────────────────────────
select 'ct_levels' as tabla, count(1) as registros from ct_levels where language_id = (select id from ct_languages where code = 'top')
union all
select 'ct_units', count(1) from ct_units where level_id in (select id from ct_levels where language_id = (select id from ct_languages where code = 'top'))
union all
select 'ct_vocabulary', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'top')
union all
select 'ct_exercises', count(1) from ct_exercises where unit_id in (select u.id from ct_units u join ct_levels l on u.level_id = l.id where l.language_id = (select id from ct_languages where code = 'top'))
union all
select 'desglose', count(1) from ct_vocabulary where language_id = (select id from ct_languages where code = 'top') and breakdown is not null
union all
select 'status', case when status = 'draft' then 1 else 0 end from ct_languages where code = 'top';
