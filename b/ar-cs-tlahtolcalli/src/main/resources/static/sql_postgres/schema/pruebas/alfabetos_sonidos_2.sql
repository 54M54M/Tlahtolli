-- alfabetos_sonidos_2.sql · glosario: náhuatl (nhn), tének (hus) y maya (yua) con el sonido de cada letra
-- en lugar de descripciones («saltillo (corte de voz)», «b glotalizada»…), igual que el diidxazá.
--   · vocales largas: «aa» con su pista («la a se alarga: aa»)
--   · cortes y glotalizadas: «pausa», «b + golpe»…
-- se corre una vez en neon y después se borra (3.-curso_nhn.sql, 4.-curso_hus.sql y curso_yua.sql ya lo traen).
-- re-ejecutable.
begin;

with m(code, letter, pron, hint) as (
    values
        ('nhn', 'j', 'h', 'Al final de sílaba es un corte de voz o una h suave: tlajtoli'),
        ('nhn', 'tl', 'tl', 'Un solo sonido, como en «tlapalería»'),
        ('nhn', 'ā', 'aa', 'La a se alarga: aa'),
        ('nhn', 'ē', 'ee', 'La e se alarga: ee'),
        ('nhn', 'ī', 'ii', 'La i se alarga: ii'),
        ('nhn', 'ō', 'oo', 'La o se alarga: oo'),
        ('hus', 'dh', 'th', 'Como la th del inglés en «think»'),
        ('hus', '''', 'pausa', 'Un corte breve de voz en la garganta'),
        ('hus', 'b''', 'b + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('hus', 'ch''', 'ch + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('hus', 'k''', 'k + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('hus', 'k''w', 'kw + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('hus', 't''', 't + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('hus', 'ts''', 'ts + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('hus', 'y''', 'y + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('hus', 'á', 'aa', 'La a se alarga: aa'),
        ('hus', 'é', 'ee', 'La e se alarga: ee'),
        ('hus', 'í', 'ii', 'La i se alarga: ii'),
        ('hus', 'ó', 'oo', 'La o se alarga: oo'),
        ('hus', 'ú', 'uu', 'La u se alarga: uu'),
        ('yua', 'ch''', 'ch + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('yua', 'k''', 'k + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('yua', 'p''', 'p + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('yua', 't''', 't + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('yua', 'ts''', 'ts + golpe', 'Se dice con un golpe de aire en la garganta'),
        ('yua', 'aa', 'aa', 'La a se alarga: aa'),
        ('yua', 'ee', 'ee', 'La e se alarga: ee'),
        ('yua', 'ii', 'ii', 'La i se alarga: ii'),
        ('yua', 'oo', 'oo', 'La o se alarga: oo'),
        ('yua', 'uu', 'uu', 'La u se alarga: uu')
)
update ct_writing_systems w
   set characters = (select jsonb_agg(case when m.letter is not null
                                           then t.e || jsonb_build_object('pronunciation', m.pron, 'hint', m.hint)
                                           else t.e end order by t.ord)
                       from jsonb_array_elements(w.characters::jsonb) with ordinality t(e, ord)
                       left join m on m.code = l.code and m.letter = t.e->>'letter')::text
  from ct_languages l
 where l.id = w.language_id and l.code in ('nhn', 'hus', 'yua') and w.characters is not null;

-- verificación: letras con sonido nuevo por idioma (nhn 6, hus 14, yua 10)
select l.code, count(1) as letras
  from ct_writing_systems w
  join ct_languages l on l.id = w.language_id,
       jsonb_array_elements(w.characters::jsonb) e
 where l.code in ('nhn', 'hus', 'yua') and e ? 'hint'
 group by l.code
 order by l.code;

commit;
