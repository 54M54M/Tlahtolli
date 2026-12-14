// Monitor · Contenido de los cursos y datos de los jugadores (vocabulario, logros, niveles, unidades, ejercicios…)
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

async function loadVocabulary() {
  const body = document.getElementById('vocab-body'); body.innerHTML = loadingHTML();
  const langId = document.getElementById('vocab-lang-filter')?.value || '';
  try {
    const data = await apiFetch(langId ? `/vocabulary?languageId=${langId}` : '/vocabulary');
    const rows = data?.content ?? data ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="vocab-table">
        <thead><tr><th>ID</th><th>Idioma</th><th>Palabra</th><th>Traducción</th><th>Pronunciación</th><th>Ejemplo</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td><span class="chip chip-green">${getLangCode(r.languageId ?? r.language_id)}</span></td>
          <td><strong>${r.word}</strong></td><td>${r.translation ?? ''}</td>
          <td style="color:var(--muted);font-family:'IBM Plex Mono',monospace;font-size:.72rem">${r.pronunciation ?? ''}</td>
          <td style="color:var(--muted);font-size:.78rem;max-width:180px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.example ?? ''}</td>
          <td><div style="display:flex;gap:6px">
            <button class="btn btn-ghost btn-sm" onclick='editVocab(${JSON.stringify(r).replace(/'/g, "&#39;")})'>Editar</button>
            <button class="btn btn-danger btn-sm" onclick="deleteRecord('vocabulary',${r.id},'loadVocabulary')">Eliminar</button>
          </div></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
function openModalVocab() { resetModal('modal-vocab'); openModal('modal-vocab'); }
function editVocab(r) {
  document.getElementById('vocab-id').value = r.id; document.getElementById('vocab-lang-id').value = r.languageId ?? r.language_id ?? '';
  document.getElementById('vocab-word').value = r.word; document.getElementById('vocab-translation').value = r.translation ?? '';
  document.getElementById('vocab-pron').value = r.pronunciation ?? ''; document.getElementById('vocab-example').value = r.example ?? '';
  document.getElementById('modal-vocab-title').textContent = 'Editar palabra'; openModal('modal-vocab');
}
async function saveVocabulary() {
  const id = strVal('vocab-id');
  const payload = { languageId: numVal('vocab-lang-id'), word: strVal('vocab-word'), translation: strVal('vocab-translation'), pronunciation: strVal('vocab-pron'), example: strVal('vocab-example') };
  try {
    if (id) await apiFetch('/vocabulary/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/vocabulary', { method: 'POST', body: JSON.stringify(payload) });
    toast('Vocabulario guardado ✓'); closeModal('modal-vocab'); resetModal('modal-vocab'); loadVocabulary();
  } catch { }
}

const rarityChip = { common: 'chip-blue', rare: 'chip-amber', epic: 'chip-purple', legendary: 'chip-red' };
async function loadAchievements() {
  const body = document.getElementById('achievements-body'); body.innerHTML = loadingHTML();
  try {
    const data = await apiFetch('/achievements'); const rows = data?.content ?? data ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="ach-table">
        <thead><tr><th>ID</th><th>Título</th><th>Categoría</th><th>XP</th><th>Rareza</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td><span style="margin-right:5px">${r.icon ?? '🏆'}</span><strong>${r.title}</strong></td>
          <td><span class="chip chip-blue">${r.category ?? ''}</span></td>
          <td style="color:var(--amber);font-family:'IBM Plex Mono',monospace">+${r.xpReward ?? r.xp_reward ?? 0}</td>
          <td><span class="chip ${rarityChip[r.rarity] ?? 'chip-blue'}">${r.rarity ?? ''}</span></td>
          <td><div style="display:flex;gap:6px">
            <button class="btn btn-ghost btn-sm" onclick='editAchievement(${JSON.stringify(r).replace(/'/g, "&#39;")})'>Editar</button>
            <button class="btn btn-danger btn-sm" onclick="deleteRecord('achievements',${r.id},'loadAchievements')">Eliminar</button>
          </div></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
function openModalAch() { resetModal('modal-achievement'); openModal('modal-achievement'); }
function editAchievement(r) {
  document.getElementById('ach-id').value = r.id; document.getElementById('ach-title').value = r.title;
  document.getElementById('ach-desc').value = r.description ?? ''; document.getElementById('ach-icon').value = r.icon ?? '';
  document.getElementById('ach-xp').value = r.xpReward ?? r.xp_reward ?? 0; document.getElementById('ach-cat').value = r.category ?? '';
  document.getElementById('ach-rarity').value = r.rarity ?? 'common'; document.getElementById('ach-req').value = r.requirement ?? '';
  document.getElementById('ach-lang-tag').value = r.languageTag ?? r.language_tag ?? '';
  document.getElementById('modal-ach-title').textContent = 'Editar logro'; openModal('modal-achievement');
}
async function saveAchievement() {
  const id = strVal('ach-id');
  const langTagRaw = strVal('ach-lang-tag');
  const payload = {
    title: strVal('ach-title'), description: strVal('ach-desc'), icon: strVal('ach-icon'),
    xpReward: numVal('ach-xp'), category: strVal('ach-cat'), rarity: strVal('ach-rarity'),
    requirement: strVal('ach-req'), languageTag: langTagRaw || null
  };
  try {
    if (id) await apiFetch('/achievements/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/achievements', { method: 'POST', body: JSON.stringify(payload) });
    toast('Logro guardado ✓'); closeModal('modal-achievement'); resetModal('modal-achievement'); loadAchievements();
  } catch { }
}

async function loadLevels() {
  const body = document.getElementById('levels-body'); body.innerHTML = loadingHTML();
  const langId = document.getElementById('levels-lang-filter')?.value || '';
  try {
    const data = await apiFetch(langId ? `/levels?languageId=${langId}` : '/levels'); const rows = data?.content ?? data ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="levels-table">
        <thead><tr><th>ID</th><th>Idioma</th><th>#</th><th>Título</th><th>Nativo</th><th>Gratuito</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td><span class="chip chip-green">${getLangCode(r.languageId ?? r.language_id)}</span></td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.levelNum ?? r.level_num}</td>
          <td><strong>${r.title}</strong></td><td style="color:var(--muted)">${r.titleNative ?? r.title_native ?? ''}</td>
          <td>${(r.isFree ?? r.is_free) ? '<span class="chip chip-green">Sí</span>' : '<span class="chip chip-red">No</span>'}</td>
          <td><div style="display:flex;gap:6px">
            <button class="btn btn-ghost btn-sm" onclick='editLevel(${JSON.stringify(r).replace(/'/g, "&#39;")})'>Editar</button>
            <button class="btn btn-danger btn-sm" onclick="deleteRecord('levels',${r.id},'loadLevels')">Eliminar</button>
          </div></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
function openModalLevel() { resetModal('modal-level'); openModal('modal-level'); }
function editLevel(r) {
  document.getElementById('level-id').value = r.id; document.getElementById('level-lang-id').value = r.languageId ?? r.language_id;
  document.getElementById('level-num').value = r.levelNum ?? r.level_num; document.getElementById('level-color').value = r.color ?? '';
  document.getElementById('level-title').value = r.title; document.getElementById('level-native').value = r.titleNative ?? r.title_native ?? '';
  document.getElementById('level-free').value = r.isFree ?? r.is_free ?? 0;
  document.getElementById('modal-level-title').textContent = 'Editar nivel'; openModal('modal-level');
}
async function saveLevel() {
  const id = strVal('level-id');
  const payload = {
    languageId: numVal('level-lang-id'), levelNum: numVal('level-num'), color: strVal('level-color'),
    title: strVal('level-title'), titleNative: strVal('level-native'), isFree: numVal('level-free')
  };
  try {
    if (id) await apiFetch('/levels/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/levels', { method: 'POST', body: JSON.stringify(payload) });
    toast('Nivel guardado ✓'); closeModal('modal-level'); resetModal('modal-level'); loadLevels();
  } catch { }
}

async function loadUnits() {
  const body = document.getElementById('units-body'); body.innerHTML = loadingHTML();
  try {
    if (!levelsCache.length) { const lv = await apiFetch('/levels').catch(() => []); levelsCache = lv?.content ?? lv ?? []; }
    const data = await apiFetch('/units'); const all = data?.content ?? data ?? []; unitsCache = all;
    const langId = document.getElementById('units-lang-filter')?.value || '';
    const rows = langId ? all.filter(u => unitLangId(u) === +langId) : all;
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="units-table">
        <thead><tr><th>ID</th><th>Idioma · Nivel</th><th>#</th><th>Título</th><th>Objetivo</th><th>Gratuita</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td><span class="chip chip-green">${getLangCode(unitLangId(r))}</span> <span style="font-family:'IBM Plex Mono',monospace">L${levelOf(r.levelId ?? r.level_id)?.levelNum ?? levelOf(r.levelId ?? r.level_id)?.level_num ?? '?'}</span></td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.unitNum ?? r.unit_num}</td>
          <td><strong>${r.title}</strong></td>
          <td style="color:var(--muted);font-size:.78rem;max-width:180px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.objective ?? ''}</td>
          <td>${(r.isFree ?? r.is_free) ? '<span class="chip chip-green">Sí</span>' : '<span class="chip chip-red">No</span>'}</td>
          <td><div style="display:flex;gap:6px">
            <button class="btn btn-ghost btn-sm" onclick='editUnit(${JSON.stringify(r).replace(/'/g, "&#39;")})'>Editar</button>
            <button class="btn btn-danger btn-sm" onclick="deleteRecord('units',${r.id},'loadUnits')">Eliminar</button>
          </div></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
function openModalUnit() { resetModal('modal-unit'); openModal('modal-unit'); }
function editUnit(r) {
  document.getElementById('unit-id').value = r.id; document.getElementById('unit-level-id').value = r.levelId ?? r.level_id;
  document.getElementById('unit-num').value = r.unitNum ?? r.unit_num; document.getElementById('unit-color').value = r.color ?? '';
  document.getElementById('unit-title').value = r.title; document.getElementById('unit-obj').value = r.objective ?? '';
  document.getElementById('unit-grammar').value = r.grammar ?? ''; document.getElementById('unit-free').value = r.isFree ?? r.is_free ?? 0;
  document.getElementById('modal-unit-title').textContent = 'Editar unidad'; openModal('modal-unit');
}
async function saveUnit() {
  const id = strVal('unit-id');
  const payload = {
    levelId: numVal('unit-level-id'), unitNum: numVal('unit-num'), color: strVal('unit-color'),
    title: strVal('unit-title'), objective: strVal('unit-obj'), grammar: strVal('unit-grammar'), isFree: numVal('unit-free')
  };
  try {
    if (id) await apiFetch('/units/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/units', { method: 'POST', body: JSON.stringify(payload) });
    toast('Unidad guardada ✓'); closeModal('modal-unit'); resetModal('modal-unit'); loadUnits();
  } catch { }
}

/* EXERCISES — unitId es la FK directa según schema real */
async function loadExercises() {
  const body = document.getElementById('exercises-body'); body.innerHTML = loadingHTML();
  const type = document.getElementById('ex-type-filter')?.value || '';
  const unitId = document.getElementById('ex-unit-filter')?.value || '';
  // GET /api/exercises solo filtra por type; la unidad se filtra aquí
  const url = '/exercises' + (type ? `?type=${encodeURIComponent(type)}` : '');
  try {
    const data = await apiFetch(url); const all = data?.content ?? data ?? [];
    const rows = unitId ? all.filter(r => (r.unitId ?? r.unit_id) === +unitId) : all;
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="ex-table">
        <thead><tr><th>ID</th><th>Unidad</th><th>Tipo</th><th>Pregunta</th><th>Dificultad</th><th>Pts</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.75rem">${unitLabel(r.unitId ?? r.unit_id)}</td>
          <td><span class="chip chip-blue">${r.exerciseType ?? r.exercise_type}</span></td>
          <td style="max-width:220px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.question ?? ''}</td>
          <td><span class="chip ${diffChip(r.difficulty)}">${r.difficulty ?? ''}</span></td>
          <td style="font-family:'IBM Plex Mono',monospace;color:var(--jade)">${r.points ?? 15}</td>
          <td><div style="display:flex;gap:6px">
            <button class="btn btn-ghost btn-sm" onclick='editExercise(${JSON.stringify(r).replace(/'/g, "&#39;")})'>Editar</button>
            <button class="btn btn-danger btn-sm" onclick="deleteRecord('exercises',${r.id},'loadExercises')">Eliminar</button>
          </div></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
function openModalEx() { resetModal('modal-exercise'); openModal('modal-exercise'); }
function editExercise(r) {
  document.getElementById('ex-id').value = r.id; document.getElementById('ex-unit-id').value = r.unitId ?? r.unit_id ?? '';
  document.getElementById('ex-type').value = r.exerciseType ?? r.exercise_type ?? 'multiple-choice';
  document.getElementById('ex-diff').value = r.difficulty ?? 'easy'; document.getElementById('ex-pts').value = r.points ?? 15;
  document.getElementById('ex-char').value = r.characterRef ?? r.character_ref ?? '';
  document.getElementById('ex-question').value = r.question ?? ''; document.getElementById('ex-answer').value = r.answer ?? '';
  document.getElementById('ex-correct').value = r.correctAns ?? r.correct_ans ?? '';
  document.getElementById('ex-options').value = r.options ?? ''; document.getElementById('ex-explanation').value = r.explanation ?? ''; document.getElementById('ex-placeholder').value = r.placeholder ?? '';
  document.getElementById('modal-ex-title').textContent = 'Editar ejercicio'; openModal('modal-exercise');
}
async function saveExercise() {
  const id = strVal('ex-id');
  const payload = {
    unitId: numVal('ex-unit-id') || null, exerciseType: strVal('ex-type'), difficulty: strVal('ex-diff'),
    points: numVal('ex-pts'), characterRef: strVal('ex-char'), question: strVal('ex-question'),
    answer: strVal('ex-answer'), correctAns: strVal('ex-correct') || null, options: strVal('ex-options') || null,
    explanation: strVal('ex-explanation'), placeholder: strVal('ex-placeholder') || null
  };
  try {
    if (id) await apiFetch('/exercises/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/exercises', { method: 'POST', body: JSON.stringify(payload) });
    toast('Ejercicio guardado ✓'); closeModal('modal-exercise'); resetModal('modal-exercise'); loadExercises();
  } catch { }
}

async function loadLessons() {
  const body = document.getElementById('lessons-body'); body.innerHTML = loadingHTML();
  const unitId = document.getElementById('lessons-unit-filter')?.value || '';
  try {
    const data = await apiFetch(unitId ? `/lessons?unitId=${unitId}` : '/lessons'); const rows = data?.content ?? data ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="lessons-table">
        <thead><tr><th>ID</th><th>Unidad</th><th>#</th><th>Título</th><th>Descripción</th><th>XP</th><th>Gratuita</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.unitId ?? r.unit_id}</td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.lessonNum ?? r.lesson_num}</td>
          <td><strong>${r.title ?? ''}</strong></td>
          <td style="color:var(--muted);font-size:.78rem;max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.description ?? ''}</td>
          <td style="font-family:'IBM Plex Mono',monospace;color:var(--amber)">+${r.xpReward ?? r.xp_reward ?? 0}</td>
          <td>${(r.isFree ?? r.is_free) ? '<span class="chip chip-green">Sí</span>' : '<span class="chip chip-red">No</span>'}</td>
          <td><div style="display:flex;gap:6px">
            <button class="btn btn-ghost btn-sm" onclick='editLesson(${JSON.stringify(r).replace(/'/g, "&#39;")})'>Editar</button>
            <button class="btn btn-danger btn-sm" onclick="deleteRecord('lessons',${r.id},'loadLessons')">Eliminar</button>
          </div></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
async function openModalLesson() {
  if (!unitsCache.length) await refreshDropdowns();
  resetModal('modal-lesson');
  const sel = document.getElementById('lesson-unit-id');
  if (sel) sel.innerHTML = '<option value="">— Selecciona unidad —</option>' +
          unitsCache.map(u => `<option value="${u.id}">U${u.unitNum ?? u.unit_num} · ${u.title}</option>`).join('');
  openModal('modal-lesson');
}
function editLesson(r) {
  document.getElementById('lesson-id').value = r.id;
  document.getElementById('lesson-unit-id').value = r.unitId ?? r.unit_id ?? '';
  document.getElementById('lesson-num').value = r.lessonNum ?? r.lesson_num ?? '';
  document.getElementById('lesson-xp').value = r.xpReward ?? r.xp_reward ?? 10;
  document.getElementById('lesson-title').value = r.title ?? '';
  document.getElementById('lesson-desc').value = r.description ?? '';
  document.getElementById('lesson-free').value = r.isFree ?? r.is_free ?? 0;
  document.getElementById('modal-lesson-title').textContent = 'Editar lección'; openModal('modal-lesson');
}
async function saveLesson() {
  const id = strVal('lesson-id');
  const unitId = selVal('lesson-unit-id');
  const lessonNum = numVal('lesson-num');
  const title = strVal('lesson-title');
  if (!unitId) { toast('Selecciona una unidad', true); return; }
  if (!lessonNum) { toast('El número de lección es requerido', true); return; }
  if (!title) { toast('El título es requerido', true); return; }
  const payload = {
    unitId: +unitId, lessonNum: lessonNum, xpReward: numVal('lesson-xp'),
    title, description: strVal('lesson-desc'), isFree: numVal('lesson-free')
  };
  try {
    if (id) await apiFetch('/lessons/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/lessons', { method: 'POST', body: JSON.stringify(payload) });
    toast('Lección guardada ✓'); closeModal('modal-lesson'); resetModal('modal-lesson'); loadLessons();
  } catch { }
}

async function loadUserAchievements() {
  const body = document.getElementById('user_achievements-body');
  const userId = document.getElementById('ua-user-filter')?.value || '';
  if (!userId) { body.innerHTML = '<div class="empty"><p>Selecciona un usuario para ver sus logros</p></div>'; return; }
  body.innerHTML = loadingHTML();
  try {
    const data = await apiFetch(`/user-achievements?userId=${userId}`); const rows = data?.content ?? data ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="ua-table">
        <thead><tr><th>Logro</th><th>Estado</th><th>Progreso</th><th>XP</th><th>Rareza</th><th>Fecha obtenido</th></tr></thead>
        <tbody>${rows.map(row => {
      // La API devuelve { achievement: {...}, earned, earnedAt, progressPercentage }
      const a = row.achievement ?? row;
      const p = Math.round(row.progressPercentage ?? (row.earned ? 100 : 0));
      return `<tr>
          <td><span style="margin-right:5px">${a.icon || '🏆'}</span><strong>${esc(a.title ?? '')}</strong>
            <div style="font-size:.72rem;color:var(--muted)">${esc(a.description ?? '')}</div></td>
          <td>${row.earned ? '<span class="chip chip-green">✓ Obtenido</span>' : '<span class="chip chip-red">Pendiente</span>'}</td>
          <td><div class="ebar"><div class="ebar-track"><div class="ebar-fill" style="width:${p}%;background:${row.earned ? 'var(--jade)' : 'var(--amber)'}"></div></div>
            <span style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)">${p}%</span></div></td>
          <td style="font-family:'IBM Plex Mono',monospace;color:var(--amber)">+${a.xpReward ?? a.xp_reward ?? 0}</td>
          <td><span class="chip ${rarityChip[a.rarity] ?? 'chip-blue'}">${a.rarity ?? '—'}</span></td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)">${row.earned ? fmtDate(row.earnedAt ?? row.earned_at) : '—'}</td>
        </tr>`;
    }).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}

async function loadHistory() {
  const body = document.getElementById('lesson_history-body'); body.innerHTML = loadingHTML();
  try {
    const data = await apiFetch('/lesson-history'); const rows = data?.content ?? data ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="hist-table">
        <thead><tr><th>ID</th><th>Usuario</th><th>Unidad</th><th>Performance</th><th>Aciertos</th><th>XP</th><th>Perfecto</th><th>Fecha</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td>${userCell(r.userId ?? r.user_id)}</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.75rem">${unitLabel(r.unitId ?? r.unit_id)}</td>
          <td><span class="chip ${pct(r.performance)}">${((r.performance || 0) * 100).toFixed(0)}%</span></td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.correctAns ?? r.correct_ans ?? 0}/${r.totalExerc ?? r.total_exerc ?? 0}</td>
          <td style="color:var(--amber);font-family:'IBM Plex Mono',monospace">+${r.earnedExp ?? r.earned_exp ?? 0}</td>
          <td>${(r.wasPerfect ?? r.was_perfect) ? '⭐' : '—'}</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)">${fmtDate(r.completedAt ?? r.completed_at)}</td>
        </tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}

async function loadStats() {
  const body = document.getElementById('user_stats-body'); body.innerHTML = loadingHTML();
  try {
    const data = await apiFetch('/user-stats'); const rows = data?.content ?? data ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="stats-table">
        <thead><tr><th>ID</th><th>Usuario</th><th>Idioma</th><th>Palabras</th><th>Lecciones</th><th>Perfectas</th><th>Días</th><th>Mejor racha</th><th>Minutos</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td>${userCell(r.userId ?? r.user_id)}</td>
          <td><span class="chip chip-green">${getLangCode(r.languageId ?? r.language_id)}</span></td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.wordsLearned ?? r.words_learned ?? 0}</td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.lessonsDone ?? r.lessons_done ?? 0}</td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.perfectLess ?? r.perfect_less ?? 0}</td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.daysStudied ?? r.days_studied ?? 0}</td>
          <td style="font-family:'IBM Plex Mono',monospace;color:var(--amber)">${r.bestStreak ?? r.best_streak ?? 0} 🔥</td>
          <td style="font-family:'IBM Plex Mono',monospace">${r.totalMins ?? r.total_mins ?? 0}</td>
        </tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}

async function loadUserProgress() {
  const body = document.getElementById('user_progress-body'); body.innerHTML = loadingHTML();
  const userId = document.getElementById('progress-user-filter')?.value || '';
  try {
    const data = await apiFetch(userId ? `/user-progress?userId=${userId}` : '/user-progress'); const rows = data?.content ?? data ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="progress-table">
        <thead><tr><th>ID</th><th>Usuario</th><th>Unidad</th><th>Completado</th><th>Actual</th><th>Bloqueado</th><th>Fecha</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td>${userCell(r.userId ?? r.user_id)}</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.75rem">${unitLabel(r.unitId ?? r.unit_id)}</td>
          <td>${(r.completed ?? 0) == 1 ? '<span class="chip chip-green">✓ Sí</span>' : '<span class="chip chip-red">No</span>'}</td>
          <td>${(r.isCurrent ?? r.is_current ?? 0) == 1 ? '<span class="chip chip-amber">▶</span>' : '—'}</td>
          <td>${(r.isLocked ?? r.is_locked ?? 1) == 1 ? '<span class="chip chip-red">🔒</span>' : '<span class="chip chip-green">🔓</span>'}</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)">${fmtDate(r.completedAt ?? r.completed_at)}</td>
        </tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}

async function loadUserEnergy() {
  const body = document.getElementById('user_energy-body'); body.innerHTML = loadingHTML();
  try {
    const users = await apiFetch('/users'); const uList = users?.content ?? users ?? [];
    if (!uList.length) { body.innerHTML = emptyHTML(); return; }
    const energyList = await Promise.all(uList.map(u => apiFetch(`/energy/user/${u.id}`).then(e => ({ ...e, _username: u.username })).catch(() => null)));
    const rows = energyList.filter(Boolean);
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="energy-table">
        <thead><tr><th>Usuario</th><th>Energía</th><th>Máx</th><th>Racha</th></tr></thead>
        <tbody>${rows.map(r => {
      const cur = r.currentEnergy ?? r.current_enrg ?? 0, max = r.maxEnergy ?? r.max_energy ?? 15;
      const p = Math.round((cur / max) * 100), col = p >= 60 ? 'var(--jade)' : p >= 30 ? 'var(--amber)' : 'var(--coral)';
      return `<tr>
            <td><div class="u-cell">${avatarHTML(r._username)}<span>${esc(r._username)}</span></div></td>
            <td><div class="ebar"><div class="ebar-track"><div class="ebar-fill" style="width:${p}%;background:${col}"></div></div>
              <span style="font-family:'IBM Plex Mono',monospace;font-size:.78rem;color:${col}">${cur}/${max}</span></div></td>
            <td style="font-family:'IBM Plex Mono',monospace">${max}</td>
            <td style="color:var(--amber)">${r.streakCount ?? r.streak_count ?? 0} 🔥</td>
          </tr>`;
    }).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}

async function loadWritingSystems() {
  const body = document.getElementById('writing_systems-body'); body.innerHTML = loadingHTML();
  const langId = document.getElementById('ws-lang-filter')?.value || '';
  try {
    const data = await apiFetch(langId ? `/writing-systems?languageId=${langId}` : '/writing-systems'); const rows = data?.content ?? data ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="ws-table">
        <thead><tr><th>ID</th><th>Idioma</th><th>Tipo</th><th>Nombre</th><th>Caracteres</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => {
      let c = 0, label = 'caracteres';
      if (r.characters) { try { c = JSON.parse(r.characters).length } catch { } }
      else if (r.notes) { try { const n = JSON.parse(r.notes); c = Array.isArray(n) ? n.length : Object.keys(n).length; label = 'notas'; } catch { } }
      return `<tr>
            <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
            <td><span class="chip chip-green">${getLangCode(r.languageId)}</span></td>
            <td><span class="chip chip-blue">${r.systemType}</span></td>
            <td><strong>${r.systemName || '—'}</strong></td>
            <td style="font-family:'IBM Plex Mono',monospace">${c} ${label}</td>
            <td><div style="display:flex;gap:6px">
              <button class="btn btn-ghost btn-sm" onclick='editWritingSystem(${JSON.stringify(r).replace(/'/g, "&#39;")})'>Editar</button>
              <button class="btn btn-danger btn-sm" onclick="deleteRecord('writing-systems',${r.id},'loadWritingSystems')">Eliminar</button>
            </div></td></tr>`;
    }).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
function openModalWS() {
  ['ws-id', 'ws-name', 'ws-desc', 'ws-characters', 'ws-notes'].forEach(id => document.getElementById(id).value = '');
  document.getElementById('ws-lang-id').value = ''; document.getElementById('ws-type').value = 'alphabet';
  document.getElementById('modal-ws-title').textContent = 'Nuevo Sistema de Escritura'; openModal('modal-writing-system');
}
function editWritingSystem(r) {
  document.getElementById('ws-id').value = r.id; document.getElementById('ws-lang-id').value = r.languageId ?? r.language_id ?? '';
  document.getElementById('ws-type').value = r.systemType ?? r.system_type ?? 'alphabet';
  document.getElementById('ws-name').value = r.systemName ?? r.system_name ?? ''; document.getElementById('ws-desc').value = r.description ?? '';
  document.getElementById('ws-characters').value = r.characters ?? ''; document.getElementById('ws-notes').value = r.notes ?? '';
  document.getElementById('modal-ws-title').textContent = 'Editar Sistema de Escritura'; openModal('modal-writing-system');
}
async function saveWritingSystem() {
  const id = document.getElementById('ws-id').value;
  const languageId = parseInt(document.getElementById('ws-lang-id').value);
  if (!languageId) { toast('Selecciona un idioma', true); return; }
  const payload = {
    languageId, systemType: document.getElementById('ws-type').value,
    systemName: document.getElementById('ws-name').value, description: document.getElementById('ws-desc').value,
    characters: document.getElementById('ws-characters').value.trim() || null,
    notes: document.getElementById('ws-notes').value.trim() || null
  };
  try {
    if (id) await apiFetch('/writing-systems/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/writing-systems', { method: 'POST', body: JSON.stringify(payload) });
    toast('Sistema guardado ✓'); closeModal('modal-writing-system'); loadWritingSystems();
  } catch { }
}
