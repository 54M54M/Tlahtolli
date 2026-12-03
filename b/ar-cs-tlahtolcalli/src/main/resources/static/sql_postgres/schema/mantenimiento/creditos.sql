-- ============================================================
--  créditos de los cursos (página /creditos de la app)
--  tlahtolcalli  [postgresql]
--
--  · solo aparece quien aceptó (consent = true), con el nombre y las redes que eligió.
--  · el texto (role) dice en qué ayudó, sin entrar en detalle. la invitación a colaborar la pone la página.
--  · los correos y nombres completos no van aquí si la persona no lo pidió.
--  · enlaces sin parámetros de rastreo (?igsh=…, ?_r=…) y siempre https.
--  · re-ejecutable: borra y vuelve a crear los créditos de cada persona de este script.
--  · un curso sin créditos aparece en la página como «armado a partir de investigación».
-- ============================================================

begin;

-- ─────────────────────────────────────────────
--  zapoteco del istmo (zai, diidxazá)
-- ─────────────────────────────────────────────
delete from ct_credits
 where language_id = (select id from ct_languages where code = 'zai')
   and display_name = 'Ternurabbit';

insert into ct_credits (language_id, display_name, role, variant, links, sort_order, consent)
select id,
       'Ternurabbit',
       'Hablante de diidxazá. Compartió su lengua y revisó las lecciones del curso.',
       null,
       '[{"label": "Instagram", "url": "https://www.instagram.com/ternurabbit_lexumuxe"},
         {"label": "TikTok", "url": "https://www.tiktok.com/@ternurabbit"},
         {"label": "YouTube", "url": "https://www.youtube.com/@ternurabbit_lexumuxe"}]',
       1,
       true
  from ct_languages where code = 'zai';

-- ─────────────────────────────────────────────
--  náhuatl central (nhn, nāwatlajtōlli)
--  revisión rápida de un hablante (sept. 2026). sin nombre: aún no confirma si quiere aparecer.
--  si acepta, cambia display_name y agrega sus redes en links.
-- ─────────────────────────────────────────────
delete from ct_credits
 where language_id = (select id from ct_languages where code = 'nhn')
   and display_name = 'Hablante de náhuatl central';

insert into ct_credits (language_id, display_name, role, variant, links, sort_order, consent)
select id,
       'Hablante de náhuatl central',
       'Revisó el curso y dio observaciones sobre la escritura y el vocabulario.',
       null,
       '[]',
       1,
       true
  from ct_languages where code = 'nhn';

-- plantilla para otra persona:
-- insert into ct_credits (language_id, display_name, role, variant, links, sort_order, consent)
-- select id, 'nombre', 'en qué ayudó', 'pueblo o variante',
--        '[{"label": "Instagram", "url": "https://…"}]', 1, true
--   from ct_languages where code = 'xxx';

commit;

-- verificación
select l.code, c.display_name, c.role, c.links, c.consent
  from ct_credits c
  join ct_languages l on l.id = c.language_id
 order by l.code, c.sort_order;
