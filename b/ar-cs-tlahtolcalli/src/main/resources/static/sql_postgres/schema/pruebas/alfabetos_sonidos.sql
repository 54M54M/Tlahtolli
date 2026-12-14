-- alfabetos_sonidos.sql · glosario: cada letra muestra su sonido (xa = sha) en lugar de «a larga», «a cortada»…
-- se corre una vez en neon y después se borra (curso_zai.sql y curso_yua.sql ya lo traen). re-ejecutable.
--   · diidxazá (zai): alfabeto completo de 37 letras con sonido y pista; sustituye a curso_zai_alfabeto.sql
--   · maya (yua): las vocales largas (aa, ee…) muestran su sonido en lugar de «a larga»
-- pendiente de que ternurabbit confirme las letras de su variante.
begin;

update ct_writing_systems w
   set characters = '[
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
       notes = '["Vocales cortadas: se escriben con apóstrofo después de la vocal (ya'', co'', ndi'')", "Vocales quebradas: se escriben con dos vocales iguales (naa, beeu, diidxa'')", "c va con a, o, u (cadu''yanu); qu con e, i (xquixepe''); hu suena como w (huiini'')", "La r sencilla siempre es suave (sicarú); la rr es fuerte", "xh suena como sh suave (bixhoze); x como sh fuerte (xiiñi'')", "dx suena parecido a la j del inglés (diidxa'', gubidxa)", "El acento marca el tono alto donde hace falta distinguir palabras (xquíxe)", "f, k y otras letras del español solo aparecen en préstamos"]'
  from ct_languages l
 where l.id = w.language_id and l.code = 'zai';

-- verificación: debe salir 1 fila con 37 letras
select l.code, json_array_length(w.characters::json) as letras
  from ct_writing_systems w join ct_languages l on l.id = w.language_id
 where l.code = 'zai';

-- maya (yua): vocales largas
update ct_writing_systems w
   set characters = (select jsonb_agg(case when e->>'type' = 'longVowel'
                                           then e || jsonb_build_object(
                                                     'pronunciation', e->>'letter',
                                                     'hint', 'La ' || left(e->>'letter', 1) || ' se alarga: ' || (e->>'letter'),
                                                     'syllables', jsonb_build_object(left(e->>'letter', 1), e->>'letter'))
                                           else e end order by t.ord)
                       from jsonb_array_elements(w.characters::jsonb) with ordinality t(e, ord))::text
  from ct_languages l
 where l.id = w.language_id and l.code = 'yua' and w.characters is not null;

commit;
