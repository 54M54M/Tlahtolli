-- ============================================================
--  palabras que no se permiten en nombres de usuario
--  tlahtolcalli  [postgresql]
--
--  · al registrarse o cambiar de usuario, si coincide sale «ese usuario ya está ocupado».
--  · se compara sin acentos, sin mayúsculas, sin signos, sin letras repetidas y con números tipo leet:
--    «P.u.u.t0_99» se compara como «puto».
--  · exact    : el usuario completo o una de sus partes (separadas por . _ o números) es la palabra.
--               para palabras que salen dentro de palabras normales (puto → cómputo, verga → vergara).
--  · contains : la palabra en cualquier parte. solo palabras que no aparecen dentro de palabras normales.
--  · re-ejecutable. también se administra en el monitor (pestaña «Palabras bloqueadas»).
--  · no afecta a usuarios que ya existen; esos se cambian desde el monitor (usuarios → acceso).
-- ============================================================

begin;

-- reservadas: que nadie se haga pasar por la app o el equipo
insert into ct_blocked_words (word, match) values
    ('admin', 'exact'), ('administrador', 'exact'), ('administracion', 'exact'), ('root', 'exact'),
    ('soporte', 'exact'), ('support', 'exact'), ('moderador', 'exact'), ('moderator', 'exact'),
    ('staff', 'exact'), ('oficial', 'exact'), ('official', 'exact'), ('sistema', 'exact'), ('system', 'exact'),
    ('tlahtolcalli', 'contains'), ('tlahtolli', 'exact'), ('tochin', 'exact'), ('toch', 'exact'),
    ('null', 'exact'), ('undefined', 'exact'), ('anonimo', 'exact')
on conflict (word) do nothing;

-- ofensivas en español (exact: pueden aparecer dentro de palabras o apellidos normales)
insert into ct_blocked_words (word, match) values
    ('puto', 'exact'), ('puta', 'exact'), ('putas', 'exact'), ('putos', 'exact'), ('putita', 'exact'),
    ('verga', 'exact'), ('vergas', 'exact'), ('pito', 'exact'), ('pene', 'exact'), ('vagina', 'exact'),
    ('culo', 'exact'), ('culos', 'exact'), ('nalgas', 'exact'), ('tetas', 'exact'), ('panocha', 'exact'),
    ('chinga', 'exact'), ('mamon', 'exact'), ('mamona', 'exact'), ('ojete', 'exact'), ('joto', 'exact'),
    ('zorra', 'exact'), ('perra', 'exact'), ('mierda', 'exact'), ('idiota', 'exact'), ('imbecil', 'exact'),
    ('estupido', 'exact'), ('estupida', 'exact'), ('cabron', 'exact'), ('cabrona', 'exact'),
    ('sexo', 'exact'), ('nazi', 'exact'), ('violar', 'exact')
on conflict (word) do nothing;

-- ofensivas que no salen dentro de palabras normales (contains)
insert into ct_blocked_words (word, match) values
    ('pendej', 'contains'), ('culer', 'contains'), ('chingad', 'contains'), ('chingatu', 'contains'),
    ('hijodeputa', 'contains'), ('putamadre', 'contains'), ('maricon', 'contains'), ('mamaverga', 'contains'),
    ('porno', 'contains'), ('violador', 'contains'), ('hitler', 'contains'), ('pedofil', 'contains')
on conflict (word) do nothing;

-- ofensivas en inglés
insert into ct_blocked_words (word, match) values
    ('fuck', 'contains'), ('shit', 'exact'), ('bitch', 'contains'), ('asshole', 'contains'), ('dick', 'exact'),
    ('pussy', 'contains'), ('cunt', 'contains'), ('nigger', 'contains'), ('nigga', 'contains'),
    ('faggot', 'contains'), ('retard', 'contains'), ('whore', 'contains'), ('slut', 'exact'), ('rape', 'exact')
on conflict (word) do nothing;

commit;

select match, count(1) as palabras from ct_blocked_words group by match order by match;
