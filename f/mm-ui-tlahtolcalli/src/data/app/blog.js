import { lang, dateLocale } from '../../i18n/index.js'

// Blog de Tlahtolcalli (/blog): cómo se arma cada curso, de qué fuentes sale y lo que se aprende de cada lengua.
// Escrito para cualquier persona, no para desarrolladores.
//
// Para agregar una entrada: ponla en el arreglo (se ordena sola por fecha, la más nueva primero).
//   slug: la dirección (/blog/<slug>) · tag: 'cursos' | 'metodo' · date: 'AAAA-MM-DD'
//   cover: portada de la tarjeta, { img: 'toch:<n>' (src/assets/pet) o 'personaje:<nombre>' (src/assets/exercises), bg: clase de color }
//   title, summary y cada texto: { es, en, pt } (si falta un idioma se muestra el español).
//   sections: [{ h, p: [..], list: [..], table: { head: [..], rows: [[..]] } }] · refs: [ { es, en, pt } o texto ]
//   Las palabras en la lengua se copian tal cual del SQL del curso; nunca se inventan.
//   Un curso que todavía no está publicado no lleva entrada.
//   Las palabras en cada lengua (celdas de las tablas) van como texto simple: no se traducen.
export const BLOG_TAGS = {
    cursos: { color: 'text-turquesa', label: { es: 'Cursos', en: 'Courses', pt: 'Cursos' } },
    metodo: { color: 'text-cempasuchil', label: { es: 'Método', en: 'Method', pt: 'Método' } },
}

const COURSE = {
    nhn: { es: 'Náhuatl central', en: 'Central Nahuatl', pt: 'Náhuatl central' },
    nci: { es: 'Náhuatl clásico', en: 'Classical Nahuatl', pt: 'Náhuatl clássico' },
    hus: { es: 'Téenek', en: 'Téenek', pt: 'Téenek' },
    yua: { es: 'Maya yucateco', en: 'Yucatec Maya', pt: 'Maia iucateco' },
    tcf: { es: 'Tlapaneco', en: 'Tlapanec', pt: 'Tlapaneco' },
}

export const BLOG_POSTS = [
    {
        slug: 'curso-tlapaneco', tag: 'cursos', date: '2026-12-21',
        cover: { img: 'personaje:aquetzalli', bg: 'bg-cempasuchil' },
        title: { es: 'Presentación: tlapaneco (me̱\'pha̱a̱) de San Luis Acatlán', en: 'Introducing: Tlapanec (me̱\'pha̱a̱) from San Luis Acatlán', pt: 'Apresentação: tlapaneco (me̱\'pha̱a̱) de San Luis Acatlán' },
        summary: {
            es: 'Qué variante enseña el curso, cómo se escribe el tono y de qué fuentes salió cada palabra.',
            en: 'Which variant the course teaches, how tone is written and which sources each word came from.',
            pt: 'Qual variante o curso ensina, como o tom é escrito e de quais fontes saiu cada palavra.',
        },
        sections: [
            { h: { es: 'La variante', en: 'The variant', pt: 'A variante' }, p: [
                { es: 'El curso enseña la variante tcf de San Luis Acatlán, Guerrero (tlapaneco central bajo), con la norma de escritura del INALI de 2006.',
                  en: 'The course teaches the tcf variant from San Luis Acatlán, Guerrero (Lower Central Tlapanec), with INALI’s 2006 writing standard.',
                  pt: 'O curso ensina a variante tcf de San Luis Acatlán, Guerrero (tlapaneco central baixo), com a norma de escrita do INALI de 2006.' },
                { es: 'Tiene 6 niveles, 36 unidades y 216 ejercicios, con los mismos temas que los demás cursos.',
                  en: 'It has 6 levels, 36 units and 216 exercises, with the same topics as the other courses.',
                  pt: 'Tem 6 níveis, 36 unidades e 216 exercícios, com os mesmos temas dos outros cursos.' },
            ] },
            { h: { es: 'Cómo se escribe', en: 'How it is written', pt: 'Como se escreve' }, list: [
                { es: 'Tono alto con acento agudo (á), tono medio sin marca (a) y tono bajo con rayita debajo (a̱).',
                  en: 'High tone with an acute accent (á), mid tone unmarked (a) and low tone with a line underneath (a̱).',
                  pt: 'Tom alto com acento agudo (á), tom médio sem marca (a) e tom baixo com um tracinho embaixo (a̱).' },
                { es: 'Vocal doble = vocal larga: ñuu (mecate), yáá (miel).', en: 'Double vowel = long vowel: ñuu (rope), yáá (honey).', pt: 'Vogal dupla = vogal longa: ñuu (corda), yáá (mel).' },
                { es: 'La comilla sola es el saltillo, un corte de la voz: a\'ma (avispa).', en: 'The single quote is the saltillo, a break in the voice: a\'ma (wasp).', pt: 'O apóstrofo sozinho é o saltillo, um corte da voz: a\'ma (vespa).' },
                { es: 'Si no puedes escribir la rayita, el curso acepta el acento grave: à = a̱.', en: 'If you can’t type the line underneath, the course accepts the grave accent: à = a̱.', pt: 'Se você não conseguir escrever o tracinho, o curso aceita o acento grave: à = a̱.' },
            ] },
            { h: { es: 'Cómo se armó', en: 'How it was built', pt: 'Como foi montado' }, p: [
                { es: 'El curso se armó a partir de investigación, sin hablantes. Las palabras y frases se copiaron tal cual de las fuentes, sin armar frases nuevas, y se pasaron a la norma de 2006.',
                  en: 'The course was built from research, without speakers. Words and phrases were copied as they appear in the sources, without making up new phrases, and converted to the 2006 standard.',
                  pt: 'O curso foi montado a partir de pesquisa, sem falantes. As palavras e frases foram copiadas como aparecem nas fontes, sem criar frases novas, e passadas para a norma de 2006.' },
                { es: 'Si hablas tlapaneco de San Luis Acatlán y encuentras un error, escríbenos: es la forma de que el curso mejore.',
                  en: 'If you speak Tlapanec from San Luis Acatlán and find a mistake, write to us: that is how the course gets better.',
                  pt: 'Se você fala tlapaneco de San Luis Acatlán e encontrar um erro, escreva para nós: é assim que o curso melhora.' },
            ] },
        ],
        refs: ['Carrasco Zúñiga y Weathers (APLT), 1988. Xó- nitháán me̱\'pha̱a̱: Cómo se escribe el tlapaneco. Malinaltepec.',
            'SEP, 2018. Programa de Lengua Me\'phaa, San Luis Acatlán.',
            'Suárez, 1989. Tlapaneco de Malinaltepec. El Colegio de México.'],
    },
    {
        slug: 'curso-nahuatl-central', tag: 'cursos', date: '2026-12-19',
        cover: { img: 'personaje:citlali', bg: 'bg-turquesa' },
        title: { es: 'Presentación: náhuatl central (nāwatlajtōlli)', en: 'Introducing: Central Nahuatl (nāwatlajtōlli)', pt: 'Apresentação: náhuatl central (nāwatlajtōlli)' },
        summary: {
            es: 'El primer curso de Tlahtolcalli: qué variante enseña, cómo se escribe y qué falta revisar con hablantes.',
            en: 'Tlahtolcalli’s first course: which variant it teaches, how it is written and what still needs review with speakers.',
            pt: 'O primeiro curso do Tlahtolcalli: qual variante ensina, como se escreve e o que falta revisar com falantes.',
        },
        sections: [
            { h: { es: 'La variante', en: 'The variant', pt: 'A variante' }, p: [
                { es: 'El curso enseña náhuatl central (nhn). Tiene 6 niveles, 36 unidades, 195 palabras y frases y 216 ejercicios.',
                  en: 'The course teaches Central Nahuatl (nhn). It has 6 levels, 36 units, 195 words and phrases and 216 exercises.',
                  pt: 'O curso ensina náhuatl central (nhn). Tem 6 níveis, 36 unidades, 195 palavras e frases e 216 exercícios.' },
            ] },
            { h: { es: 'Cómo se escribe', en: 'How it is written', pt: 'Como se escreve' }, list: [
                { es: 'Ortografía moderna: k, kw, w, s, ts, x (sh), ch y tl.', en: 'Modern spelling: k, kw, w, s, ts, x (sh), ch and tl.', pt: 'Ortografia moderna: k, kw, w, s, ts, x (sh), ch e tl.' },
                { es: 'La j es el saltillo, un corte de la voz: tlasojkāmati, kēmaj, ajmo.', en: 'The j is the saltillo, a break in the voice: tlasojkāmati, kēmaj, ajmo.', pt: 'O j é o saltillo, um corte da voz: tlasojkāmati, kēmaj, ajmo.' },
                { es: 'El macrón marca la vocal larga: ātl, nāwi, ōme. Sin macrón, la vocal es corta.', en: 'The macron marks a long vowel: ātl, nāwi, ōme. Without a macron, the vowel is short.', pt: 'O mácron marca a vogal longa: ātl, nāwi, ōme. Sem mácron, a vogal é curta.' },
                { es: 'Sin macrón la respuesta no se acepta, porque cambia la palabra. Si tu teclado no lo tiene, usa «No puedo escribir ahora».', en: 'Answers without the macron aren’t accepted, because it changes the word. If your keyboard doesn’t have it, use «I can\'t write now».', pt: 'Respostas sem o mácron não são aceitas, porque ele muda a palavra. Se o seu teclado não tiver, use «Não posso escrever agora».' },
            ] },
            { h: { es: 'Cómo se armó', en: 'How it was built', pt: 'Como foi montado' }, p: [
                { es: 'Se creó a partir de investigación e incorpora los comentarios de un hablante, pero no tiene una revisión completa.',
                  en: 'It was built from research and includes comments from a speaker, but it hasn’t had a full review.',
                  pt: 'Foi criado a partir de pesquisa e incorpora os comentários de um falante, mas não tem uma revisão completa.' },
                { es: 'Las vocales largas se tomaron de diccionarios de náhuatl clásico. Pueden ser distintas en la variante central, así que falta validarlas con hablantes.',
                  en: 'The long vowels were taken from Classical Nahuatl dictionaries. They may differ in the central variant, so they still need to be checked with speakers.',
                  pt: 'As vogais longas foram tiradas de dicionários de náhuatl clássico. Podem ser diferentes na variante central, então falta validá-las com falantes.' },
            ] },
        ],
        refs: ['Frances Karttunen. An Analytical Dictionary of Nahuatl.', 'J. Richard Andrews. Introduction to Classical Nahuatl.'],
    },
    {
        slug: 'curso-teenek', tag: 'cursos', date: '2026-12-19',
        cover: { img: 'personaje:coltzin', bg: 'bg-grana' },
        title: { es: 'Presentación: téenek de San Luis Potosí (tének kawintaláb)', en: 'Introducing: Téenek from San Luis Potosí (tének kawintaláb)', pt: 'Apresentação: téenek de San Luis Potosí (tének kawintaláb)' },
        summary: {
            es: 'La lengua maya de la Huasteca: su norma de escritura, sus sonidos y de qué fuentes salió el curso.',
            en: 'The Mayan language of the Huasteca: its writing standard, its sounds and the sources the course came from.',
            pt: 'A língua maia da Huasteca: sua norma de escrita, seus sons e de quais fontes saiu o curso.',
        },
        sections: [
            { h: { es: 'La variante', en: 'The variant', pt: 'A variante' }, p: [
                { es: 'El curso enseña el téenek de San Luis Potosí (hus), de la familia maya. Tiene 6 niveles, 36 unidades, 175 palabras y frases y 216 ejercicios.',
                  en: 'The course teaches Téenek from San Luis Potosí (hus), of the Mayan family. It has 6 levels, 36 units, 175 words and phrases and 216 exercises.',
                  pt: 'O curso ensina o téenek de San Luis Potosí (hus), da família maia. Tem 6 níveis, 36 unidades, 175 palavras e frases e 216 exercícios.' },
            ] },
            { h: { es: 'Cómo se escribe', en: 'How it is written', pt: 'Como se escreve' }, list: [
                { es: 'Usa la norma de escritura del INALI.', en: 'It uses INALI’s writing standard.', pt: 'Usa a norma de escrita do INALI.' },
                { es: 'La vocal con acento es larga: atáj, búk, kalám.', en: 'An accented vowel is long: atáj, búk, kalám.', pt: 'A vogal com acento é longa: atáj, búk, kalám.' },
                { es: 'La comilla sola es el saltillo: ja\', bó\', kó\'ol.', en: 'The single quote is the saltillo: ja\', bó\', kó\'ol.', pt: 'O apóstrofo sozinho é o saltillo: ja\', bó\', kó\'ol.' },
                { es: 'ch, dh, kw, ts, tx y las glotalizadas (b\', ch\', k\', k\'w, t\', ts\', y\') son un solo sonido y no se separan al silabear.', en: 'ch, dh, kw, ts, tx and the glottalized consonants (b\', ch\', k\', k\'w, t\', ts\', y\') are single sounds and aren’t split into syllables.', pt: 'ch, dh, kw, ts, tx e as glotalizadas (b\', ch\', k\', k\'w, t\', ts\', y\') são um só som e não se separam ao dividir as sílabas.' },
                { es: 'El plural de San Luis Potosí lleva -chik: tatá\'chik, jajáchik.', en: 'The San Luis Potosí plural takes -chik: tatá\'chik, jajáchik.', pt: 'O plural de San Luis Potosí leva -chik: tatá\'chik, jajáchik.' },
            ] },
            { h: { es: 'Cómo se armó', en: 'How it was built', pt: 'Como foi montado' }, p: [
                { es: 'Las frases son las que aparecen tal cual en las fuentes; no se armaron frases nuevas. El vocabulario se pasó a la norma del INALI. El curso no tiene revisión de hablantes todavía.',
                  en: 'The phrases are the ones that appear as is in the sources; no new phrases were made up. The vocabulary was converted to INALI’s standard. The course hasn’t been reviewed by speakers yet.',
                  pt: 'As frases são as que aparecem como estão nas fontes; não se criaram frases novas. O vocabulário foi passado para a norma do INALI. O curso ainda não tem revisão de falantes.' },
            ] },
        ],
        refs: ['INALI. Norma de escritura de la lengua tének (Junkudh tsalap abal ki dhucha\' an tének kawintaláb).', 'INALI. Prontuario de tének.',
            'Vocabulario huasteco-español, pueblosoriginarios.com (pasado a la norma del INALI).'],
    },
    {
        slug: 'curso-maya-yucateco', tag: 'cursos', date: '2026-12-19',
        cover: { img: 'personaje:neza', bg: 'bg-azul-maya' },
        title: { es: 'Presentación: maya yucateco (maaya t\'aan)', en: 'Introducing: Yucatec Maya (maaya t\'aan)', pt: 'Apresentação: maia iucateco (maaya t\'aan)' },
        summary: {
            es: 'La variante peninsular, el alfabeto maya de 1984 y por qué el curso está publicado aunque falte un hablante que lo revise.',
            en: 'The peninsular variant, the 1984 Maya alphabet and why the course is published even though it still needs a speaker’s review.',
            pt: 'A variante peninsular, o alfabeto maia de 1984 e por que o curso está publicado mesmo faltando a revisão de um falante.',
        },
        sections: [
            { h: { es: 'La variante', en: 'The variant', pt: 'A variante' }, p: [
                { es: 'El curso enseña maya peninsular (yua), de Yucatán, Campeche y Quintana Roo. Tiene 6 niveles, 36 unidades, 213 palabras y frases y 216 ejercicios.',
                  en: 'The course teaches peninsular Maya (yua), from Yucatán, Campeche and Quintana Roo. It has 6 levels, 36 units, 213 words and phrases and 216 exercises.',
                  pt: 'O curso ensina maia peninsular (yua), de Yucatán, Campeche e Quintana Roo. Tem 6 níveis, 36 unidades, 213 palavras e frases e 216 exercícios.' },
            ] },
            { h: { es: 'Cómo se escribe', en: 'How it is written', pt: 'Como se escreve' }, list: [
                { es: 'Usa el alfabeto maya de 1984 (INALI / Academia de la Lengua Maya).', en: 'It uses the 1984 Maya alphabet (INALI / Maya Language Academy).', pt: 'Usa o alfabeto maia de 1984 (INALI / Academia da Língua Maia).' },
                { es: 'Vocal doble = vocal larga: k\'aaba\', taata.', en: 'Double vowel = long vowel: k\'aaba\', taata.', pt: 'Vogal dupla = vogal longa: k\'aaba\', taata.' },
                { es: 'El acento sobre una vocal larga marca tono alto: áak\'ab, óox.', en: 'An accent on a long vowel marks high tone: áak\'ab, óox.', pt: 'O acento sobre uma vogal longa marca tom alto: áak\'ab, óox.' },
                { es: 'La comilla sola es el corte glotal: ja\', na\', ma\'alob.', en: 'The single quote is the glottal stop: ja\', na\', ma\'alob.', pt: 'O apóstrofo sozinho é a parada glotal: ja\', na\', ma\'alob.' },
                { es: 'Glotalizadas: ch\', k\', p\', t\', ts\' (k\'iin, ts\'íib). La x suena como sh (ixi\'im).', en: 'Glottalized consonants: ch\', k\', p\', t\', ts\' (k\'iin, ts\'íib). The x sounds like sh (ixi\'im).', pt: 'Glotalizadas: ch\', k\', p\', t\', ts\' (k\'iin, ts\'íib). O x soa como sh (ixi\'im).' },
            ] },
            { h: { es: 'Cómo se armó', en: 'How it was built', pt: 'Como foi montado' }, p: [
                { es: 'Se creó a partir de investigación, sin revisión de hablantes. Está publicado para que quien hable maya pueda corregirlo mientras se suma un hablante que lo revise.',
                  en: 'It was built from research, without review by speakers. It is published so that Maya speakers can correct it while a speaker joins to review it.',
                  pt: 'Foi criado a partir de pesquisa, sem revisão de falantes. Está publicado para que quem fala maia possa corrigi-lo enquanto um falante se junta para revisá-lo.' },
            ] },
        ],
        refs: ['INALI / Academia de la Lengua Maya. Alfabeto maya, 1984.'],
    },
    {
        slug: 'curso-nahuatl-clasico', tag: 'cursos', date: '2026-12-18',
        cover: { img: 'personaje:tonatiuh', bg: 'bg-barro' },
        title: { es: 'Presentación: náhuatl clásico (mēxihcatlahtōlli)', en: 'Introducing: Classical Nahuatl (mēxihcatlahtōlli)', pt: 'Apresentação: náhuatl clássico (mēxihcatlahtōlli)' },
        summary: {
            es: 'Un curso basado en fuentes de los siglos XVI y XVII: qué ortografía usa y por qué no tiene hablantes nativos.',
            en: 'A course based on 16th and 17th century sources: which spelling it uses and why it has no native speakers.',
            pt: 'Um curso baseado em fontes dos séculos XVI e XVII: qual ortografia usa e por que não tem falantes nativos.',
        },
        sections: [
            { h: { es: 'La lengua', en: 'The language', pt: 'A língua' }, p: [
                { es: 'El náhuatl clásico es el de los siglos XVI y XVII en el Valle de México. Hoy no tiene hablantes nativos, así que el curso se basa en fuentes históricas.',
                  en: 'Classical Nahuatl is the language of the 16th and 17th centuries in the Valley of Mexico. It has no native speakers today, so the course is based on historical sources.',
                  pt: 'O náhuatl clássico é o dos séculos XVI e XVII no Vale do México. Hoje não tem falantes nativos, então o curso se baseia em fontes históricas.' },
            ] },
            { h: { es: 'Cómo se escribe', en: 'How it is written', pt: 'Como se escreve' }, p: [
                { es: 'Usa la ortografía de Molina y Carochi, con los macrones (vocal larga) de Andrews, Karttunen y Launey. La h marca el saltillo: quēmah, ahmō.',
                  en: 'It uses Molina and Carochi’s spelling, with the macrons (long vowels) of Andrews, Karttunen and Launey. The h marks the saltillo: quēmah, ahmō.',
                  pt: 'Usa a ortografia de Molina e Carochi, com os mácrons (vogal longa) de Andrews, Karttunen e Launey. O h marca o saltillo: quēmah, ahmō.' },
            ] },
        ],
        refs: ['Alonso de Molina, 1571. Vocabulario en lengua castellana y mexicana.', 'Horacio Carochi, 1645. Arte de la lengua mexicana.',
            'Gran Diccionario Náhuatl, UNAM.', 'Marc Thouvenot, 2014. Diccionario náhuatl-español basado en Molina. UNAM.',
            'Frances Karttunen. An Analytical Dictionary of Nahuatl.', 'J. Richard Andrews. Introduction to Classical Nahuatl.', 'Michel Launey. Introducción a la lengua náhuatl.'],
    },
    {
        slug: 'como-se-crean-los-cursos', tag: 'metodo', date: '2026-12-20',
        cover: { img: 'toch:11', bg: 'bg-azul-maya' },
        title: { es: 'Cómo se crean los cursos de Tlahtolcalli', en: 'How Tlahtolcalli courses are made', pt: 'Como os cursos do Tlahtolcalli são criados' },
        summary: {
            es: 'Las dos rutas para armar un curso, con hablante o por investigación, y las reglas que siguen todos.',
            en: 'The two ways to build a course, with a speaker or from research, and the rules every course follows.',
            pt: 'Os dois caminhos para montar um curso, com falante ou por pesquisa, e as regras que todos seguem.',
        },
        sections: [
            { h: { es: 'Dos rutas', en: 'Two ways', pt: 'Dois caminhos' }, p: [
                { es: 'Con hablante: una persona que habla la lengua llena las palabras y revisa las frases.',
                  en: 'With a speaker: a person who speaks the language fills in the words and reviews the phrases.',
                  pt: 'Com falante: uma pessoa que fala a língua preenche as palavras e revisa as frases.' },
                { es: 'Por investigación: el curso se arma con fuentes publicadas y queda abierto a corrección.',
                  en: 'From research: the course is built from published sources and stays open to correction.',
                  pt: 'Por pesquisa: o curso é montado com fontes publicadas e fica aberto a correções.' },
            ] },
            { h: { es: 'Reglas para cualquier curso', en: 'Rules for every course', pt: 'Regras para qualquer curso' }, list: [
                { es: 'Nunca se inventan frases en la lengua.', en: 'Phrases in the language are never made up.', pt: 'Nunca se inventam frases na língua.' },
                { es: 'Una sola variante y una sola norma de escritura por curso.', en: 'One variant and one writing standard per course.', pt: 'Uma só variante e uma só norma de escrita por curso.' },
                { es: 'Un curso sin hablante se presenta como «armado a partir de investigación».', en: 'A course without a speaker is presented as «built from research».', pt: 'Um curso sem falante é apresentado como «montado a partir de pesquisa».' },
            ] },
        ],
        refs: [],
    },
    {
        slug: 'como-se-eligio-la-escritura', tag: 'metodo', date: '2026-12-24',
        cover: { img: 'toch:1', bg: 'bg-turquesa' },
        title: { es: 'Cómo se eligió la escritura de cada curso', en: 'How the spelling of each course was chosen', pt: 'Como foi escolhida a escrita de cada curso' },
        summary: {
            es: 'Por qué cada curso usa una sola norma, cuál es y cómo cambia una misma palabra entre dos ortografías.',
            en: 'Why each course uses a single standard, which one it is and how the same word changes between two spellings.',
            pt: 'Por que cada curso usa uma só norma, qual é e como uma mesma palavra muda entre duas ortografias.',
        },
        sections: [
            { h: { es: 'Una sola norma por curso', en: 'One standard per course', pt: 'Uma só norma por curso' }, p: [
                { es: 'Muchas lenguas originarias se escriben de varias formas. Si un curso mezcla dos, quien aprende no sabe cuál es la buena. Por eso cada curso escoge una norma y la usa igual en palabras, frases, desglose y guía de pronunciación.',
                  en: 'Many Indigenous languages are written in several ways. If a course mixes two, learners can’t tell which one is right. So each course picks one standard and uses it the same way in words, phrases, breakdowns and the pronunciation guide.',
                  pt: 'Muitas línguas originárias são escritas de várias formas. Se um curso mistura duas, quem aprende não sabe qual é a certa. Por isso cada curso escolhe uma norma e a usa igual em palavras, frases, decomposição e guia de pronúncia.' },
                { es: 'Cuando existe, se usa la norma oficial del INALI o de la academia de la lengua. Cuando no, la que usan las fuentes del curso.',
                  en: 'When there is one, the course uses the official standard from INALI or the language academy. When there isn’t, it uses the one in the course’s sources.',
                  pt: 'Quando existe, usa-se a norma oficial do INALI ou da academia da língua. Quando não, a que as fontes do curso usam.' },
            ] },
            { h: { es: 'La norma de cada curso', en: 'Each course’s standard', pt: 'A norma de cada curso' },
              table: { head: [{ es: 'Curso', en: 'Course', pt: 'Curso' }, { es: 'Norma', en: 'Standard', pt: 'Norma' }], rows: [
                [COURSE.nhn, { es: 'Ortografía moderna: k, kw, w, s, ts; j = saltillo; macrón = vocal larga', en: 'Modern spelling: k, kw, w, s, ts; j = saltillo; macron = long vowel', pt: 'Ortografia moderna: k, kw, w, s, ts; j = saltillo; mácron = vogal longa' }],
                [COURSE.nci, { es: 'La de Molina y Carochi, con los macrones de Andrews, Karttunen y Launey; h = saltillo', en: 'Molina and Carochi’s, with the macrons of Andrews, Karttunen and Launey; h = saltillo', pt: 'A de Molina e Carochi, com os mácrons de Andrews, Karttunen e Launey; h = saltillo' }],
                [COURSE.hus, { es: 'Norma de escritura del INALI', en: 'INALI writing standard', pt: 'Norma de escrita do INALI' }],
                [COURSE.yua, { es: 'Alfabeto maya de 1984 (INALI / Academia de la Lengua Maya)', en: '1984 Maya alphabet (INALI / Maya Language Academy)', pt: 'Alfabeto maia de 1984 (INALI / Academia da Língua Maia)' }],
                [COURSE.tcf, { es: 'Norma de escritura del INALI (2006)', en: 'INALI writing standard (2006)', pt: 'Norma de escrita do INALI (2006)' }],
            ] } },
            { h: { es: 'Una palabra, dos ortografías', en: 'One word, two spellings', pt: 'Uma palavra, duas ortografias' }, p: [
                { es: 'El náhuatl central y el clásico tienen muchas palabras en común, pero cada curso las escribe con su norma. Así se ven en los dos cursos:',
                  en: 'Central and Classical Nahuatl share many words, but each course writes them with its own standard. This is how they look in both courses:',
                  pt: 'O náhuatl central e o clássico têm muitas palavras em comum, mas cada curso as escreve com sua norma. Assim aparecem nos dois cursos:' },
              ],
              table: { head: [{ es: 'Significado', en: 'Meaning', pt: 'Significado' }, COURSE.nhn, COURSE.nci], rows: [
                [{ es: 'sí', en: 'yes', pt: 'sim' }, 'Kēmaj', 'Quēmah'],
                [{ es: 'no', en: 'no', pt: 'não' }, 'Ajmo', 'Ahmō'],
                [{ es: 'cuatro', en: 'four', pt: 'quatro' }, 'Nāwi', 'Nāhui'],
                [{ es: 'bien / bueno', en: 'well / good', pt: 'bem / bom' }, 'Kwalli', 'Cualli'],
                [{ es: 'tortilla', en: 'tortilla', pt: 'tortilha' }, 'Tlaxkalli', 'Tlaxcalli'],
              ] },
              list: [
                { es: 'k y qu / c suenan igual: Kēmaj y Quēmah.', en: 'k and qu / c sound the same: Kēmaj and Quēmah.', pt: 'k e qu / c soam igual: Kēmaj e Quēmah.' },
                { es: 'w y hu suenan igual: Nāwi y Nāhui.', en: 'w and hu sound the same: Nāwi and Nāhui.', pt: 'w e hu soam igual: Nāwi e Nāhui.' },
                { es: 'El saltillo se escribe j en el central y h en el clásico: Ajmo y Ahmō.', en: 'The saltillo is written j in Central and h in Classical: Ajmo and Ahmō.', pt: 'O saltillo se escreve j no central e h no clássico: Ajmo e Ahmō.' },
              ] },
        ],
        refs: ['INALI. Norma de escritura de la lengua tének.', 'INALI / Academia de la Lengua Maya. Alfabeto maya, 1984.', 'INALI, 2006. Norma de escritura de la lengua me\'phaa.',
            'Alonso de Molina, 1571; Horacio Carochi, 1645.'],
    },
    {
        slug: 'gracias-en-cada-lengua', tag: 'metodo', date: '2026-12-24',
        cover: { img: 'toch:2', bg: 'bg-grana' },
        title: { es: '«Gracias» en cada curso', en: '«Thank you» in each course', pt: '«Obrigado» em cada curso' },
        summary: {
            es: 'La misma palabra en cinco lenguas, y por qué no siempre se traduce igual que en español.',
            en: 'The same word in five languages, and why it doesn’t always translate the way it does in Spanish.',
            pt: 'A mesma palavra em cinco línguas, e por que nem sempre se traduz igual ao espanhol.',
        },
        sections: [
            { h: { es: 'La tabla', en: 'The table', pt: 'A tabela' },
              table: { head: [{ es: 'Curso', en: 'Course', pt: 'Curso' }, { es: 'Gracias', en: 'Thank you', pt: 'Obrigado' }, { es: 'Nota', en: 'Note', pt: 'Nota' }], rows: [
                [COURSE.nhn, 'Tlasojkāmati', ''],
                [COURSE.nci, 'Nimitztlazohcāmati', { es: 'Literal: «te lo agradezco» (ni- = yo, mitz- = a ti)', en: 'Literally «I thank you for it» (ni- = I, mitz- = you)', pt: 'Literal: «eu te agradeço» (ni- = eu, mitz- = a você)' }],
                [COURSE.hus, 'K\'ak\'námal', ''],
                [COURSE.yua, 'Dios bo\'otik', { es: 'Forma común; bo\'otik = «lo pague»', en: 'Common form; bo\'otik = «may (God) repay it»', pt: 'Forma comum; bo\'otik = «que (Deus) pague»' }],
                [COURSE.tcf, 'Dínuma̱a\'', { es: 'Con -la\' se agradece a varios', en: 'Add -la\' to thank several people', pt: 'Com -la\' se agradece a várias pessoas' }],
              ] } },
            { h: { es: 'No siempre es una palabra suelta', en: 'It isn’t always a single word', pt: 'Nem sempre é uma palavra solta' }, p: [
                { es: 'En español «gracias» no cambia. En náhuatl clásico la palabra lleva quién agradece y a quién; en tlapaneco cambia si se agradece a una persona o a varias. Por eso cada curso explica su forma en lugar de traducirla palabra por palabra.',
                  en: 'In Spanish «gracias» never changes. In Classical Nahuatl the word includes who is thanking and whom; in Tlapanec it changes depending on whether you thank one person or several. That is why each course explains its own form instead of translating it word for word.',
                  pt: 'Em espanhol «gracias» não muda. No náhuatl clássico a palavra inclui quem agradece e a quem; no tlapaneco muda se você agradece a uma pessoa ou a várias. Por isso cada curso explica sua forma em vez de traduzi-la palavra por palavra.' },
            ] },
        ],
        refs: [],
    },
    {
        slug: 'sonidos-especiales', tag: 'metodo', date: '2026-12-24',
        cover: { img: 'toch:7', bg: 'bg-azul-maya' },
        title: { es: 'Los sonidos que el español no tiene', en: 'The sounds Spanish doesn’t have', pt: 'Os sons que o espanhol não tem' },
        summary: {
            es: 'Saltillo, vocales largas, glotalizadas y tonos: qué son y cómo se escriben en cada curso.',
            en: 'Saltillo, long vowels, glottalized consonants and tones: what they are and how each course writes them.',
            pt: 'Saltillo, vogais longas, glotalizadas e tons: o que são e como cada curso os escreve.',
        },
        sections: [
            { h: { es: 'El saltillo', en: 'The saltillo', pt: 'O saltillo' }, p: [
                { es: 'Es un corte breve de la voz en la garganta, como el que se hace en medio de «¡oh-oh!». Cambia el significado de las palabras, así que no se puede saltar.',
                  en: 'It is a brief stop of the voice in the throat, like the one in the middle of «uh-oh!». It changes the meaning of words, so it can’t be skipped.',
                  pt: 'É um corte breve da voz na garganta, como o do meio de «oh-oh!». Muda o significado das palavras, então não pode ser pulado.' },
              ],
              table: { head: [{ es: 'Curso', en: 'Course', pt: 'Curso' }, { es: 'Se escribe', en: 'Written as', pt: 'Se escreve' }, { es: 'Ejemplo', en: 'Example', pt: 'Exemplo' }], rows: [
                [COURSE.nhn, 'j', 'kēmaj, ajmo'],
                [COURSE.nci, 'h', 'quēmah, ahmō'],
                [COURSE.hus, '’', 'ja\', bó\''],
                [COURSE.yua, '’', 'ja\', na\''],
                [COURSE.tcf, '’', 'a\'ma, i\'di'],
              ] } },
            { h: { es: 'Vocales largas', en: 'Long vowels', pt: 'Vogais longas' }, p: [
                { es: 'Una vocal larga se sostiene más tiempo, y también cambia el significado. Cada norma la marca distinto:',
                  en: 'A long vowel is held longer, and it also changes the meaning. Each standard marks it differently:',
                  pt: 'Uma vogal longa é sustentada por mais tempo, e também muda o significado. Cada norma a marca de um jeito:' },
              ],
              table: { head: [{ es: 'Curso', en: 'Course', pt: 'Curso' }, { es: 'Se escribe', en: 'Written as', pt: 'Se escreve' }, { es: 'Ejemplo', en: 'Example', pt: 'Exemplo' }], rows: [
                [COURSE.nhn, { es: 'macrón', en: 'macron', pt: 'mácron' }, 'ātl, nāwi, ōme'],
                [COURSE.nci, { es: 'macrón', en: 'macron', pt: 'mácron' }, 'ātl, nāhui, ōme'],
                [COURSE.hus, { es: 'acento', en: 'accent', pt: 'acento' }, 'atáj, búk, kalám'],
                [COURSE.yua, { es: 'vocal doble', en: 'double vowel', pt: 'vogal dupla' }, 'k\'aaba\', taata'],
                [COURSE.tcf, { es: 'vocal doble', en: 'double vowel', pt: 'vogal dupla' }, 'ñuu, yáá'],
              ] } },
            { h: { es: 'Glotalizadas', en: 'Glottalized consonants', pt: 'Glotalizadas' }, p: [
                { es: 'En téenek y en maya, una consonante seguida de comilla (ch\', k\', t\', ts\') se dice con un golpe en la garganta. Es un solo sonido y no se separa al silabear: k\'iin, ts\'íib en maya; bat\'aw (ba-t\'aw) en téenek.',
                  en: 'In Téenek and Maya, a consonant followed by a quote mark (ch\', k\', t\', ts\') is said with a push from the throat. It is a single sound and isn’t split when dividing syllables: k\'iin, ts\'íib in Maya; bat\'aw (ba-t\'aw) in Téenek.',
                  pt: 'Em téenek e em maia, uma consoante seguida de apóstrofo (ch\', k\', t\', ts\') é dita com um golpe na garganta. É um só som e não se separa ao dividir as sílabas: k\'iin, ts\'íib em maia; bat\'aw (ba-t\'aw) em téenek.' },
            ] },
            { h: { es: 'Tonos', en: 'Tones', pt: 'Tons' }, p: [
                { es: 'En tlapaneco el tono de la voz cambia la palabra: diin es caña y di̱in es guayaba. Se escribe con acento (alto), sin marca (medio) o con rayita debajo (bajo). En maya, el acento sobre una vocal larga marca tono alto: áak\'ab, óox.',
                  en: 'In Tlapanec the pitch of the voice changes the word: diin is cane and di̱in is guava. It is written with an accent (high), no mark (mid) or a line underneath (low). In Maya, an accent on a long vowel marks high tone: áak\'ab, óox.',
                  pt: 'No tlapaneco o tom da voz muda a palavra: diin é cana e di̱in é goiaba. Escreve-se com acento (alto), sem marca (médio) ou com um tracinho embaixo (baixo). Em maia, o acento sobre uma vogal longa marca tom alto: áak\'ab, óox.' },
            ] },
            { h: { es: 'Otros sonidos', en: 'Other sounds', pt: 'Outros sons' }, list: [
                { es: 'x suena como sh en todos los cursos: xōchitl, ixi\'im, xu̱wán.', en: 'x sounds like sh in every course: xōchitl, ixi\'im, xu̱wán.', pt: 'x soa como sh (o «x» de «xícara») em todos os cursos: xōchitl, ixi\'im, xu̱wán.' },
                { es: 'tl es un solo sonido en náhuatl; al final de la palabra se queda en la sílaba anterior: xō-chitl, ne-wātl.', en: 'tl is a single sound in Nahuatl; at the end of a word it stays with the previous syllable: xō-chitl, ne-wātl.', pt: 'tl é um só som em náhuatl; no fim da palavra fica na sílaba anterior: xō-chitl, ne-wātl.' },
                { es: 'kh, ph, th en tlapaneco llevan un soplo de aire: akho (cuatro), aphu (cuello).', en: 'kh, ph, th in Tlapanec carry a puff of air: akho (four), aphu (neck).', pt: 'kh, ph, th no tlapaneco levam um sopro de ar: akho (quatro), aphu (pescoço).' },
            ] },
        ],
        refs: [],
    },
]

/** Texto en el idioma de la app (si falta, el español; un texto simple se queda igual). */
export const tx = (v) => (v && typeof v === 'object' ? v[lang()] || v.es : v ?? '')

export const sortedPosts = () => [...BLOG_POSTS].sort((a, b) => b.date.localeCompare(a.date))
export const postBySlug = (slug) => BLOG_POSTS.find((p) => p.slug === slug) || null
export const fmtDate = (iso) => new Date(iso + 'T12:00:00').toLocaleDateString(dateLocale(), { day: 'numeric', month: 'long', year: 'numeric' })
