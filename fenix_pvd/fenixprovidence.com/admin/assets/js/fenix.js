/* ============================================================
   FÉNIX BAR LOUNGE — JavaScript global
   v3.0 · API PHP + MySQL · Session management · Role-based sidebar
   ============================================================ */

/* ══════════════════════════════════════════════════════════════
   API HELPER — Todas las llamadas al backend PHP pasan aquí
══════════════════════════════════════════════════════════════ */
const FenixAPI = {

  // URL base de la API — ruta RELATIVA al directorio actual
  // Así funciona tanto en /admin/ como en cualquier subdirectorio
  base: 'api/',

  /**
   * Llamada genérica a la API
   * @param {string} endpoint  Ej: 'inventario.php', 'capex.php?id=1'
   * @param {object} options   fetch options (method, body, etc.)
   * @returns {Promise<object>} { ok, data, error, ... }
   */
  async call(endpoint, options = {}) {
    const defaults = {
      credentials: 'include',
      headers: { 'Content-Type': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
    };
    const cfg = { ...defaults, ...options };
    if (cfg.body && typeof cfg.body === 'object') cfg.body = JSON.stringify(cfg.body);
    try {
      const res  = await fetch(this.base + endpoint, cfg);
      const data = await res.json();
      return data;
    } catch (err) {
      return { ok: false, error: 'Error de red: ' + err.message };
    }
  },

  get:    (ep)         => FenixAPI.call(ep),
  post:   (ep, body)   => FenixAPI.call(ep, { method: 'POST',   body }),
  put:    (ep, body)   => FenixAPI.call(ep, { method: 'PUT',    body }),
  delete: (ep)         => FenixAPI.call(ep, { method: 'DELETE' }),
};

/* ══════════════════════════════════════════════════════════════
   SESSION MANAGEMENT
══════════════════════════════════════════════════════════════ */
const FenixSession = {

  // ── Usuarios (fallback offline — se sobreescribe con datos de la API) ──
  USERS: {
    'rene@fenix.com':   { nombre: 'René Toro',      rol: 'admin',     avatar: 'RT', cargo: 'Admin / Asesor Matriz' },
    'maria@fenix.com':  { nombre: 'María González', rol: 'manager',   avatar: 'MG', cargo: 'Gerente de Local'      },
    'carlos@fenix.com': { nombre: 'Carlos Vega',    rol: 'bartender', avatar: 'CV', cargo: 'Bartender Senior'      },
    'ana@fenix.com':    { nombre: 'Ana Martínez',   rol: 'mesero',    avatar: 'AM', cargo: 'Mesera'                },
    'pedro@fenix.com':  { nombre: 'Pedro Rojas',    rol: 'cocinero',  avatar: 'PR', cargo: 'Chef de Cocina'        },
    'sofia@fenix.com':  { nombre: 'Sofía Herrera',  rol: 'host',      avatar: 'SH', cargo: 'Hostess'               },
  },

  // ── Matriz de permisos: rol → páginas permitidas ───────────
  //    Si un rol tiene '*' puede acceder a todo.
  PERMISOS: {
    admin: '*',
    manager: [
      'dashboard.html','proyecto.html','etapas.html','tareas.html','capex.html',
      'mesas.html','config-mesas.html','comandas.html','menu.html','inventario.html',
      'finanzas.html','gastos.html','clientes.html','descuentos.html',
      'personal.html','mensajeria.html','marketing.html','reportes.html',
    ],
    bartender: [
      'dashboard.html',
      'mesas.html','comandas.html','menu.html','inventario.html',
      'clientes.html','descuentos.html','mensajeria.html',
    ],
    mesero: [
      'dashboard.html',
      'mesas.html','comandas.html','menu.html',
      'clientes.html','descuentos.html','mensajeria.html',
    ],
    cocinero: [
      'dashboard.html',
      'comandas.html','menu.html','inventario.html','mensajeria.html',
    ],
    host: [
      'dashboard.html',
      'mesas.html','clientes.html','descuentos.html',
      'mensajeria.html','reportes.html',
    ],
  },

  // ── Labels de rol para la UI ───────────────────────────────
  ROL_LABEL: {
    admin:     '👑 Administrador',
    manager:   '💼 Manager',
    bartender: '🍸 Bartender',
    mesero:    '🛎️ Mesero',
    cocinero:  '🍳 Cocinero',
    host:      '🎟️ Host',
  },

  // ── Guardar sesión ─────────────────────────────────────────
  save(email, data) {
    const session = {
      email,
      nombre:   data.nombre,
      rol:      data.rol,
      avatar:   data.avatar,
      cargo:    data.cargo,
      loginAt:  new Date().toISOString(),
    };
    localStorage.setItem('fenix_session', JSON.stringify(session));
    return session;
  },

  // ── Leer sesión ────────────────────────────────────────────
  get() {
    try {
      return JSON.parse(localStorage.getItem('fenix_session') || 'null');
    } catch { return null; }
  },

  // ── Limpiar solo localStorage (sin llamar API) ─────────────
  clearLocal() {
    localStorage.removeItem('fenix_session');
  },

  // ── Cerrar sesión (API + localStorage) ────────────────────
  async logout() {
    try {
      await FenixAPI.post('auth.php?action=logout', {});
    } catch { /* si no hay conexión, igual limpiamos local */ }
    this.clearLocal();
    window.location.href = 'login.html';
  },

  // ── ¿Puede acceder a la página? ────────────────────────────
  canAccess(rol, page) {
    const perms = this.PERMISOS[rol];
    if (!perms) return false;
    if (perms === '*') return true;
    return perms.includes(page);
  },

  // ── Inicializar en cada página ─────────────────────────────
  init() {
    const session = this.get();
    const pagina  = window.location.pathname.split('/').pop() || 'dashboard.html';

    // Si no hay sesión y no estamos en login → redirigir
    if (!session && pagina !== 'login.html') {
      window.location.href = 'login.html';
      return;
    }
    if (pagina === 'login.html') return; // No procesar en login

    // Verificar permiso para la página actual
    if (!this.canAccess(session.rol, pagina)) {
      // Guardar intento para mostrar aviso en dashboard
      sessionStorage.setItem('fenix_access_denied', pagina);
      window.location.href = 'dashboard.html';
      return;
    }

    // Mostrar aviso de acceso denegado si venimos de redirección
    const denied = sessionStorage.getItem('fenix_access_denied');
    if (denied) {
      sessionStorage.removeItem('fenix_access_denied');
      setTimeout(() => showToast(
        `No tienes acceso a <strong>${denied}</strong> con el rol <strong>${this.ROL_LABEL[session.rol]}</strong>.`,
        'warning'
      ), 500);
    }

    // Actualizar info de usuario en sidebar
    this._updateUserInfo(session);

    // Filtrar sidebar según permisos
    this._filterSidebar(session.rol);

    // Enlace cerrar sesión
    document.querySelectorAll('a[href="login.html"]').forEach(el => {
      el.addEventListener('click', e => {
        e.preventDefault();
        FenixSession.logout();
      });
    });
  },

  // ── Actualizar nombre / cargo / avatar en sidebar ──────────
  _updateUserInfo(session) {
    // Sidebar: avatar
    document.querySelectorAll('#sidebar .avatar')
      .forEach(a => { a.textContent = session.avatar; });
    // Sidebar: nombre
    document.querySelectorAll('#sidebar .user-info span')
      .forEach(el => { el.textContent = session.nombre; });
    // Sidebar: cargo
    document.querySelectorAll('#sidebar .user-info small, #sidebar #sidebarRolLabel')
      .forEach(el => { el.textContent = session.cargo; });

    // Rol chip en topbar si existe (proyecto.html demo toggle)
    const rolLabel = document.getElementById('rolLabel');
    if (rolLabel) rolLabel.textContent = this.ROL_LABEL[session.rol] || session.rol;

    // Inyectar dropdown de usuario en topbar
    this._buildTopbarUser(session);

    // Notificación de bienvenida al entrar al dashboard
    const pagina = window.location.pathname.split('/').pop();
    if (pagina === 'dashboard.html') {
      const hora = new Date().getHours();
      const saludo = hora < 12 ? 'Buenos días' : hora < 19 ? 'Buenas tardes' : 'Buenas noches';
      setTimeout(() =>
        showToast(`${saludo}, <strong>${session.nombre}</strong>. Bienvenido como ${this.ROL_LABEL[session.rol]}.`, 'info'),
      600);
    }
  },

  // ── Inyectar dropdown de usuario en topbar ─────────────────
  _buildTopbarUser(session) {
    // Buscar el contenedor de acciones del topbar
    const actionsEl = document.querySelector('#topbar .topbar-actions')
                   || document.querySelector('#topbar > div:last-child');
    if (!actionsEl) return;

    // Quitar avatares estáticos que hayan quedado en el HTML
    actionsEl.querySelectorAll('.avatar, #topbarAvatar').forEach(el => el.remove());

    const ROL_COLOR = {
      admin:     '#1F3864', manager:  '#6366f1', bartender:'#0d9488',
      mesero:    '#d97706', cocinero: '#dc2626', host:      '#9333ea',
    };
    const color = ROL_COLOR[session.rol] || '#1F3864';

    const wrap = document.createElement('div');
    wrap.className = 'topbar-user-wrap';
    wrap.innerHTML = `
      <button class="topbar-user-btn" id="topbarUserBtn" type="button" aria-expanded="false">
        <div class="tu-avatar" style="background:${color};color:#fff">${session.avatar}</div>
        <div class="tu-info d-none d-md-block">
          <div class="tu-name">${session.nombre.split(' ')[0]}</div>
          <div class="tu-role">${this.ROL_LABEL[session.rol] || session.rol}</div>
        </div>
        <i class="fas fa-chevron-down tu-caret"></i>
      </button>
      <div class="topbar-user-dropdown" id="topbarUserDropdown">
        <div class="tud-header">
          <div class="d-flex align-items-center gap-2 mb-1">
            <div style="width:36px;height:36px;border-radius:50%;background:rgba(255,255,255,.2);
                 display:flex;align-items:center;justify-content:center;font-weight:800;font-size:.85rem">
              ${session.avatar}
            </div>
            <div>
              <div class="tud-name">${session.nombre}</div>
              <div class="tud-cargo">${session.cargo}</div>
              <div class="tud-email">${session.email || ''}</div>
            </div>
          </div>
        </div>
        <a href="dashboard.html" class="tud-item"><i class="fas fa-th-large"></i>Dashboard</a>
        <a href="mensajeria.html" class="tud-item"><i class="fas fa-comments"></i>Mensajería</a>
        <div class="tud-divider"></div>
        <button class="tud-item tud-logout" onclick="FenixSession.logout()">
          <i class="fas fa-sign-out-alt"></i>Cerrar sesión
        </button>
      </div>`;

    actionsEl.appendChild(wrap);

    // Toggle dropdown
    const btn  = wrap.querySelector('#topbarUserBtn');
    const ddEl = wrap.querySelector('#topbarUserDropdown');
    btn.addEventListener('click', (e) => {
      e.stopPropagation();
      ddEl.classList.toggle('open');
      btn.setAttribute('aria-expanded', ddEl.classList.contains('open'));
    });
    // Cerrar al hacer clic fuera
    document.addEventListener('click', () => ddEl.classList.remove('open'), { capture: false });
  },

  // ── Filtrar sidebar ────────────────────────────────────────
  _filterSidebar(rol) {
    const perms   = this.PERMISOS[rol];
    const nav     = document.querySelector('#sidebar nav');
    if (!nav) return;

    const allLinks = nav.querySelectorAll('a.nav-link');

    // Ocultar/mostrar cada link
    allLinks.forEach(link => {
      const href = link.getAttribute('href');
      const allowed = (perms === '*') || (perms && perms.includes(href));
      link.style.display = allowed ? '' : 'none';
    });

    // Ocultar section-headers si todos sus links están ocultos
    const sections = nav.querySelectorAll('.nav-section');
    sections.forEach(section => {
      // Recopilar los nav-links que siguen a este section hasta el próximo
      const siblings = [];
      let next = section.nextElementSibling;
      while (next && !next.classList.contains('nav-section')) {
        if (next.classList.contains('nav-link')) siblings.push(next);
        next = next.nextElementSibling;
      }
      const allHidden = siblings.every(s => s.style.display === 'none');
      section.style.display = allHidden ? 'none' : '';
    });
  },
};


/* ══════════════════════════════════════════════════════════════
   SIDEBAR TOGGLE (MÓVIL)
══════════════════════════════════════════════════════════════ */
document.addEventListener('DOMContentLoaded', () => {

  // ── Iniciar sesión (filtra sidebar, valida acceso) ─────────
  FenixSession.init();

  // ── Toggle sidebar mobile ──────────────────────────────────
  const sidebar  = document.getElementById('sidebar');
  const overlay  = document.getElementById('sidebarOverlay');
  const toggler  = document.getElementById('sidebarToggler') || document.getElementById('sidebarToggle');

  if (toggler && sidebar) {
    toggler.addEventListener('click', () => {
      sidebar.classList.toggle('open');
      overlay && overlay.classList.toggle('d-none');
    });
  }
  if (overlay) {
    overlay.addEventListener('click', () => {
      sidebar && sidebar.classList.remove('open');
      overlay.classList.add('d-none');
    });
  }

  // ── Active nav link ────────────────────────────────────────
  const links   = document.querySelectorAll('#sidebar .nav-link');
  const current = window.location.pathname.split('/').pop();
  links.forEach(l => {
    if (l.getAttribute('href') === current) l.classList.add('active');
  });

  // ── Tooltips ───────────────────────────────────────────────
  document.querySelectorAll('[data-bs-toggle="tooltip"]')
    .forEach(t => new bootstrap.Tooltip(t));

  // ── Reloj topbar ───────────────────────────────────────────
  updateClock();
  setInterval(updateClock, 1000);

  // ── Comanda timers + stock alerts ─────────────────────────
  startCommandaTimers();
  checkStockAlerts();
});

function updateClock() {
  const el = document.getElementById('topbar-clock');
  if (!el) return;
  const now = new Date();
  el.textContent = now.toLocaleTimeString('es-CL', { hour: '2-digit', minute: '2-digit' });
}


/* ══════════════════════════════════════════════════════════════
   TOAST NOTIFICATIONS
══════════════════════════════════════════════════════════════ */
function showToast(msg, type = 'success', title = null) {
  const icons  = { success:'check-circle', danger:'exclamation-circle', warning:'exclamation-triangle', info:'info-circle', error:'times-circle' };
  const titles = { success:'Éxito', danger:'Error', warning:'Atención', info:'Info', error:'Error' };
  const bgMap  = { success:'success', danger:'danger', warning:'warning', info:'primary', error:'danger' };

  let container = document.getElementById('toast-container');
  if (!container) {
    container = document.createElement('div');
    container.id = 'toast-container';
    container.className = 'toast-container-custom';
    document.body.appendChild(container);
  }

  const id = 'toast-' + Date.now();
  const html = `
    <div id="${id}" class="toast align-items-center border-0 text-white bg-${bgMap[type]||type} mb-2" role="alert">
      <div class="d-flex">
        <div class="toast-body d-flex align-items-center gap-2">
          <i class="fas fa-${icons[type]||'bell'}"></i>
          <div><strong>${title||titles[type]||'Info'}</strong><br><small>${msg}</small></div>
        </div>
        <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
      </div>
    </div>`;

  container.insertAdjacentHTML('beforeend', html);
  const el    = document.getElementById(id);
  const toast = new bootstrap.Toast(el, { delay: 4500 });
  toast.show();
  el.addEventListener('hidden.bs.toast', () => el.remove());
}


/* ══════════════════════════════════════════════════════════════
   CONFIRM DIALOG
══════════════════════════════════════════════════════════════ */
function fenixConfirm(msg, callback) {
  const wrap = document.createElement('div');
  wrap.innerHTML = `
    <div class="modal fade" tabindex="-1">
      <div class="modal-dialog modal-sm modal-dialog-centered">
        <div class="modal-content">
          <div class="modal-header bg-navy text-white border-0">
            <h6 class="modal-title"><i class="fas fa-question-circle me-2"></i>Confirmar</h6>
            <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
          </div>
          <div class="modal-body text-center py-3">${msg}</div>
          <div class="modal-footer border-0 justify-content-center gap-2">
            <button class="btn btn-sm btn-secondary" data-bs-dismiss="modal">Cancelar</button>
            <button class="btn btn-sm btn-danger" id="confirmYes">Confirmar</button>
          </div>
        </div>
      </div>
    </div>`;
  document.body.appendChild(wrap);
  const m = new bootstrap.Modal(wrap.querySelector('.modal'));
  m.show();
  wrap.querySelector('#confirmYes').onclick = () => { m.hide(); callback(); };
  wrap.querySelector('.modal').addEventListener('hidden.bs.modal', () => wrap.remove());
}


/* ══════════════════════════════════════════════════════════════
   FORMAT HELPERS
══════════════════════════════════════════════════════════════ */
const fmt = {
  usd:  v => '$' + Number(v).toLocaleString('en-US', { minimumFractionDigits: 0 }),
  pct:  v => Number(v).toFixed(1) + '%',
  num:  v => Number(v).toLocaleString('es-CL'),
  time: d => new Date(d).toLocaleTimeString('es-CL', { hour: '2-digit', minute: '2-digit' }),
};


/* ══════════════════════════════════════════════════════════════
   COMANDA TIMERS
══════════════════════════════════════════════════════════════ */
function startCommandaTimers() {
  document.querySelectorAll('[data-start-time]').forEach(el => {
    const start = new Date(el.dataset.startTime);
    setInterval(() => {
      const diff = Math.floor((Date.now() - start) / 1000);
      const m = Math.floor(diff / 60), s = diff % 60;
      el.textContent = `${m}:${s.toString().padStart(2, '0')}`;
      el.classList.toggle('urgent', m >= 15);
    }, 1000);
  });
}


/* ══════════════════════════════════════════════════════════════
   MESAS: CAMBIAR ESTADO
══════════════════════════════════════════════════════════════ */
function cambiarEstadoMesa(mesaId) {
  const el = document.getElementById('mesa-' + mesaId);
  if (!el) return;
  const estados = ['mesa-libre', 'mesa-ocupada', 'mesa-reservada'];
  const current = estados.find(e => el.classList.contains(e)) || 'mesa-libre';
  const next    = estados[(estados.indexOf(current) + 1) % estados.length];
  estados.forEach(e => el.classList.remove(e));
  el.classList.add(next);
  const labels = { 'mesa-libre':'Libre', 'mesa-ocupada':'Ocupada', 'mesa-reservada':'Reservada' };
  const statusEl = el.querySelector('.mesa-status');
  if (statusEl) statusEl.textContent = labels[next];
  showToast(`Mesa ${mesaId} → ${labels[next]}`, next === 'mesa-libre' ? 'success' : next === 'mesa-ocupada' ? 'danger' : 'warning');
}


/* ══════════════════════════════════════════════════════════════
   MENSAJERÍA: SEND MESSAGE
══════════════════════════════════════════════════════════════ */
function sendMessage(inputId, containerId) {
  const input     = document.getElementById(inputId);
  const container = document.getElementById(containerId);
  if (!input || !container || !input.value.trim()) return;

  const now    = new Date().toLocaleTimeString('es-CL', { hour: '2-digit', minute: '2-digit' });
  const bubble = document.createElement('div');
  bubble.className = 'd-flex flex-column align-items-end';
  bubble.innerHTML = `
    <div class="msg-bubble sent">${input.value.trim()}</div>
    <div class="msg-meta text-end">${now} · Enviado <i class="fas fa-check-double"></i></div>`;
  container.appendChild(bubble);
  input.value = '';
  container.scrollTop = container.scrollHeight;
}


/* ══════════════════════════════════════════════════════════════
   COMANDA: MARCAR LISTA
══════════════════════════════════════════════════════════════ */
function marcarLista(btn) {
  const card = btn.closest('.comanda-card');
  if (!card) return;
  const header = card.querySelector('.comanda-header');
  header.classList.remove('cocina', 'bar');
  header.classList.add('lista');
  const statusEl = header.querySelector('.status-text');
  if (statusEl) statusEl.textContent = '✓ Listo';
  btn.remove();
  showToast('Comanda marcada como lista', 'success');
}


/* ══════════════════════════════════════════════════════════════
   INVENTARIO: ALERTA STOCK
══════════════════════════════════════════════════════════════ */
function checkStockAlerts() {
  document.querySelectorAll('[data-stock][data-min]').forEach(el => {
    const s = parseInt(el.dataset.stock), m = parseInt(el.dataset.min);
    if (s <= m) {
      el.classList.add('text-danger', 'fw-bold');
      el.closest('tr')?.classList.add('table-danger');
    }
  });
}


/* ══════════════════════════════════════════════════════════════
   HELPER: ¿Tiene el usuario permiso para acción específica?
   Usar en páginas para mostrar/ocultar botones sensibles.
   Ejemplo: if (fenixCan('admin','manager')) btnEliminar.classList.remove('d-none');
══════════════════════════════════════════════════════════════ */
function fenixCan(...roles) {
  const session = FenixSession.get();
  if (!session) return false;
  return roles.includes(session.rol);
}
