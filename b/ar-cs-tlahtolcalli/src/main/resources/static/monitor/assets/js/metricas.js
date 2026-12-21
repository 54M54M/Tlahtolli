// Monitor · Métricas del servicio (pestaña Métricas)
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

// Con la ventana oculta (pestaña del navegador en segundo plano, PWA minimizada) no se consulta:
// cada lectura toca Postgres y mantendría encendida a Neon. Se retoma al volver a la ventana.
let metricsWaiting = false;

async function loadMetrics() {
  clearTimeout(metricsTimer);
  if (!document.getElementById('tab-metrics').classList.contains('active')) return;
  if (document.visibilityState !== 'visible') {
    if (!metricsWaiting) {
      metricsWaiting = true;
      document.addEventListener('visibilitychange', () => { metricsWaiting = false; loadMetrics(); }, { once: true });
    }
    return;
  }
  let m;
  try { m = await apiFetch('/admin/metrics'); }
  catch { ['mx-server', 'mx-requests', 'mx-db', 'mx-uptime', 'mx-render', 'mx-netlify', 'mx-neon'].forEach(id => document.getElementById(id).innerHTML = errorHTML()); return; }
  document.getElementById('mx-updated').textContent = 'última lectura ' + new Date().toLocaleTimeString('es-MX');

  const sv = m.server || {}, rq = m.requests || {}, db = m.database || {};
  // Monitores de UptimeRobot: el que apunta a Netlify es el frontend; el otro, el backend
  const mons = m.uptimeRobot?.monitors || [];
  const upFront = mons.find(x => /netlify/i.test(x.url || ''));
  const upBack = mons.find(x => x !== upFront);
  const heapPct = sv.heapMaxMb ? 100 * sv.heapUsedMb / sv.heapMaxMb : 0;
  document.getElementById('mx-cards').innerHTML =
          card('Backend · 30 d', upBack ? upBack.uptime30d + '%' : '—', upBack ? esc(upBack.name) + ' · ' + upBack.status : 'Sin monitor', 'var(--jade)') +
          card('Frontend · 30 d', upFront ? upFront.uptime30d + '%' : '—', upFront ? esc(upFront.name) + ' · ' + upFront.status : 'Sin monitor', 'var(--jade)') +
          card('Memoria JVM', sv.heapUsedMb != null ? sv.heapUsedMb + ' MB' : '—', 'de ' + (sv.heapMaxMb ?? '—') + ' MB', heapPct > 85 ? 'var(--coral)' : 'var(--amber)') +
          card('Peticiones', (rq.total ?? 0).toLocaleString(), 'prom. ' + (rq.avgMs ?? 0) + ' ms · desde el arranque', '#7EB3FF') +
          card('Base de datos', db.sizeMb != null ? db.sizeMb + ' MB' : '—', 'caché ' + (db.stats?.cache_hit_pct ?? '—') + '%', 'var(--coral)');

  document.getElementById('mx-server-title').innerHTML = sv.environment === 'Local'
          ? `Status Backend Server <span class="chip chip-amber" style="margin-left:6px">LOCAL · ${esc(sv.host)}</span> <small style="color:var(--muted);font-weight:400">datos de tu computadora, no de Render</small>`
          : `Status Backend Server <span class="chip chip-green" style="margin-left:6px">RENDER${sv.host ? ' · ' + esc(sv.host) : ''}</span>`;
  document.getElementById('mx-server').innerHTML = sv.ok === false ? offHTML(sv) : kv([
    ['En línea', dur(sv.uptimeSeconds)], ['Java', sv.javaVersion], ['CPU proceso', sv.processCpu != null ? sv.processCpu + '%' : '—'],
    ['CPU sistema', sv.systemCpu != null ? sv.systemCpu + '%' : '—'], ['Núcleos', sv.cpus], ['Hilos', sv.threads],
    ['Heap JVM', bar(heapPct) + `<small style="color:var(--muted)">${sv.heapUsedMb} / ${sv.heapMaxMb} MB</small>`],
    [sv.environment === 'Local' ? 'RAM del equipo' : 'RAM del contenedor', sv.systemMemTotalMb ? bar(100 * (sv.systemMemTotalMb - sv.systemMemFreeMb) / sv.systemMemTotalMb) + `<small style="color:var(--muted)">${sv.systemMemTotalMb - sv.systemMemFreeMb} / ${sv.systemMemTotalMb} MB</small>` : '—'],
    ['Pool de conexiones', sv.poolTotal != null ? `${sv.poolActive} activas · ${sv.poolIdle} libres · ${sv.poolWaiting} esperando (máx ${sv.poolMax})` : '—'] ]);

  document.getElementById('mx-req-since').textContent = rq.since ? 'desde ' + when(rq.since) + ` · ${rq.errors4xx ?? 0} 4xx · ${rq.errors5xx ?? 0} 5xx` : '';
  document.getElementById('mx-requests').innerHTML = !(rq.endpoints || []).length ? emptyHTML() :
          `<table><thead><tr><th>Endpoint</th><th>Peticiones</th><th>Prom.</th><th>Máx.</th><th>4xx</th><th>5xx</th></tr></thead><tbody>${rq.endpoints.map(r => `<tr>
        <td style="font-family:'IBM Plex Mono',monospace;font-size:.72rem">${esc(r.endpoint)}</td>${mono(r.count.toLocaleString())}${mono(r.avgMs + ' ms')}${mono(r.maxMs + ' ms')}
        <td>${r.errors4xx ? `<span class="chip chip-amber">${r.errors4xx}</span>` : '0'}</td><td>${r.errors5xx ? `<span class="chip chip-red">${r.errors5xx}</span>` : '0'}</td></tr>`).join('')}</tbody></table>`;

  document.getElementById('mx-db').innerHTML = db.ok === false ? offHTML(db) : kv([
            ['Postgres', db.version], ['Base', db.database], ['Tamaño', db.sizeMb + ' MB'], ['Aciertos de caché', (db.stats?.cache_hit_pct ?? '—') + '%'],
            ['Commits / rollbacks', `${(db.stats?.commits ?? 0).toLocaleString()} / ${(db.stats?.rollbacks ?? 0).toLocaleString()}`],
            ['Conexiones', (db.connections || []).map(c => `${c.total} ${esc(c.state)}`).join(' · ') || '—'] ]) +
          `<table><thead><tr><th>Tabla</th><th>Filas</th><th>Tamaño</th></tr></thead><tbody>${(db.tables || []).map(t =>
                  `<tr><td>${esc(t.table_name)}</td>${mono(Number(t.row_count).toLocaleString())}${mono(t.size_kb + ' KB')}</tr>`).join('')}</tbody></table>`;

  const ur = m.uptimeRobot;
  document.getElementById('mx-uptime').innerHTML = !ur?.ok ? offHTML(ur) : (ur.monitors || []).map(x => {
    const pts = (x.responseTimes || []).slice().reverse(), max = Math.max(1, ...pts.map(p => p.ms));
    const spark = pts.length ? `<svg viewBox="0 0 ${pts.length * 10} 40" preserveAspectRatio="none" style="width:100%;height:48px;display:block" aria-label="Tiempo de respuesta">
        <polyline fill="none" stroke="var(--jade)" stroke-width="2" vector-effect="non-scaling-stroke" points="${pts.map((p, i) => `${i * 10 + 5},${38 - 34 * p.ms / max}`).join(' ')}"/></svg>
        <p style="font-size:.65rem;color:var(--muted)">Respuesta: ${Math.min(...pts.map(p => p.ms))}–${max} ms en las últimas lecturas</p>` : '';
    return kv([ ['Monitor', esc(x.name)], ['Estado', stateChip(x.status)], ['24 h', x.uptime24h + '%'], ['7 días', x.uptime7d + '%'], ['30 días', x.uptime30d + '%'], ['Respuesta prom.', (x.avgResponseMs ?? '—') + ' ms'] ]) +
            `<div style="padding:0 18px 14px">${spark}</div>` +
            ((x.logs || []).length ? `<table><thead><tr><th>Evento</th><th>Fecha</th><th>Duración</th></tr></thead><tbody>${x.logs.map(l =>
                    `<tr><td>${l.type === 1 ? stateChip('down') : l.type === 2 ? stateChip('up') : stateChip('pausa')}</td>${mono(when(l.at))}${mono(dur(l.durationS))}</tr>`).join('')}</tbody></table>` : '');
  }).join('<hr style="border:0;border-top:1px solid var(--border);margin:0">');

  const rd = m.render;
  document.getElementById('mx-render').innerHTML = !rd?.ok ? offHTML(rd) : !(rd.deploys || []).length ? emptyHTML() :
          `<table><thead><tr><th>Estado</th><th>Commit</th><th>Mensaje</th><th>Origen</th><th>Inicio</th><th>Fin</th></tr></thead><tbody>${rd.deploys.map(d => `<tr>
        <td>${stateChip(d.status)}</td>${mono(esc(d.commit))}<td style="font-size:.78rem">${esc(d.message ?? '—')}</td><td style="font-size:.72rem;color:var(--muted)">${esc(d.trigger ?? '—')}</td>${mono(when(d.createdAt))}${mono(when(d.finishedAt))}</tr>`).join('')}</tbody></table>`;

  const nf = m.netlify;
  document.getElementById('mx-netlify').innerHTML = !nf?.ok ? offHTML(nf) : !(nf.deploys || []).length ? emptyHTML() :
          `<table><thead><tr><th>Estado</th><th>Commit</th><th>Mensaje</th><th>Rama</th><th>Fecha</th><th>Duración</th></tr></thead><tbody>${nf.deploys.map(d => `<tr>
        <td>${stateChip(d.state)}</td>${mono(esc(d.commit))}<td style="font-size:.78rem">${esc(d.error || d.title || '—')}</td><td style="font-size:.72rem;color:var(--muted)">${esc(d.branch)}</td>${mono(when(d.createdAt))}${mono(d.deploySeconds != null ? d.deploySeconds + ' s' : '—')}</tr>`).join('')}</tbody></table>`;

  const ne = m.neon;
  const mb = b => b != null ? (Number(b) / 1048576).toFixed(1) + ' MB' : '—';
  document.getElementById('mx-neon').innerHTML = !ne?.ok ? offHTML(ne) : kv([
    ['Proyecto', esc(ne.name)], ['Región', esc(ne.region)], ['Postgres', ne.pgVersion],
    ['Tiempo activo', ne.active_time_seconds != null ? dur(ne.active_time_seconds) : '—'],
    ['Tiempo de cómputo', ne.compute_time_seconds != null ? dur(ne.compute_time_seconds) : '—'],
    ['CPU usada', ne.cpu_used_sec != null ? dur(ne.cpu_used_sec) : '—'],
    ['Almacenamiento', mb(ne.synthetic_storage_size)], ['Transferencia', mb(ne.data_transfer_bytes)], ['Escrito', mb(ne.written_data_bytes)],
    ['Periodo', ne.consumption_period_start ? when(ne.consumption_period_start) + ' → ' + when(ne.consumption_period_end) : '—'] ]);

  metricsTimer = setTimeout(loadMetrics, 30000);
}
