import { lang, dateLocale } from '../../i18n/index.js'

// Novedades para las personas que usan la app (/novedades).
// Escrito para usuarios, no para desarrolladores: qué cambió y qué significa para ellos.
// El detalle técnico de cada versión está en /doc/changelog.
//
// Para agregar una versión: ponla AL INICIO del arreglo.
//   version: '4.1.0' (o null si no tuvo número) · date: 'AAAA-MM-DD' o 'AAAA-MM'
//   type: 'nuevo' | 'mejora' | 'correccion'
//   title y text: texto en español, o { es, en, pt } para que salga en el idioma de la app.
//   Cada idioma va en todas las versiones desde que se agregó: inglés desde la 4.15.0, portugués desde la 4.17.0.
//   Si falta un idioma se muestra el español.
export const CHANGELOG = [
    {
        version: '4.21.0',
        date: '2026-12-25',
        title: { es: 'Tabla de la semana con más gente', en: 'Weekly leaderboard with more people', pt: 'Tabela da semana com mais gente' },
        items: [
            { type: 'nuevo', text: {
                es: 'La tabla de la semana tiene su propia vista (en «Más» o en el menú lateral): cada lunes te toca un grupo de hasta 13 personas de todos los idiomas. Las líneas con flecha marcan los primeros y los últimos puestos.',
                en: 'The weekly leaderboard has its own screen (under «More» or in the side menu): every Monday you join a group of up to 13 people from all languages. The lines with arrows mark the top and bottom places.',
                pt: 'A tabela da semana tem sua própria tela (em «Mais» ou no menu lateral): toda segunda-feira você entra em um grupo de até 13 pessoas de todos os idiomas. As linhas com seta marcam os primeiros e os últimos lugares.',
            } },
            { type: 'nuevo', text: {
                es: 'Si quedas en 1.º, 2.º o 3.er lugar, te lo decimos al entrar a la tabla, y el lunes te llega un aviso si quedaste en los primeros o en los últimos puestos.',
                en: 'If you finish 1st, 2nd or 3rd, we tell you when you open the leaderboard, and on Monday you get a notification if you finished in the top or bottom places.',
                pt: 'Se você ficar em 1º, 2º ou 3º lugar, avisamos ao abrir a tabela, e na segunda-feira chega um aviso se você ficou nos primeiros ou nos últimos lugares.',
            } },
            { type: 'nuevo', text: {
                es: 'En Novedades ves cuando un amigo queda en el podio de su tabla, termina su primera lección de un idioma o saca un perfecto. Cada novedad va en su propia tarjeta.',
                en: 'In News you see when a friend makes the podium of their leaderboard, finishes their first lesson in a language or gets a perfect score. Each item has its own card.',
                pt: 'Em Novidades você vê quando um amigo fica no pódio da tabela, termina a primeira lição de um idioma ou tira nota perfeita. Cada novidade fica em seu próprio cartão.',
            } },
        ],
    },
    {
        version: '4.20.0',
        date: '2026-12-24',
        title: { es: 'Blog y portada más corta', en: 'Blog and a shorter home page', pt: 'Blog e página inicial mais curta' },
        items: [
            { type: 'nuevo', text: {
                es: 'Nuevo blog: cómo se arma cada curso, de qué fuentes sale, cómo se eligió su escritura y los sonidos que el español no tiene.',
                en: 'New blog: how each course is built, which sources it comes from, how its spelling was chosen and the sounds Spanish doesn’t have.',
                pt: 'Novo blog: como cada curso é montado, de quais fontes vem, como sua escrita foi escolhida e os sons que o espanhol não tem.',
            } },
            { type: 'mejora', text: {
                es: 'En la portada, los idiomas disponibles aparecen justo después de la presentación.',
                en: 'On the home page, the available languages now appear right after the introduction.',
                pt: 'Na página inicial, os idiomas disponíveis aparecem logo depois da apresentação.',
            } },
            { type: 'correccion', text: {
                es: 'Al terminar la bienvenida, la pantalla de racha ya no muestra la barra de avance ni se ve cortada.',
                en: 'When you finish the welcome lesson, the streak screen no longer shows the progress bar or looks cut off.',
                pt: 'Ao terminar a lição de boas-vindas, a tela de sequência não mostra mais a barra de progresso nem aparece cortada.',
            } },
        ],
    },
    {
        version: '4.19.0',
        date: '2026-12-23',
        title: { es: 'Mantenimiento sin perder tu avance', en: 'Maintenance without losing your progress', pt: 'Manutenção sem perder seu progresso' },
        items: [
            { type: 'mejora', text: {
                es: 'Si la app entra en mantenimiento unos minutos, puedes seguir estudiando: verás «En mantenimiento» arriba y tus lecciones se guardan en el teléfono hasta que termine.',
                en: 'If the app goes into maintenance for a few minutes, you can keep studying: you will see «Under maintenance» at the top and your lessons are saved on your phone until it ends.',
                pt: 'Se o app entrar em manutenção por alguns minutos, você pode continuar estudando: verá «Em manutenção» no topo e suas lições ficam salvas no celular até terminar.',
            } },
        ],
    },
    {
        version: '4.18.2',
        date: '2026-12-23',
        title: { es: 'Pie de página y bloqueo', en: 'Footer and blocking', pt: 'Rodapé e bloqueio' },
        items: [
            { type: 'mejora', text: {
                es: 'El pie de la portada muestra todos los idiomas publicados.',
                en: 'The home page footer shows all published languages.',
                pt: 'O rodapé da página inicial mostra todos os idiomas publicados.',
            } },
            { type: 'mejora', text: {
                es: 'Al bloquear a alguien, el aviso se ve como los demás de la app y Toch te acompaña.',
                en: 'When you block someone, the notice looks like the rest of the app and Toch keeps you company.',
                pt: 'Ao bloquear alguém, o aviso tem a mesma aparência dos outros do app e o Toch te acompanha.',
            } },
        ],
    },
    {
        version: '4.18.1',
        date: '2026-12-23',
        title: { es: 'Racha, avisos y ajustes', en: 'Streak, notices and tweaks', pt: 'Sequência, avisos e ajustes' },
        items: [
            { type: 'mejora', text: {
                es: 'Terminar la lección de bienvenida ya cuenta para tu racha del día.',
                en: 'Finishing the welcome lesson now counts toward your daily streak.',
                pt: 'Terminar a lição de boas-vindas agora conta para a sua sequência do dia.',
            } },
            { type: 'correccion', text: {
                es: 'El curso que eliges aparece en «Mis cursos» desde el primer momento.',
                en: 'The course you choose shows up in «My courses» right away.',
                pt: 'O curso que você escolhe aparece em «Meus cursos» desde o primeiro momento.',
            } },
            { type: 'correccion', text: {
                es: 'Los premios de tomīn salen en el idioma de la app.',
                en: 'Tomīn rewards appear in the app language.',
                pt: 'Os prêmios de tomīn aparecem no idioma do app.',
            } },
            { type: 'nuevo', text: {
                es: 'Si la app queda fuera de servicio, verás un aviso de mantenimiento en lugar de errores. Tu avance queda guardado.',
                en: 'If the app goes out of service, you will see a maintenance notice instead of errors. Your progress stays saved.',
                pt: 'Se o app ficar fora do ar, você verá um aviso de manutenção em vez de erros. Seu progresso fica salvo.',
            } },
            { type: 'mejora', text: {
                es: 'Toch te acompaña cuando te quedas sin energía o sin vidas, al salir de una lección, al dejar de seguir a alguien y al eliminar tu cuenta. Los avisos de la app ahora se ven igual.',
                en: 'Toch keeps you company when you run out of energy or lives, when you leave a lesson, when you unfollow someone and when you delete your account. The app\'s notices now look the same.',
                pt: 'O Toch te acompanha quando você fica sem energia ou sem vidas, ao sair de uma lição, ao deixar de seguir alguém e ao excluir sua conta. Os avisos do app agora têm a mesma aparência.',
            } },
            { type: 'nuevo', text: {
                es: 'Ya estamos en Facebook: encuentra el enlace al pie de la portada.',
                en: 'We are now on Facebook: find the link at the bottom of the home page.',
                pt: 'Agora estamos no Facebook: encontre o link no rodapé da página inicial.',
            } },
        ],
    },
    {
        version: '4.18.0',
        date: '2026-12-21',
        title: { es: 'La app en portugués', en: 'The app in Portuguese', pt: 'O app em português' },
        items: [
            { type: 'nuevo', text: {
                es: 'Ya puedes usar la app en portugués de Brasil: menús, botones, avisos y correos. Cámbialo en Ajustes › Preferencias › Idioma de la app, o con el botón de idioma.',
                en: 'You can now use the app in Brazilian Portuguese: menus, buttons, notices and emails. Change it in Settings › Preferences › App language, or with the language button.',
                pt: 'Agora você pode usar o app em português do Brasil: menus, botões, avisos e e-mails. Mude em Ajustes › Preferências › Idioma do app, ou com o botão de idioma.',
            } },
            { type: 'nuevo', text: {
                es: 'Botón de idioma en la portada: arriba en la computadora y en la barra de abajo en el celular.',
                en: 'Language button on the home page: at the top on a computer and in the bottom bar on a phone.',
                pt: 'Botão de idioma na página inicial: em cima no computador e na barra de baixo no celular.',
            } },
            { type: 'nuevo', text: {
                es: 'La portada muestra los cursos con su familia, su variante y cuántos niveles, unidades, palabras y ejercicios tienen. Desliza el carrusel o abre «Ver todos los idiomas» para buscarlos por familia.',
                en: 'The home page shows the courses with their family, their variant and how many levels, units, words and exercises they have. Swipe the carousel or open «See all languages» to search them by family.',
                pt: 'A página inicial mostra os cursos com sua família, sua variante e quantos níveis, unidades, palavras e exercícios têm. Deslize o carrossel ou abra «Ver todos os idiomas» para buscá-los por família.',
            } },
            { type: 'mejora', text: {
                es: 'Si eliges un curso en la portada, al entrar o crear tu cuenta te lleva directo a ese curso.',
                en: 'If you choose a course on the home page, signing in or creating your account takes you straight to it.',
                pt: 'Se você escolher um curso na página inicial, ao entrar ou criar sua conta você vai direto para ele.',
            } },
            { type: 'mejora', text: {
                es: 'Los logros, el glosario y Novedades salen en el idioma de la app.',
                en: 'Achievements, the glossary and News appear in the app language.',
                pt: 'As conquistas, o glossário e as Novidades aparecem no idioma do app.',
            } },
        ],
    },
    {
        version: '4.17.1',
        date: '2026-12-20',
        title: { es: "Me'phaa", en: "Me'phaa", pt: "Me'phaa" },
        items: [
            { type: 'nuevo', text: {
                es: "Curso de me'phaa (tcf) de San Luis Acatlán, Guerrero, variante tlapaneco central bajo, con la norma de escritura del INALI: 6 niveles y su sistema de escritura en el glosario.",
                en: "Me'phaa course (tcf) from San Luis Acatlán, Guerrero, Lower Central Tlapanec variant, with INALI's writing standard: 6 levels and its writing system in the glossary.",
                pt: "Curso de me'phaa (tcf) de San Luis Acatlán, Guerrero, variante tlapaneco central baixo, com a norma de escrita do INALI: 6 níveis e seu sistema de escrita no glossário.",
            } },
            { type: 'mejora', text: {
                es: 'El curso se armó a partir de investigación y todavía no tiene revisión de hablantes: si ves algo que se dice distinto, repórtalo desde la app.',
                en: 'The course was built from research and has not been reviewed by speakers yet: if you see something said differently, report it from the app.',
                pt: 'O curso foi feito a partir de pesquisa e ainda não foi revisado por falantes: se você vir algo que se diz diferente, informe pelo app.',
            } },
        ],
    },
    {
        version: '4.17.0',
        date: '2026-12-18',
        title: { es: 'Nivel rápido con vidas', en: 'Quick level with lives', pt: 'Nível rápido com vidas' },
        items: [
            { type: 'nuevo', text: {
                es: 'Nivel rápido renovado: antes de empezar te explica la prueba, son 8 ejercicios y tienes 3 vidas en lugar de gastar energía. Termina con menos de 3 errores y se abre el siguiente nivel.',
                en: 'Quick level renewed: before starting it explains the test, there are 8 exercises and you have 3 lives instead of spending energy. Finish with fewer than 3 mistakes and the next level opens.',
                pt: 'Nível rápido renovado: antes de começar ele explica o teste, são 8 exercícios e você tem 3 vidas em vez de gastar energia. Termine com menos de 3 erros e o próximo nível é aberto.',
            } },
            { type: 'mejora', text: {
                es: 'Si se te acaban las vidas puedes intentarlo de nuevo, hasta 3 veces al día por nivel.',
                en: 'If you run out of lives you can try again, up to 3 times a day per level.',
                pt: 'Se suas vidas acabarem, você pode tentar de novo, até 3 vezes por dia por nível.',
            } },
            { type: 'correccion', text: {
                es: 'Al terminar un nivel rápido, la EXP que ves es la que ganas: como en una lección, hasta 100.',
                en: 'When you finish a quick level, the EXP you see is the EXP you earn: like a lesson, up to 100.',
                pt: 'Ao terminar um nível rápido, a EXP que você vê é a que ganha: como numa lição, até 100.',
            } },
            { type: 'nuevo', text: {
                es: 'En tus primeros ejercicios te recordamos que puedes tocar las palabras subrayadas para ver lo que significan.',
                en: 'In your first exercises we remind you that you can tap the underlined words to see what they mean.',
                pt: 'Nos seus primeiros exercícios lembramos que você pode tocar nas palavras sublinhadas para ver o que significam.',
            } },
            { type: 'nuevo', text: {
                es: 'Diccionario en el Centro de práctica: busca las palabras que ya viste (en el idioma o en español), filtra por nivel y toca una para ver su desglose.',
                en: 'Dictionary in the Practice center: search the words you have already seen (in the language or in Spanish), filter by level and tap one to see its breakdown.',
                pt: 'Dicionário no Centro de prática: busque as palavras que você já viu (no idioma ou em espanhol), filtre por nível e toque numa para ver sua decomposição.',
            } },
            { type: 'nuevo', text: {
                es: 'El memorama ahora da premio: tomīn en tus primeros memoramas del día y, una vez al día, un intento más de nivel rápido que sirve en cualquier nivel.',
                en: 'The memory game now gives rewards: tomīn in your first memory games of the day and, once a day, one more quick level attempt that works on any level.',
                pt: 'O jogo da memória agora dá prêmios: tomīn nos seus primeiros jogos do dia e, uma vez por dia, mais uma tentativa de nível rápido que vale em qualquer nível.',
            } },
            { type: 'mejora', text: {
                es: 'Al elegir un idioma ves a Toch y una barra con el avance; si tarda más de lo normal, te avisamos.',
                en: 'When you choose a language you see Toch and a progress bar; if it takes longer than usual, we let you know.',
                pt: 'Ao escolher um idioma você vê o Toch e uma barra com o progresso; se demorar mais que o normal, avisamos.',
            } },
            { type: 'mejora', text: {
                es: 'Las familias de lenguas aparecen con su nombre: Yuto-nahua, Maya y Oto-mangue.',
                en: 'Language families appear with their name: Uto-Aztecan, Mayan and Oto-Manguean.',
                pt: 'As famílias de línguas aparecem com seu nome: Uto-asteca, Maia e Oto-mangue.',
            } },
            { type: 'correccion', text: {
                es: 'Tus recordatorios ya no se apagan cuando tu sesión vence; solo al cerrar sesión.',
                en: 'Your reminders no longer turn off when your session expires; only when you sign out.',
                pt: 'Seus lembretes não se desligam mais quando sua sessão expira; só ao sair da conta.',
            } },
        ],
    },
    {
        version: '4.16.2',
        date: '2026-12-16',
        title: { es: 'Maya yucateco', en: 'Yucatec Maya' },
        items: [
            { type: 'nuevo', text: {
                es: 'Curso de maya yucateco (yua), variante peninsular de Yucatán, Campeche y Quintana Roo, con el alfabeto maya de 1984: 6 niveles y su sistema de escritura en el glosario.',
                en: 'Yucatec Maya course (yua), the peninsular variant of Yucatán, Campeche and Quintana Roo, with the 1984 Maya alphabet: 6 levels and its writing system in the glossary.',
            } },
            { type: 'mejora', text: {
                es: 'El curso se armó a partir de investigación y todavía no tiene revisión de hablantes: si ves algo que se dice distinto, repórtalo desde la app.',
                en: 'The course was built from research and has not been reviewed by speakers yet: if you see something said differently, report it from the app.',
            } },
        ],
    },
    {
        version: '4.16.1',
        date: '2026-12-15',
        title: { es: 'Náhuatl clásico', en: 'Classical Nahuatl' },
        items: [
            { type: 'nuevo', text: {
                es: 'Curso de náhuatl clásico (nci), el de los siglos XVI y XVII en el valle de México, con la ortografía tradicional de Molina y Carochi y macrones para las vocales largas: 6 niveles y su silabario en el glosario.',
                en: 'Classical Nahuatl course (nci), the language of the 16th and 17th centuries in the Valley of Mexico, with the traditional spelling of Molina and Carochi and macrons for long vowels: 6 levels and its syllabary in the glossary.',
            } },
            { type: 'mejora', text: {
                es: 'El curso se armó con fuentes históricas y todavía no tiene revisión de especialistas: si ves algo que se dice distinto, repórtalo desde la app.',
                en: 'The course was built from historical sources and has not been reviewed by specialists yet: if you see something said differently, report it from the app.',
            } },
        ],
    },
    {
        version: '4.16.0',
        date: '2026-12-14',
        title: { es: 'Marcos, repaso de errores y apoyo en Ko-fi', en: 'Frames, mistakes review and support on Ko-fi' },
        items: [
            { type: 'nuevo', text: {
                es: 'Marcos para tu perfil: se ven alrededor de tu avatar en tu perfil, la tabla de la semana y Novedades. Unos se ganan con logros y rachas, otros con eventos: Cempasúchil en octubre y noviembre, Navidad en diciembre. Toca tu avatar en el perfil para elegirlo.',
                en: 'Frames for your profile: they show around your avatar on your profile, the weekly table and News. Some are earned with achievements and streaks, others with events: Cempasúchil in October and November, Christmas in December. Tap your avatar on your profile to choose one.',
            } },
            { type: 'nuevo', text: {
                es: 'Repaso de errores en el Tianquiz: unos ejercicios con las palabras que más fallas. Al terminarlo ganas tomīn una vez al día.',
                en: 'Mistakes review in the Tianquiz: a few exercises with the words you miss the most. When you finish it you earn tomīn once a day.',
            } },
            { type: 'nuevo', text: {
                es: 'Centro de práctica: en el botón «Más» de la barra están Novedades y el Centro de práctica, con el memorama (voltea cartas y une cada palabra con su traducción) y el repaso de errores.',
                en: 'Practice center: the «More» button in the bar has News and the Practice center, with the memory game (flip cards and match each word with its translation) and the mistakes review.',
            } },
            { type: 'mejora', text: {
                es: 'Los repasos tienen el mismo diseño que las lecciones y, al salir, te preguntan antes de perder lo que llevas.',
                en: 'Reviews have the same design as lessons and, when you leave, they ask before you lose your progress.',
            } },
            { type: 'nuevo', text: {
                es: 'Puedes apoyar el proyecto en Ko-fi. Support (un aporte): tu energía se recupera más rápido y recibes el marco Corazón. Plus (membresía mensual): energía ilimitada, tomīn diarios y el marco Tonatiuh. Las lecciones siguen siendo gratis e iguales para todos.',
                en: 'You can support the project on Ko-fi. Support (a one-time contribution): your energy recovers faster and you get the Heart frame. Plus (monthly membership): unlimited energy, daily tomīn and the Tonatiuh frame. Lessons are still free and the same for everyone.',
            } },
            { type: 'mejora', text: {
                es: 'Al terminar una lección la EXP sube poco a poco y aparece un mensaje según tus aciertos, tu tiempo y tu EXP.',
                en: 'When you finish a lesson your EXP goes up little by little and a message appears based on your correct answers, your time and your EXP.',
            } },
            { type: 'mejora', text: {
                es: '«No puedo escribir ahora» ahora pide confirmación antes de saltar los ejercicios de escribir.',
                en: "«I can't type right now» now asks for confirmation before skipping the writing exercises.",
            } },
            { type: 'mejora', text: {
                es: 'Al inicio de cada curso ves quién ayudó a hacerlo posible.',
                en: 'At the start of each course you see who helped make it possible.',
            } },
            { type: 'mejora', text: {
                es: 'La racha tiene más frases de ánimo y la portada ya está en inglés.',
                en: 'The streak has more words of encouragement and the home page is now in English.',
            } },
        ],
    },
    {
        version: '4.15.0',
        date: '2026-12-13',
        title: { es: 'La app en inglés', en: 'The app in English' },
        items: [
            { type: 'nuevo', text: {
                es: 'Ya puedes usar la app en inglés: menús, botones, avisos y correos. Cámbialo en Ajustes › Preferencias › Idioma de la app, o con el botón ES / EN al iniciar sesión o crear tu cuenta.',
                en: 'You can now use the app in English: menus, buttons, notices and emails. Change it in Settings › Preferences › App language, or with the ES / EN button when you sign in or create your account.',
            } },
            { type: 'nuevo', text: {
                es: 'El idioma se guarda en tu cuenta: se usa en todos tus dispositivos, en los correos y en los avisos.',
                en: 'The language is saved in your account: it is used on all your devices, in emails and in notices.',
            } },
            { type: 'mejora', text: {
                es: 'Por ahora las lecciones de cada curso se enseñan desde el español; la traducción al inglés llegará curso por curso.',
                en: "For now each course's lessons are taught from Spanish; the English translation will come course by course.",
            } },
        ],
    },
    {
        version: '4.14.1',
        date: '2026-12-13',
        title: 'Pistas y sonidos de las letras',
        items: [
            { type: 'correccion', text: 'Las pistas de la burbuja en las lecciones ya muestran la frase correcta: si hay varias formas («forma común», «otra forma»), la de la que se pide.' },
            { type: 'mejora', text: 'Glosario: cada letra muestra cómo suena (x = sh, hu = w, vocales largas = aa) y al tocarla (o una de sus sílabas, también en náhuatl) ves sus sílabas con su sonido (xa = sha) y un ejemplo.' },
            { type: 'correccion', text: 'La ventana para invitar a una racha ya no queda detrás del menú.' },
            { type: 'nuevo', text: 'Ya puedes apoyar el proyecto en Ko-fi desde Ajustes. No da tomīn ni ventajas en la app.' },
        ],
    },
    {
        version: '4.14.0',
        date: '2026-12-12',
        title: 'Novedades de tus amigos',
        items: [
            { type: 'nuevo', text: 'Novedades: una sección nueva en el menú (la carta con corazón) con lo de tus amigos, es decir, las personas que sigues y te siguen.' },
            { type: 'nuevo', text: 'Tabla de la semana: tú y tus amigos ordenados por la EXP ganada desde el lunes. Se reinicia cada lunes.' },
            { type: 'nuevo', text: 'Rachas con amigos: invita a un amigo y su racha crece cada día que estudien los dos. Ves quién falta hoy.' },
            { type: 'nuevo', text: 'Choques de mano 🙌: cuando un amigo sube de nivel, cumple un reto de racha o gana un logro, aparece en Novedades para que le choques la mano. A quien se la chocas le llega un aviso.' },
            { type: 'mejora', text: 'Las solicitudes para seguirte, los seguidores nuevos y las invitaciones a racha llegan a Novedades, con el puntito rojo en su ícono.' },
            { type: 'nuevo', text: 'Si un chimalli cuidó tu racha, al abrir la app te lo decimos.' },
            { type: 'nuevo', text: 'Logros nuevos: «Racha salvada», «Primera compra» en el Tianquiz y «Costal lleno» (500 tomīn ganados).' },
            { type: 'mejora', text: 'En Ajustes, el enlace a esta página ahora se llama «Qué hay de nuevo».' },
        ],
    },
    {
        version: '4.13.0',
        date: '2026-12-11',
        title: 'Tomīn, chimalli y Tianquiz',
        items: [
            { type: 'nuevo', text: 'Tomīn: la moneda de la app. Se gana jugando (al terminar lecciones y niveles rápidos, sin errores y al cumplir retos de racha) y, al final de la lección, cae a tu costal. Nunca se compra con dinero.' },
            { type: 'nuevo', text: 'Chimalli: protector de racha. Si un día no estudias, cuida tu racha solo. Guardas hasta 2 y cada lunes recibes uno gratis. En la semana de tu racha, el día que te cuidó sale con el escudo.' },
            { type: 'nuevo', text: 'Tianquiz: gasta tus tomīn en chimalli o en energía. Se llega desde la energía de Inicio y desde el chimalli en tu racha.' },
            { type: 'nuevo', text: 'Al tocar la energía en Inicio ves cuándo sube el siguiente punto y cómo recuperarla: un repaso rápido gratis (unos ejercicios de lo que ya viste) o con tomīn.' },
            { type: 'mejora', text: 'Los retos de racha, subir de nivel y desbloquear logros ahora dan tomīn.' },
            { type: 'mejora', text: 'En tu perfil, los logros desbloqueados ahora tienen el mismo diseño que los que llevas en proceso.' },
            { type: 'nuevo', text: 'Notificaciones por tipo: elige si quieres el recordatorio diario, los avisos de seguidores, o ambos, y la hora del recordatorio.' },
            { type: 'nuevo', text: 'Si fallas 2 ejercicios seguidos te damos ánimo; si sigues fallando, hacemos una ronda para corregir lo que se te complicó, sin gastar energía. Antes de cada uno sale «Un consejo»: tu respuesta junto a la correcta, con la diferencia marcada, y un mini ejercicio.' },
        ],
    },
    {
        version: '4.12.0',
        date: '2026-12-09',
        title: 'Avisos de seguidores',
        items: [
            { type: 'nuevo', text: 'Aviso en el teléfono cuando alguien empieza a seguirte o te manda una solicitud, aunque la app esté cerrada (si activaste los recordatorios). Si te siguen varias personas seguidas llega un solo aviso, y nunca entre las 10 de la noche y las 7 de la mañana.' },
            { type: 'mejora', text: 'Al tocar el aviso se abre Perfil → Amigos en Seguidores o Solicitudes. Si estás a media lección, no te saca de ella.' },
            { type: 'mejora', text: 'Aquetzalli y Yohualli aparecen en los ejercicios junto a los demás personajes.' },
            { type: 'mejora', text: 'Ajustes ahora tiene su propio botón (el engrane arriba de tu perfil), con «Buscar actualizaciones» para traer la versión más reciente al momento.' },
            { type: 'mejora', text: 'Ajustes ordenado como lista: Preferencias, Perfil, Notificaciones, Cursos y Privacidad, más Soporte (Cómo se usa, Sugerencias, Créditos). Cerrar sesión queda al final y pide confirmación.' },
            { type: 'nuevo', text: 'Sonidos y vibración en los ejercicios, y nuevas preferencias: apagar animaciones, mensajes de motivación o la pantalla de racha al terminar.' },
            { type: 'mejora', text: 'Sin conexión, el menú de abajo sigue a la mano en todas las pantallas que lo tienen; en Agregar amigos solo se avisa en las sugerencias.' },
            { type: 'mejora', text: 'En «Selecciona los pares», cada par equivocado cuesta energía al momento, igual que cualquier respuesta incorrecta.' },
            { type: 'correccion', text: 'Un doble toque en Verificar ya no se salta el resultado del ejercicio (lecciones y nivel rápido).' },
            { type: 'correccion', text: '«No puedo escribir ahora» ya no se encima con el cuadro de texto cuando el teclado está abierto.' },
        ],
    },
    {
        version: '4.10.0',
        date: '2026-12-05',
        title: 'Personas que quizá conozcas',
        items: [
            { type: 'nuevo', text: '«No puedo escribir ahora» en los ejercicios de escribir: los salta durante 15 minutos sin contar como error ni gastar energía. Útil en computadora, donde los macrones cuestan.' },
            { type: 'mejora', text: 'Nuevas ilustraciones de los personajes de los ejercicios, completas y sin recortes.' },
            { type: 'mejora', text: 'Al terminar «Selecciona los pares» aparece un mensaje de ánimo antes de seguir.' },
            { type: 'correccion', text: 'La pantalla de racha solo aparece en la lección que la enciende ese día.' },
            { type: 'mejora', text: 'Al pasar un nivel rápido te lleva directo al nivel que desbloqueaste.' },
            { type: 'mejora', text: 'En Inicio, el idioma y la energía se quedan arriba al bajar; en Inicio y en cada nivel el encabezado flota y las tarjetas pasan completas por detrás.' },
            { type: 'correccion', text: 'Al salir de una lección (al terminarla, sin energía o al cerrarla) vuelves al nivel con la vista en la unidad en la que vas.' },
            { type: 'nuevo', text: 'En Agregar amigos salen personas que quizá conozcas: quien te sigue, a quién siguen tus amigos (con cuántos de ellos lo siguen) y quien estudia tu mismo idioma. De 10 en 10.' },
            { type: 'nuevo', text: 'Puntito rojo en Perfil cuando alguien empieza a seguirte o te manda una solicitud; dentro de Perfil se pasa a la pestaña Amigos.' },
            { type: 'nuevo', text: 'Descargar mis datos (Perfil → Editar perfil): un archivo con todo lo que la app guarda de tu cuenta.' },
            { type: 'mejora', text: 'Los perfiles privados dicen «Solicitar» en lugar de «Seguir».' },
            { type: 'nuevo', text: 'Mis cursos (toca «Cursos» en tu perfil): cambia de idioma o quita los que ya no estudias. Quitar uno borra tu avance en él; tu XP, nivel y logros se quedan.' },
            { type: 'mejora', text: 'Si tu perfil es privado, las solicitudes para seguirte tienen su propia pestaña en Amigos, con el número de pendientes.' },
            { type: 'mejora', text: 'Quitar a un seguidor pide confirmación con el diseño de la app.' },
            { type: 'mejora', text: 'Después de reportar un perfil puedes bloquearlo desde el mismo aviso.' },
            { type: 'correccion', text: 'En computadora, el panel de la derecha (racha y estadísticas) vuelve a tener scroll, sin barra visible como en Inicio.' },
            { type: 'mejora', text: 'Todos los botones con relieve tienen la misma base y el mismo alto, tengan fondo o borde.' },
            { type: 'mejora', text: 'Espaciado parejo en el celular: la misma distancia a los lados, bajo el título y entre tarjetas en Inicio, niveles, Glosario, Estadísticas y Perfil.' },
        ],
    },
    {
        version: '4.9.0',
        date: '2026-12-03',
        title: 'Perfiles y amigos',
        items: [
            { type: 'nuevo', text: 'Perfiles: entra al perfil de otras personas para ver su racha, nivel, XP y cursos. Solo se muestra el usuario; nunca el nombre ni el correo.' },
            { type: 'nuevo', text: 'Seguir: sigue a otras personas y mira tus seguidores y a quién sigues en Perfil → Amigos. Si se siguen los dos, son amigos.' },
            { type: 'nuevo', text: 'Perfil privado (Perfil → Ajustes → Preferencias de aprendizaje): solo te ven tus seguidores y quien quiera seguirte te manda una solicitud.' },
            { type: 'nuevo', text: 'Insignia de colaborador para las personas hablantes que dieron material a un curso; desde Créditos se llega a su perfil.' },
            { type: 'nuevo', text: 'Agregar amigos: busca a otras personas por su usuario desde Perfil → Amigos.' },
            { type: 'nuevo', text: 'Bloquear y reportar desde el menú ⋯ del perfil de otra persona. Quien bloqueas deja de verte y de seguirte; desbloquéalo en Preferencias de aprendizaje.' },
            { type: 'mejora', text: 'Si abres el enlace de un perfil sin haber iniciado sesión, al entrar te lleva a ese perfil.' },
            { type: 'mejora', text: 'El usuario ya no admite espacios: se quitan mientras escribes o pegas.' },
            { type: 'nuevo', text: 'Compartir tu perfil con código QR y enlace para copiar (Perfil → Amigos → Compartir).' },
            { type: 'mejora', text: 'En los cursos del perfil sale el idioma que elegiste aunque todavía no hagas lecciones.' },
            { type: 'correccion', text: 'La flecha de volver entre perfiles y la búsqueda de amigos ya no se queda dando vueltas.' },
            { type: 'mejora', text: 'Dejar de seguir pide confirmación con el diseño de la app.' },
        ],
    },
    {
        version: '4.8.0',
        date: '2026-12-01',
        title: 'Tu racha, a la vista',
        items: [
            { type: 'nuevo', text: 'Página de créditos (Perfil → Ajustes, o al pie de la página): las personas hablantes que dieron y revisaron el material de cada curso.' },
            { type: 'mejora', text: 'Si tienes el recordatorio activo, la app se actualiza sola al llegar un aviso, aunque no la abras.' },
            { type: 'nuevo', text: 'En Estadísticas, la racha tiene su propia tarjeta: fuego, los días de la semana, el reto de días y tu mejor racha. Se ve en gris si hoy todavía no estudias, y los días de una racha pasada salen con el fuego apagado.' },
            { type: 'nuevo', text: 'Al terminar una lección o un nivel rápido, el fuego se enciende y suma tu día de racha.' },
            { type: 'correccion', text: 'Frases con «él / ella» ya no se cortan en «él»: salen completas en masculino o femenino («él está cansado», «ella está cansada») y se acepta cualquiera de las dos.' },
            { type: 'mejora', text: 'Los avisos del recordatorio traen al conejo: con lupa en la mañana y con megáfono en el último aviso del día.' },
            { type: 'mejora', text: 'Preferencias de aprendizaje en su propia pantalla (Perfil → Ajustes).' },
            { type: 'mejora', text: 'Recordatorio diario sin elegir hora: hasta 3 avisos al día (9 a. m., 3 p. m. y 8 p. m.) mientras no hayas estudiado en ningún idioma. Al entrar te preguntamos si lo quieres activar.' },
            { type: 'mejora', text: 'En Estadísticas, la casilla de la racha ahora muestra los días estudiados en el idioma.' },
        ],
    },
    {
        version: '4.7.0',
        date: '2026-12-01',
        title: 'Recordatorio diario',
        items: [
            { type: 'nuevo', text: 'Recordatorio diario: en Perfil → Preferencias elige la hora y te avisamos si ese día aún no has estudiado. En iPhone, primero instala la app.' },
            { type: 'correccion', text: 'El logro «Estudiante comprometido» ya cuenta el tiempo de todas las lecciones, no solo el del nivel rápido. El tiempo que ya llevabas también se suma.' },
        ],
    },
    {
        version: '4.6.2',
        date: '2026-11-28',
        title: 'Pistas con desglose',
        items: [
            { type: 'nuevo', text: 'Enlace a nuestra cuenta de X (@tlahtolcalli) en el pie de página y en Novedades, donde publicamos los avances.' },
            { type: 'nuevo', text: 'Página 404: si un enlace no existe ahora te lo decimos, en vez de mandarte al inicio sin avisar.' },
            { type: 'mejora', text: 'Más protección: límite de intentos al iniciar sesión, crear cuenta o recuperar la contraseña, y encabezados de seguridad en el sitio.' },
            { type: 'mejora', text: 'Estadísticas de visitas sin cookies ni datos personales (GoatCounter); el aviso de privacidad lo explica.' },
            { type: 'mejora', text: 'Las aclaraciones de la frase (como «forma común» o «a ustedes») salen en letra chica debajo del globo y ya no hay que armarlas como parte de la respuesta.' },
            { type: 'correccion', text: 'En la opción múltiple ya no aparecen dos respuestas que signifiquen lo mismo (por ejemplo, dos formas de decir «bien»).' },
            { type: 'mejora', text: 'Al entrar a Inicio o a un nivel, la pantalla baja sola hasta el nivel o la unidad donde vas.' },
            { type: 'correccion', text: 'Nivel, XP, racha y estadísticas se actualizan al volver a la app, aunque hayas estudiado en otro dispositivo.' },
            { type: 'nuevo', text: 'Reporta un problema en cualquier ejercicio con la bandera del cuadro de resultado; llega directo al equipo.' },
            { type: 'nuevo', text: '«Cómo se usa» ahora tiene su propia página, paso a paso.' },
            { type: 'mejora', text: 'Estadísticas de aprendizaje más claras: cada indicador dice qué cuenta.' },
            { type: 'nuevo', text: 'Nuevo ejercicio «Selecciona los pares»: une cada palabra con su traducción.' },
            { type: 'nuevo', text: 'Al tocar una palabra subrayada ves su pronunciación y, si la tiene, cada parte de la palabra con su significado.' },
            { type: 'mejora', text: 'Los botones con relieve se aplican en toda la app, desde la página de inicio.' },
            { type: 'mejora', text: 'Si la frase es pregunta, todas las opciones llevan signo de pregunta; si no, ninguna.' },
            { type: 'mejora', text: 'Fichas más grandes en el teléfono y frases más claras para armar ("el nombre de él/ella").' },
            { type: 'mejora', text: 'El botón Verificar sube con el teclado y ya no salen sugerencias del corrector al escribir.' },
            { type: 'correccion', text: 'Las unidades terminadas ya no se marcan como la unidad actual.' },
            { type: 'correccion', text: 'El nivel rápido y la lección muestran el número de nivel y unidad correcto; el globo de la bienvenida se ve igual que en las lecciones.' },
        ],
    },
    {
        version: '4.6.1',
        date: '2026-11-24',
        title: 'Botones a tu gusto',
        items: [
            { type: 'mejora', text: 'Los ejercicios de opción múltiple siempre tienen 4 opciones, y las preguntas salen todas con signo o todas sin él.' },
            { type: 'mejora', text: 'Las opciones y las fichas tienen el mismo diseño en toda la app.' },
            { type: 'nuevo', text: 'En Perfil → Ajustes puedes elegir botones con relieve o planos.' },
        ],
    },
    {
        version: '4.6.0',
        date: '2026-11-24',
        title: 'Lecciones que te ayudan a recordar',
        items: [
            { type: 'nuevo', text: 'Las palabras nuevas se presentan primero ("Palabra nueva") y vuelven a aparecer en la misma lección para que las reconozcas.' },
            { type: 'nuevo', text: 'Arma frases con fichas: toca las palabras en orden para traducir.' },
            { type: 'nuevo', text: 'Repaso: cada lección trae palabras de unidades anteriores.' },
            { type: 'mejora', text: 'Lo que respondes mal se repite al final de la lección ("Error anterior").' },
        ],
    },
    {
        version: '4.5.0',
        date: '2026-11-22',
        title: 'Tu racha cuenta',
        items: [
            { type: 'nuevo', text: 'Racha de días: cuántos días seguidos llevas estudiando, en tu perfil y en tus estadísticas, junto con tu mejor racha. El fuego cambia de color: rojo desde 50 días, morado desde 200 y azul desde 500.' },
            { type: 'correccion', text: '"Días estudiados" ahora cuenta días distintos (antes sumaba uno por lección).' },
            { type: 'mejora', text: 'Al restablecer tu contraseña se cierra tu sesión en todos tus dispositivos.' },
            { type: 'mejora', text: 'Las frases largas en los diálogos de las lecciones ahora se acomodan bien en pantallas pequeñas.' },
            { type: 'nuevo', text: 'Puedes ver la versión de la app en Perfil → Ajustes.' },
            { type: 'correccion', text: 'El encabezado de inicio queda centrado en todos los teléfonos y el glosario ya no muestra un recuadro vacío.' },
            { type: 'mejora', text: 'Al cambiar de idioma, "Continuar" solo se activa si eliges uno distinto al actual.' },
        ],
    },
    {
        version: '4.4.0',
        date: '2026-11-22',
        title: 'Sigue aprendiendo sin internet',
        items: [
            { type: 'nuevo', text: 'Si se va el internet a media lección, puedes terminarla: tu avance se guarda en tu dispositivo y se envía solo cuando vuelve la conexión.' },
            { type: 'mejora', text: 'Sin conexión puedes seguir viendo lo que ya habías abierto (inicio, niveles, lecciones). El aviso de "Sin conexión" solo tapa la pantalla si esa sección nunca se había cargado.' },
            { type: 'correccion', text: 'Las lecciones cuentan en el día correcto (hora de México), también las que terminaste sin conexión.' },
        ],
    },
    {
        version: '4.3.0',
        date: '2026-11-22',
        title: 'Instálala como app',
        items: [
            { type: 'nuevo', text: 'Instala Tlahtolcalli en tu teléfono o computadora: abre al instante, sin la barra del navegador.' },
            { type: 'nuevo', text: 'Si te quedas sin internet, la app te avisa en lugar de mostrar un error del navegador.' },
            { type: 'nuevo', text: 'Cuando hay una versión nueva, la app te avisa para actualizar (nunca a media lección).' },
            { type: 'mejora', text: 'Al mantener presionado el ícono: accesos directos a continuar, glosario y estadísticas.' },
        ],
    },
    {
        version: '4.2.0',
        date: '2026-11-21',
        title: 'Recupera tu cuenta y lección de bienvenida',
        items: [
            { type: 'nuevo', text: '¿Olvidaste tu contraseña? Pide un enlace con tu usuario o tu correo y crea una nueva.' },
            { type: 'nuevo', text: 'Al elegir un idioma nuevo, una lección de bienvenida de 5 preguntas te muestra cómo funcionan las lecciones. No gasta energía.' },
            { type: 'mejora', text: 'Si intentas registrarte con un usuario o correo que ya tiene cuenta, la app te ofrece recuperar tu contraseña.' },
        ],
    },
    {
        version: '4.1.1',
        date: '2026-11-21',
        title: 'Guía de uso y origen del contenido',
        items: [
            { type: 'nuevo', text: 'La portada explica paso a paso cómo usar la app, con capturas de cada pantalla.' },
            { type: 'mejora', text: 'Aclaramos de dónde viene el contenido: los cursos se crearon a partir de investigación en fuentes publicadas; el de náhuatl incorpora los comentarios de un hablante y ninguno tiene todavía una revisión completa de hablantes nativos.' },
        ],
    },
    {
        version: '4.0.2',
        date: '2026-11-18',
        title: 'Direcciones más limpias',
        items: [
            { type: 'mejora', text: 'La dirección de niveles y lecciones muestra tu idioma (por ejemplo /app/leccion/nhn) en lugar de un número.' },
            { type: 'mejora', text: 'Si abres esa dirección desde un marcador o un enlace, te lleva a tu nivel o lección en curso.' },
            { type: 'nuevo', text: 'La portada explica qué significa Tlahtolcalli y las otras formas de escribirlo.' },
        ],
    },
    {
        version: '4.0.1',
        date: '2026-11-18',
        title: 'Ajustes después del cambio',
        items: [
            { type: 'correccion', text: 'El botón Volver de los niveles y del glosario regresa al inicio de la app, no a la portada.' },
            { type: 'correccion', text: 'Los niveles y lecciones bloqueados ya no se abren escribiendo su dirección: hay que desbloquearlos primero.' },
            { type: 'mejora', text: 'La portada muestra pantallas reales de los cursos de náhuatl central y tének.' },
        ],
    },
    {
        version: '4.0.0',
        date: '2026-11-18',
        title: 'Una sola casa para Tlahtolcalli',
        items: [
            { type: 'nuevo', text: 'La página con toda la información del proyecto ahora es la portada de la app.' },
            { type: 'nuevo', text: 'Inicia sesión o crea tu cuenta desde una ventana sobre la portada, sin cambiar de página.' },
            { type: 'nuevo', text: 'Esta página de novedades, para que sepas qué cambia en cada versión.' },
            { type: 'nuevo', text: 'Aviso de privacidad y términos del servicio.' },
            { type: 'mejora', text: 'La app vive ahora en /app. Los enlaces anteriores siguen funcionando.' },
            { type: 'mejora', text: 'Fuera de las lecciones ya no aparece el aviso de “recargar el sitio”.' },
        ],
    },
    {
        version: '3.9.0',
        date: '2026-11-17',
        title: 'Entra con Google',
        items: [
            { type: 'nuevo', text: 'Inicia sesión o regístrate con tu cuenta de Google.' },
            { type: 'nuevo', text: 'Si entras con Google por primera vez, eliges tu nombre de usuario antes de empezar.' },
            { type: 'nuevo', text: 'Las cuentas creadas con Google pueden crear una contraseña desde Editar perfil.' },
        ],
    },
    {
        version: '3.8.0',
        date: '2026-11-17',
        title: 'Verificación de correo y perfil completo',
        items: [
            { type: 'nuevo', text: 'Verifica tu correo con un enlace. Si no lo has hecho, la app te lo recuerda y puedes reenviarlo.' },
            { type: 'nuevo', text: 'Editar perfil: cambia tu nombre, tu usuario, tu contraseña y tu correo, o elimina tu cuenta.' },
            { type: 'mejora', text: 'Cambiar de correo pide confirmar el nuevo y avisa al anterior.' },
            { type: 'mejora', text: 'Puedes cambiar tu nombre de usuario una vez cada 30 días.' },
            { type: 'mejora', text: 'Las contraseñas nuevas deben tener al menos 8 caracteres.' },
        ],
    },
    {
        version: '3.7.0',
        date: '2026-11',
        title: 'Cuentas más seguras',
        items: [
            { type: 'mejora', text: 'Tu sesión usa un token que vence: cada persona solo puede ver y modificar sus propios datos.' },
            { type: 'mejora', text: 'Los cursos cargan más rápido.' },
        ],
    },
    {
        version: '3.6.2',
        date: '2026-11',
        title: 'Tének',
        items: [
            { type: 'nuevo', text: 'Curso completo de tének de San Luis Potosí (hus), con la norma de escritura del INALI. Reemplaza al curso de téenek del inicio (tkoc).' },
        ],
    },
    {
        version: '3.6.1',
        date: '2026-11',
        title: 'Náhuatl central',
        items: [
            { type: 'nuevo', text: 'Curso completo de náhuatl central (nhn) con ortografía moderna y macrones para las vocales largas. Reemplaza al curso de náhuatl del inicio (nhce).' },
            { type: 'nuevo', text: 'Sistema de escritura de cada lengua en el glosario, con ejemplos del curso.' },
        ],
    },
    {
        version: '3.6.0',
        date: '2026-04',
        title: 'Tu avance, guardado en el servidor',
        items: [
            { type: 'nuevo', text: 'Tu cuenta, tu progreso y tus logros se guardan en el servidor, no solo en tu navegador.' },
            { type: 'mejora', text: 'Cambia de idioma desde el encabezado sin recargar la página.' },
            { type: 'mejora', text: 'Ya no hay idioma por defecto: al crear tu cuenta eliges qué lengua aprender.' },
            { type: 'correccion', text: 'Los logros muestran su nombre e ícono correctos.' },
        ],
    },
    {
        version: '3.5.0',
        date: '2025-12-17',
        title: 'Energía en toda la app',
        items: [
            { type: 'nuevo', text: 'La energía se mantiene igual en toda la app y se recupera con el tiempo.' },
            { type: 'nuevo', text: 'Aviso cuando no tienes energía suficiente para empezar o cuando se te acaba a media lección.' },
            { type: 'correccion', text: 'El cronómetro de la lección ya no falla cuando se acaba la energía.' },
        ],
    },
    {
        version: '3.4.0',
        date: '2025-12-11',
        title: 'Nuevo selector de idioma',
        items: [
            { type: 'mejora', text: 'Selector de idioma rediseñado, agrupado por familia lingüística.' },
            { type: 'correccion', text: 'Arreglos de diseño en teléfonos.' },
        ],
    },
    {
        version: '3.3.0',
        date: '2025-11-25',
        title: 'Personajes en los ejercicios',
        items: [
            { type: 'nuevo', text: 'Personajes ilustrados acompañan los ejercicios.' },
            { type: 'mejora', text: 'Mensaje al terminar una unidad y desbloqueo de niveles más claros.' },
            { type: 'mejora', text: 'Más vocabulario.' },
        ],
    },
    {
        version: '3.2.0',
        date: '2025-11-15',
        title: 'Lecciones renovadas',
        items: [
            { type: 'nuevo', text: 'Pronunciación al pasar el cursor o tocar las palabras clave.' },
            { type: 'nuevo', text: 'Paso directo al siguiente nivel al terminar.' },
            { type: 'mejora', text: 'Ejercicios del nivel 6 y vocabulario ampliado.' },
        ],
    },
    {
        version: '3.0.0',
        date: '2025-11-08',
        title: 'La app por dentro, de nuevo',
        items: [
            { type: 'mejora', text: 'Reestructuración completa de la app para crecer a más lenguas.' },
        ],
    },
    {
        version: '2.0.0',
        date: '2025-10-17',
        title: 'Estadísticas',
        items: [
            { type: 'nuevo', text: 'Vista de estadísticas: palabras aprendidas, lecciones perfectas y días de estudio.' },
            { type: 'mejora', text: 'Pantallas de carga y mejoras en la interfaz.' },
        ],
    },
    {
        version: '1.3.0',
        date: '2025-10-16',
        title: 'Identidad visual y glosario',
        items: [
            { type: 'nuevo', text: 'Identidad visual de Tlahtolcalli.' },
            { type: 'nuevo', text: 'Glosario con diccionario y sistema de escritura.' },
        ],
    },
    {
        version: '1.0.0',
        date: '2025-04-28',
        title: 'Primera versión',
        items: [
            { type: 'nuevo', text: 'Primeros cursos: náhuatl (nhce) y téenek (tkoc).' },
            { type: 'nuevo', text: 'Niveles, unidades y lecciones con ejercicios.' },
            { type: 'nuevo', text: 'Perfil, progreso y logros.' },
            { type: 'nuevo', text: 'Navegación para teléfono y computadora.' },
        ],
    },
]

const MONTHS = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre']

/** '2026-11-18' → '18 de noviembre de 2026' · '2026-11' → 'noviembre de 2026' (en inglés y portugués, con su formato) */
export function formatChangelogDate(d) {
    const [y, m, day] = d.split('-').map(Number)
    if (lang() !== 'es') {
        const opts = day ? { day: 'numeric', month: 'long', year: 'numeric' } : { month: 'long', year: 'numeric' }
        return new Intl.DateTimeFormat(dateLocale(), opts).format(new Date(y, m - 1, day || 1))
    }
    return day ? `${day} de ${MONTHS[m - 1]} de ${y}` : `${MONTHS[m - 1]} de ${y}`
}

/** Texto de una versión en el idioma de la app: un texto suelto (español) o { es, en, pt }; si falta, el español. */
export function changelogText(v) {
    return v && typeof v === 'object' ? (v[lang()] ?? v.es) : v
}

/** ¿Esta versión tiene todos sus textos en el idioma de la app? */
export function isTranslated(release, l = lang()) {
    if (l === 'es') return true
    const ok = (v) => v && typeof v === 'object' && !!v[l]
    return ok(release.title) && release.items.every((it) => ok(it.text))
}
