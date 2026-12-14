// Monitor · Idiomas, usuarios y acceso (rol, correo verificado, cursos en pruebas)
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

async function loadLanguages() {
  const body = document.getElementById('languages-body'); body.innerHTML = loadingHTML();
  try {
    const [data, summary] = await Promise.all([apiFetch('/languages'), apiFetch('/admin/courses')]);
    const langs = data?.content ?? data ?? [];
    const byId = Object.fromEntries((summary ?? []).map(c => [c.id, c]));
    const rows = langs.map(l => ({ ...l, ...(byId[l.id] ?? {}) }));
    languagesCache = rows; refreshLangDropdowns();
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    const mono = "font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)";
    body.innerHTML = `<table id="languages-table">
        <thead><tr><th>ID</th><th>Código</th><th>Nombre</th><th>Nativo</th><th>Familia</th><th>Escritura</th><th>Contenido</th><th>Estado</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => {
          const draft = r.status === 'draft';
          return `<tr>
          <td style="${mono}">${r.id}</td>
          <td><span class="chip chip-green">${r.code}</span></td>
          <td><strong>${r.langName ?? r.lang_name}</strong></td>
          <td style="color:var(--muted)">${r.nativeName ?? r.native_name ?? ''}</td>
          <td style="color:var(--muted);font-size:.78rem">${r.family ?? ''}</td>
          <td><span class="chip chip-blue">${r.writingSystem ?? r.writing_system ?? ''}</span></td>
          <td style="${mono}" title="niveles · unidades · ejercicios">${r.levels ?? 0} niv · ${r.units ?? 0} uni · ${r.exercises ?? 0} ejer</td>
          <td>${draft ? '<span class="chip chip-amber">En pruebas</span>' : '<span class="chip chip-green">Publicado</span>'}</td>
          <td><div style="display:flex;gap:6px">
            <button class="btn ${draft ? 'btn-primary' : 'btn-ghost'} btn-sm" onclick="toggleCourseStatus(${r.id}, '${r.code}', '${draft ? 'published' : 'draft'}')">${draft ? 'Publicar' : 'A pruebas'}</button>
            <button class="btn btn-ghost btn-sm" onclick='editLanguage(${JSON.stringify(r).replace(/'/g, "&#39;")})'>Editar</button>
            <button class="btn btn-danger btn-sm" onclick="deleteRecord('languages',${r.id},'loadLanguages')">Eliminar</button>
          </div></td></tr>`;
        }).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
async function toggleCourseStatus(id, code, status) {
  const msg = status === 'published'
    ? `¿Publicar el curso "${code}"?\n\nAparecerá en producción para todos los usuarios al instante.`
    : `¿Regresar "${code}" a pruebas?\n\nDesaparecerá de producción; quien lo esté estudiando ya no podrá abrirlo.`;
  if (!confirm(msg)) return;
  try {
    await apiFetch(`/admin/courses/${id}/status`, { method: 'PUT', body: JSON.stringify({ status }) });
    toast(status === 'published' ? `Curso ${code} publicado ✓` : `Curso ${code} en pruebas ✓`);
    loadLanguages();
  } catch { }
}
function editLanguage(r) {
  document.getElementById('lang-id').value = r.id; document.getElementById('lang-code').value = r.code;
  document.getElementById('lang-name').value = r.langName ?? r.lang_name ?? ''; document.getElementById('lang-native').value = r.nativeName ?? r.native_name ?? '';
  document.getElementById('lang-color').value = r.color ?? ''; document.getElementById('lang-flag').value = r.flag ?? '';
  document.getElementById('lang-family').value = r.family ?? ''; document.getElementById('lang-ws').value = r.writingSystem ?? r.writing_system ?? 'alphabet';
  document.getElementById('lang-status').value = r.status === 'published' ? 'published' : 'draft';
  document.getElementById('modal-language-title').textContent = 'Editar idioma'; openModal('modal-language');
}
async function saveLanguage() {
  const id = strVal('lang-id');
  const payload = {
    code: strVal('lang-code'), langName: strVal('lang-name'), nativeName: strVal('lang-native'),
    color: strVal('lang-color'), flag: strVal('lang-flag'), family: strVal('lang-family'), writingSystem: strVal('lang-ws'),
    status: strVal('lang-status') || 'draft'
  };
  try {
    if (id) await apiFetch('/languages/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/languages', { method: 'POST', body: JSON.stringify(payload) });
    toast(id ? 'Idioma actualizado ✓' : 'Idioma creado ✓'); closeModal('modal-language'); resetModal('modal-language'); loadLanguages();
  } catch { }
}

async function loadUsers() {
  const body = document.getElementById('users-body'); body.innerHTML = loadingHTML();
  try {
    const data = await apiFetch('/users'); const rows = data?.content ?? data ?? []; usersCache = rows;
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="users-table">
        <thead><tr><th>ID</th><th>Usuario</th><th>Nombre</th><th>Email</th><th>Rol</th><th>Idioma</th><th>Level</th><th>XP / Total</th><th>Streak</th><th>Alta</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td><div class="u-cell">${avatarHTML(r.username)}<strong>${esc(r.username)}</strong></div></td><td>${esc(r.fullName ?? r.full_name ?? '')}</td>
          <td style="color:var(--muted);font-size:.78rem">${esc(r.email)}${r.emailVerified ? ' <span title="Correo verificado" style="color:var(--jade)">✓</span>' : ''}</td>
          <td>${roleChip(r.role)}</td>
          <td>${(r.currentLang ?? r.current_lang) ? `<span class="chip chip-green">${getLangCode(r.currentLang ?? r.current_lang)}</span>` : '<span style="color:var(--muted)">—</span>'}</td>
          <td><span class="chip chip-blue">Lv ${r.userLevel ?? r.user_level ?? 1}</span></td>
          <td style="font-family:'IBM Plex Mono',monospace;color:var(--amber)">${(r.xp || 0).toLocaleString()} <span style="color:var(--muted)">/ ${(r.totalXp ?? r.total_xp ?? 0).toLocaleString()}</span></td>
          <td>${r.streak ?? 0} 🔥</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)">${fmtDate(r.joinDate ?? r.join_date)}</td>
          <td><div style="display:flex;gap:6px">
            <button class="btn btn-ghost btn-sm" onclick='editUser(${JSON.stringify(r).replace(/'/g, "&#39;")})'>Editar</button>
            <button class="btn btn-ghost btn-sm" onclick="openAccess(${r.id})">Acceso</button>
            <button class="btn btn-danger btn-sm" onclick="deleteRecord('users',${r.id},'loadUsers')">Eliminar</button>
          </div></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
function openModalUser() { resetModal('modal-user'); openModal('modal-user'); }
function editUser(r) {
  document.getElementById('user-id').value = r.id; document.getElementById('user-username').value = r.username;
  document.getElementById('user-fullname').value = r.fullName ?? r.full_name ?? ''; document.getElementById('user-email').value = r.email;
  document.getElementById('user-lang').value = r.currentLang ?? r.current_lang ?? '';
  document.getElementById('modal-user-title').textContent = 'Editar usuario'; openModal('modal-user');
}
async function saveUser() {
  const id = strVal('user-id'); const langVal = selVal('user-lang');
  const payload = {
    username: strVal('user-username'), fullName: strVal('user-fullname'), email: strVal('user-email'),
    currentLang: langVal ? +langVal : null
  };
  try {
    if (id) await apiFetch('/users/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/users', { method: 'POST', body: JSON.stringify(payload) });
    toast(id ? 'Usuario actualizado ✓' : 'Usuario creado ✓'); closeModal('modal-user'); resetModal('modal-user'); loadUsers();
  } catch { }
}

/* ── ACCESO DE USUARIO (rol, correo verificado, cursos en pruebas) ── */
function roleChip(role) {
  const r = role || 'user';
  const c = r === 'admin' ? 'chip-red' : r === 'tester' ? 'chip-amber' : 'chip-blue';
  return `<span class="chip ${c}">${esc(r)}</span>`;
}
async function openAccess(userId) {
  try {
    if (!languagesCache.length) await loadLanguages();
    const a = await apiFetch(`/admin/users/${userId}/access`);
    document.getElementById('access-user-id').value = userId;
    document.getElementById('modal-access-title').textContent = 'Acceso · ' + userName(userId);
    document.getElementById('access-role').value = a.role || 'user';
    document.getElementById('access-verified').checked = !!a.emailVerified;
    document.getElementById('access-username').value = a.username ?? '';
    document.getElementById('access-social').textContent =
      `Sigue a ${a.following ?? 0} · lo siguen ${a.followers ?? 0} · lo han bloqueado ${a.blockedBy ?? 0} · reportes de su perfil ${a.reports ?? 0}`;
    paintSuspend(!!a.suspendedAt, a.suspendedAt);
    const mine = new Set(a.languageIds || []);
    document.getElementById('access-langs').innerHTML = languagesCache.map(l => `
      <label style="display:flex;gap:6px;align-items:center;text-transform:none;font-size:.8rem;cursor:pointer">
        <input type="checkbox" value="${l.id}" ${mine.has(l.id) ? 'checked' : ''} style="width:auto" />
        <span class="chip ${l.status === 'draft' ? 'chip-amber' : 'chip-green'}">${esc(l.code)}</span> ${esc(l.langName ?? l.lang_name ?? '')}
      </label>`).join('');
    openModal('modal-access');
  } catch { }
}
async function saveAccess() {
  const id = strVal('access-user-id');
  const languageIds = [...document.querySelectorAll('#access-langs input:checked')].map(i => +i.value);
  const payload = { role: strVal('access-role'), emailVerified: document.getElementById('access-verified').checked, languageIds,
    username: strVal('access-username') || null };
  try {
    const r = await apiFetch(`/admin/users/${id}/access`, { method: 'PUT', body: JSON.stringify(payload) });
    toast(r?.sessionsClosed ? 'Acceso guardado ✓ · debe volver a iniciar sesión' : 'Acceso guardado ✓ · los cursos se aplican en ≤ 5 min');
    closeModal('modal-access'); loadUsers();
  } catch { }
}
