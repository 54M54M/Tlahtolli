// Novedades para las personas que usan la app (/novedades).
// Escrito para usuarios, no para desarrolladores: qué cambió y qué significa para ellos.
// El detalle técnico de cada versión está en /doc/changelog.
//
// Para agregar una versión: ponla AL INICIO del arreglo.
//   version: '4.1.0' (o null si no tuvo número) · date: 'AAAA-MM-DD' o 'AAAA-MM'
//   type: 'nuevo' | 'mejora' | 'correccion'
export const CHANGELOG = [
    {
        version: '4.16.0',
        date: '2026-12-14',
        title: 'Marcos, repaso de errores y apoyo en Ko-fi',
        items: [
            { type: 'nuevo', text: 'Marcos para tu perfil: se ven alrededor de tu avatar en tu perfil, la tabla de la semana y Novedades. Unos se ganan con logros y rachas, otro se compra en el Tianquiz y el de Cempasúchil solo se consigue en diciembre. Elígelo en Editar perfil › Cambiar marco.' },
            { type: 'nuevo', text: 'Repaso de errores en el Tianquiz: unos ejercicios con las palabras que más fallas. Al terminarlo ganas tomīn una vez al día.' },
            { type: 'nuevo', text: 'Puedes apoyar el proyecto en Ko-fi. Support (un aporte): tu energía se recupera más rápido y recibes el marco Corazón. Plus (membresía mensual): energía ilimitada, tomīn diarios y el marco Tonatiuh. Las lecciones siguen siendo gratis e iguales para todos.' },
            { type: 'mejora', text: 'Al terminar una lección la EXP sube poco a poco y aparece un mensaje según tus aciertos, tu tiempo y tu EXP.' },
            { type: 'mejora', text: '«No puedo escribir ahora» ahora pide confirmación antes de saltar los ejercicios de escribir.' },
            { type: 'mejora', text: 'Al inicio de cada curso ves quién ayudó a hacerlo posible.' },
            { type: 'mejora', text: 'La racha tiene más frases de ánimo y la portada ya está en inglés.' },
        ],
    },
    {
        version: '4.15.0',
        date: '2026-12-13',
        title: 'La app en inglés',
        items: [
            { type: 'nuevo', text: 'Ya puedes usar la app en inglés: menús, botones, avisos y correos. Cámbialo en Ajustes › Preferencias › Idioma de la app, o con el botón ES / EN al iniciar sesión o crear tu cuenta.' },
            { type: 'nuevo', text: 'El idioma se guarda en tu cuenta: se usa en todos tus dispositivos, en los correos y en los avisos.' },
            { type: 'mejora', text: 'Por ahora las lecciones de cada curso se enseñan desde el español; la traducción al inglés llegará curso por curso.' },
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
        version: '3.6.0',
        date: '2026-11',
        title: 'Náhuatl central y tének',
        items: [
            { type: 'nuevo', text: 'Curso completo de náhuatl central (nhn) con ortografía moderna y macrones para las vocales largas.' },
            { type: 'nuevo', text: 'Curso completo de tének de San Luis Potosí (hus), con la norma de escritura del INALI.' },
            { type: 'nuevo', text: 'Sistema de escritura de cada lengua en el glosario, con ejemplos del curso.' },
            { type: 'mejora', text: 'Ya no hay idioma por defecto: al crear tu cuenta eliges qué lengua aprender.' },
            { type: 'correccion', text: 'Los logros muestran su nombre e ícono correctos.' },
        ],
    },
    {
        version: null,
        date: '2026-04',
        title: 'Tu avance, guardado en el servidor',
        items: [
            { type: 'nuevo', text: 'Tu cuenta, tu progreso y tus logros se guardan en el servidor, no solo en tu navegador.' },
            { type: 'mejora', text: 'Cambia de idioma desde el encabezado sin recargar la página.' },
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
            { type: 'nuevo', text: 'Niveles, unidades y lecciones con ejercicios.' },
            { type: 'nuevo', text: 'Perfil, progreso y logros.' },
            { type: 'nuevo', text: 'Navegación para teléfono y computadora.' },
        ],
    },
]

const MONTHS = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre']

/** '2026-11-18' → '18 de noviembre de 2026' · '2026-11' → 'noviembre de 2026' */
export function formatChangelogDate(d) {
    const [y, m, day] = d.split('-').map(Number)
    return day ? `${day} de ${MONTHS[m - 1]} de ${y}` : `${MONTHS[m - 1]} de ${y}`
}
