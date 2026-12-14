-- marcos: se quitan greca y cacao, se agrega navidad (evento de diciembre); cempasúchil pasa a octubre y noviembre.
-- se corre una vez después de la 4.16 (se puede repetir sin problema). borrar después de correrlo.

begin;

-- quien compró cacao recupera sus tomīn (ref evita devolverlos dos veces si se vuelve a correr)
insert into ta_user_wallet (user_id)
select user_id from ta_user_frames where frame = 'cacao'
on conflict do nothing;

with devuelto as (
    insert into ta_tomin_moves (user_id, amount, reason, ref, note)
    select uf.user_id, coalesce((select value::int from ct_settings where key = 'tianquiz.marco_cacao'), 150),
           'ajuste', 'reembolso_marco_cacao', 'se quitó el marco cacao'
      from ta_user_frames uf
     where uf.frame = 'cacao'
    on conflict (user_id, ref) do nothing
    returning user_id, amount
)
update ta_user_wallet w
   set tomin = w.tomin + d.amount, updated_at = now()
  from devuelto d
 where d.user_id = w.user_id;

-- quien los tenía puestos se queda sin marco
update ta_users set frame = null where frame in ('greca', 'cacao');
delete from ta_user_frames where frame in ('greca', 'cacao');

-- ajuste que ya no existe
delete from ct_settings where key = 'tianquiz.marco_cacao';

commit;

-- revisión: debe dar 0 y 0
select (select count(1) from ta_users where frame in ('greca', 'cacao')) as con_marco_viejo,
       (select count(1) from ta_user_frames where frame in ('greca', 'cacao')) as guardados_viejos;
