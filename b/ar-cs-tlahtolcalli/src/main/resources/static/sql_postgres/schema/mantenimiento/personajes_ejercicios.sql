-- ─────────────────────────────────────────────
--  personajes de los ejercicios
--  reparte los 7 personajes en los ejercicios que ya existen, en el mismo orden que los scripts de cada curso:
--  citlali, coltzin, neza, tonatiuh, xochitl, aquetzalli, yohualli (y vuelve a empezar), por idioma y en orden
--  de carga (id). los ejercicios sin personaje se quedan sin personaje.
--  se puede volver a ejecutar: siempre deja el mismo resultado.
-- ─────────────────────────────────────────────

-- 1) vista previa: cuántos ejercicios quedan con cada personaje por idioma
with orden as (
    select e.id, la.code,
           (row_number() over (partition by la.id order by e.id) - 1) % 7 as n
      from ct_exercises e
      join ct_units u     on u.id = e.unit_id
      join ct_levels l    on l.id = u.level_id
      join ct_languages la on la.id = l.language_id
     where e.character_ref is not null
)
select code,
       (array['citlali','coltzin','neza','tonatiuh','xochitl','aquetzalli','yohualli'])[n + 1] as personaje,
       count(1) as ejercicios
  from orden
 group by code, n
 order by code, n;

-- 2) aplicar
begin;

with orden as (
    select e.id,
           (row_number() over (partition by la.id order by e.id) - 1) % 7 as n
      from ct_exercises e
      join ct_units u     on u.id = e.unit_id
      join ct_levels l    on l.id = u.level_id
      join ct_languages la on la.id = l.language_id
     where e.character_ref is not null
)
update ct_exercises e
   set character_ref = (array['citlali','coltzin','neza','tonatiuh','xochitl','aquetzalli','yohualli'])[o.n + 1]
  from orden o
 where o.id = e.id;

-- 3) revisar: los 7 personajes deben aparecer en cada idioma
select la.code, e.character_ref, count(1) as ejercicios
  from ct_exercises e
  join ct_units u     on u.id = e.unit_id
  join ct_levels l    on l.id = u.level_id
  join ct_languages la on la.id = l.language_id
 where e.character_ref is not null
 group by la.code, e.character_ref
 order by la.code, e.character_ref;

commit;
