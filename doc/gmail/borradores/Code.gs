/**
 * Tlahtolcalli · Borradores de respuesta para los reportes que llegan a Gmail.
 *
 * Corre cada 15 min en la cuenta contacto.tlahtolcalli@gmail.com. Busca correos nuevos con las
 * etiquetas Tlahtolcalli/Revisar, Tlahtolcalli/Reportar y Tlahtolcalli/Proponer y deja un BORRADOR
 * con la plantilla (banner de Toch + datos del reporte) dirigido a quien escribió.
 * Sin emojis en el asunto ni caracteres fuera del BMP en el cuerpo: GmailApp los rompe (salen ������);
 * en el HTML van como entidades (&#128075;).
 * Nunca envía nada: tú revisas el borrador, escribes el mensaje y das Enviar.
 *
 * No toca la base de datos (Neon no se despierta). El correo del usuario sale del Reply-To
 * que pone el back en los reportes; en Proponer es el remitente.
 *
 * Instalación: doc/gmail/borradores/README.md
 */

const CONFIG = {
  // Carpeta pública donde viven los banners (f/mm-ui-tlahtolcalli/public/mail/)
  BANNERS_URL: 'https://tlahtolcalli.netlify.app/mail/',
  APP_URL: 'https://tlahtolcalli.netlify.app/app',
  PROJECT_EMAIL: 'contacto.tlahtolcalli@gmail.com',
  SIGNATURE: 'Sam',
  LABEL_DONE: 'Tlahtolcalli/Borrador listo',
  LABEL_NO_EMAIL: 'Tlahtolcalli/Sin correo',
  SEARCH_DAYS: 3,        // solo mira correos de los últimos N días
  KEEP_IDS_DAYS: 30,     // cuánto recuerda los correos ya procesados
  EVERY_MINUTES: 15,
};

const LABELS = ['Tlahtolcalli/Revisar', 'Tlahtolcalli/Reportar', 'Tlahtolcalli/Proponer'];

// Tipos de respuesta
const TYPES = {
  // Reporte desde un ejercicio (lo manda el back: [Revisar] Ejercicio · …)
  ejercicio: {
    banner: 'banner-revisando.png',
    subject: f => f.frase ? `Tu reporte sobre "${f.frase}"` : 'Tu reporte en Tlahtolcalli',
    intro: 'Gracias por avisarnos. Ya estamos revisando el ejercicio que nos reportaste.',
    rows: f => [
      // Sin la unidad: el reporte trae su id en la base, no el número que ve el usuario
      ['Ejercicio', f.instruccion],
      ['Frase', f.frase],
      ['Tu respuesta', f.respuesta],
      ['Estado', 'En revisión'],
    ],
  },
  // Reporte de un perfil (lo manda el back: [Reportar] Perfil · @…)
  perfil: {
    banner: 'banner-revisando.png',
    subject: () => 'Recibimos tu reporte de un perfil',
    intro: 'Gracias por ayudarnos a cuidar la comunidad. Recibimos tu reporte y lo vamos a revisar.',
    rows: f => [['Perfil reportado', f.perfil], ['Estado', 'En revisión']],
  },
  // Correos que escribe la gente desde la landing (mailto)
  correccion: {
    banner: 'banner-revisando.png',
    subject: () => 'Recibimos tu corrección',
    intro: 'Gracias por escribirnos. Ya estamos revisando la corrección que nos mandaste.',
    rows: () => [['Estado', 'En revisión']],
  },
  error: {
    banner: 'banner-revisando.png',
    subject: () => 'Recibimos tu reporte',
    intro: 'Gracias por avisarnos. Ya estamos revisando lo que nos contaste.',
    rows: () => [['Estado', 'En revisión']],
  },
  propuesta: {
    banner: 'banner-propuesta.png',
    subject: f => `Gracias por tu propuesta${f.tema ? ': ' + f.tema : ''}`,
    intro: '¡Gracias por escribirnos y por querer sumar a Tlahtolcalli!',
    rows: f => (f.tema ? [['Tema', f.tema]] : []),
  },
};

/** Lo llama el activador cada 15 min. */
function crearBorradores() {
  const done = loadDone_();
  const labelDone = label_(CONFIG.LABEL_DONE);
  const labelNoEmail = label_(CONFIG.LABEL_NO_EMAIL);
  let created = 0;

  LABELS.forEach(labelName => {
    GmailApp.search(`label:"${labelName}" newer_than:${CONFIG.SEARCH_DAYS}d`, 0, 50).forEach(thread => {
      thread.getMessages().forEach(msg => {
        const id = msg.getId();
        if (done[id] || msg.isDraft()) return;
        const kind = kindOf_(msg, labelName);
        if (!kind) return; // p. ej. una respuesta tuya dentro del hilo

        done[id] = Date.now();
        const to = recipient_(msg, kind);
        if (!to) {
          thread.addLabel(labelNoEmail);
          console.warn(`Sin correo de destino: ${msg.getSubject()}`);
          return;
        }
        draft_(to, kind, parse_(msg, kind));
        thread.addLabel(labelDone);
        created++;
      });
    });
  });

  saveDone_(done);
  if (created) console.log(`Borradores creados: ${created}`);
}

/**
 * Ejecútala UNA vez a mano: marca como procesado lo que ya está en el buzón (para no llenar
 * Borradores con reportes viejos) y crea el activador cada 15 min.
 */
function instalar() {
  const done = loadDone_();
  LABELS.forEach(labelName => {
    GmailApp.search(`label:"${labelName}" newer_than:${CONFIG.SEARCH_DAYS}d`, 0, 100)
      .forEach(t => t.getMessages().forEach(m => { done[m.getId()] = Date.now(); }));
  });
  saveDone_(done);
  label_(CONFIG.LABEL_DONE);
  label_(CONFIG.LABEL_NO_EMAIL);

  ScriptApp.getProjectTriggers()
    .filter(t => t.getHandlerFunction() === 'crearBorradores')
    .forEach(t => ScriptApp.deleteTrigger(t));
  ScriptApp.newTrigger('crearBorradores').timeBased().everyMinutes(CONFIG.EVERY_MINUTES).create();
  console.log('Listo: activador creado. Los reportes nuevos generarán borradores.');
}

/** Prueba: borrador del último reporte de ejercicio, dirigido a ti mismo. No marca nada. */
function probarUltimoReporte() {
  const thread = GmailApp.search('label:"Tlahtolcalli/Revisar" subject:"Ejercicio"', 0, 1)[0];
  if (!thread) return console.log('No hay reportes de ejercicio en Tlahtolcalli/Revisar');
  const msg = thread.getMessages().pop();
  const fields = parse_(msg, 'ejercicio');
  draft_(CONFIG.PROJECT_EMAIL, 'ejercicio', fields);
  console.log(`Borrador de prueba (para ti). Destino real: ${recipient_(msg, 'ejercicio') || 'sin Reply-To'}`, fields);
}

// ───────────────────────── datos del correo ─────────────────────────

/** Qué tipo de correo es; null si no hay que responderlo. */
function kindOf_(msg, labelName) {
  const subject = msg.getSubject();
  // Reportes que manda el back por Brevo (el remitente llega como contacto.tlahtolcalli@…brevosend.com)
  if (/^\[Revisar\] Ejercicio ·/.test(subject)) return 'ejercicio';
  if (/^\[Reportar\] Perfil ·/.test(subject)) return 'perfil';
  // Lo demás que sale del proyecto (tus respuestas, pruebas) no se responde
  if (isFromProject_(msg.getFrom())) return null;
  return { 'Tlahtolcalli/Revisar': 'correccion', 'Tlahtolcalli/Reportar': 'error', 'Tlahtolcalli/Proponer': 'propuesta' }[labelName];
}

function recipient_(msg, kind) {
  const fromBack = kind === 'ejercicio' || kind === 'perfil';
  const email = extractEmail_(fromBack ? msg.getReplyTo() : (msg.getReplyTo() || msg.getFrom()));
  return email && !isFromProject_(email) ? email : null;
}

function parse_(msg, kind) {
  if (kind !== 'ejercicio' && kind !== 'perfil') {
    const name = (msg.getFrom().match(/^"?([^"<]+?)"?\s*</) || [])[1] || '';
    return {
      usuario: name.trim(),
      tema: msg.getSubject().replace(/^\s*(re|fwd?):\s*/i, '').replace(/\[(Proponer|Revisar|Reportar)\]\s*/i, '').trim(),
    };
  }
  // Reportes del back: el texto plano trae líneas «Clave: valor»
  const body = msg.getPlainBody();
  const get = key => {
    const all = [...body.matchAll(new RegExp('^' + key + ': (.*)$', 'gm'))];
    return all.length ? all[all.length - 1][1].trim() : '';
  };
  const noId = s => s.replace(/\s*\(id \d+\)\s*$/, '');
  return {
    usuario: noId(kind === 'perfil' ? get('Reporta') : get('Usuario')),
    instruccion: get('Instrucción').replace(/:\s*$/, ''),
    frase: get('Frase'),
    respuesta: get('Respuesta del usuario'),
    perfil: noId(get('Perfil reportado')),
  };
}

function draft_(to, kind, fields) {
  const type = TYPES[kind];
  GmailApp.createDraft(to, type.subject(fields), plain_(type, fields), {
    htmlBody: html_(type, fields),
    name: 'Tlahtolcalli',
  });
}

// ───────────────────────── plantilla ─────────────────────────

function html_(type, f) {
  const rows = type.rows(f).filter(r => r[1]);
  const table = rows.length ? `
    <tr><td style="padding:8px 36px 8px;">
      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background:#f4faf8;border:1px solid #d3ece6;border-radius:12px;">
        <tr><td style="padding:16px 20px 6px;font-size:12px;font-weight:700;letter-spacing:1.5px;text-transform:uppercase;color:#146b5b;">Tu reporte</td></tr>
        <tr><td style="padding:0 20px 16px;">
          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="font-size:14px;line-height:1.5;">
            ${rows.map(([k, v]) => `<tr><td style="padding:4px 0;color:#6b7a7e;width:140px;vertical-align:top;">${esc_(k)}</td><td style="padding:4px 0;${k === 'Estado' ? 'font-weight:700;color:#146b5b;' : ''}">${esc_(v)}</td></tr>`).join('')}
          </table>
        </td></tr>
      </table>
    </td></tr>` : '';

  return `
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background:#f2f4f3;">
<tr><td align="center" style="padding:24px 12px;">
  <table role="presentation" width="600" cellpadding="0" cellspacing="0" border="0" style="width:100%;max-width:600px;background:#ffffff;border-radius:16px;overflow:hidden;font-family:'Segoe UI',Roboto,Helvetica,Arial,sans-serif;color:#162125;">
    <tr><td style="line-height:0;font-size:0;">
      <img src="${CONFIG.BANNERS_URL}${type.banner}" width="600" alt="Tlahtolcalli · Toch" style="display:block;width:100%;max-width:600px;height:auto;border:0;">
    </td></tr>
    <tr><td style="padding:32px 36px 8px;">
      <p style="margin:0 0 16px;font-size:18px;font-weight:700;">Hola${f.usuario ? ', ' + esc_(f.usuario) : ''} &#128075;</p>
      <p style="margin:0 0 16px;font-size:15px;line-height:1.6;">${esc_(type.intro)}</p>
      <p style="margin:0 0 16px;font-size:15px;line-height:1.6;background:#fff3c4;padding:8px 10px;border-radius:6px;">&#9999;&#65039; ESCRIBE AQUÍ TU RESPUESTA (borra este recuadro)</p>
    </td></tr>
    ${table}
    <tr><td align="center" style="padding:28px 36px 8px;">
      <a href="${CONFIG.APP_URL}" style="display:inline-block;background:#146b5b;color:#ffffff;text-decoration:none;font-weight:700;font-size:15px;padding:13px 28px;border-radius:999px;">Seguir aprendiendo</a>
    </td></tr>
    <tr><td style="padding:24px 36px 28px;">
      <p style="margin:0;font-size:15px;line-height:1.6;">Gracias por ayudarnos a mejorar Tlahtolcalli.<br><b>${esc_(CONFIG.SIGNATURE)}</b> · Tlahtolcalli</p>
    </td></tr>
    <tr><td style="background:#0e1517;padding:18px 36px;font-size:12px;line-height:1.6;color:#a3a3a3;">
      <span style="color:#2bb59a;font-weight:700;">Tlahtolcalli</span> · Aprende lenguas originarias de México<br>
      <a href="https://x.com/tlahtolcalli" style="color:#a3a3a3;">X @tlahtolcalli</a> &nbsp;·&nbsp;
      <a href="https://tlahtolcalli.netlify.app/novedades" style="color:#a3a3a3;">Novedades</a> &nbsp;·&nbsp;
      <a href="mailto:${CONFIG.PROJECT_EMAIL}" style="color:#a3a3a3;">${CONFIG.PROJECT_EMAIL}</a>
    </td></tr>
  </table>
</td></tr>
</table>`;
}

function plain_(type, f) {
  const rows = type.rows(f).filter(r => r[1]).map(([k, v]) => `${k}: ${v}`).join('\n');
  return `Hola${f.usuario ? ', ' + f.usuario : ''}\n\n${type.intro}\n\n${rows}\n\nGracias por ayudarnos a mejorar Tlahtolcalli.\n${CONFIG.SIGNATURE} · Tlahtolcalli`;
}

// ───────────────────────── utilidades ─────────────────────────

function label_(name) {
  return GmailApp.getUserLabelByName(name) || GmailApp.createLabel(name);
}

function extractEmail_(raw) {
  const m = String(raw || '').match(/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/);
  return m ? m[0].toLowerCase() : null;
}

function isFromProject_(raw) {
  const email = extractEmail_(raw);
  if (!email) return false;
  const user = CONFIG.PROJECT_EMAIL.split('@')[0];
  return email === CONFIG.PROJECT_EMAIL || (email.startsWith(user + '@') && email.endsWith('brevosend.com'));
}

function esc_(s) {
  return String(s == null ? '' : s)
    .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
}

function loadDone_() {
  const raw = PropertiesService.getScriptProperties().getProperty('done');
  const done = raw ? JSON.parse(raw) : {};
  const limit = Date.now() - CONFIG.KEEP_IDS_DAYS * 86400000;
  Object.keys(done).forEach(id => { if (done[id] < limit) delete done[id]; });
  return done;
}

function saveDone_(done) {
  PropertiesService.getScriptProperties().setProperty('done', JSON.stringify(done));
}
