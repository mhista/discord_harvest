// ignore_for_file: prefer_single_quotes
String buildHomePage({bool noteEnabled = true}) {
  final noteTabHtml = noteEnabled
      ? '<button class="tab" onclick="switchTab(\'note\',this)">📝 note.com</button>'
      : '';

  final notePageHtml = noteEnabled ? _notePage : '';

  return '''<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>DiscordHarvest</title>
  <style>
    *,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
    :root{
      --bg:#080810;--surface:#0f0f1a;--surface2:#16162a;--surface3:#1c1c34;
      --border:rgba(255,255,255,0.05);--border2:rgba(255,255,255,0.09);
      --accent:#7c6df5;--accent2:#5865f2;--glow:rgba(124,109,245,0.18);
      --green:#3ecf8e;--yellow:#f5c842;--red:#f25a5a;--orange:#f5a623;
      --text:#ededf5;--text2:#7878a0;--text3:#44445a;
      --r:10px;--r-sm:6px;--ease:cubic-bezier(0.4,0,0.2,1);
    }
    html{scroll-behavior:smooth}
    body{background:var(--bg);color:var(--text);font-family:-apple-system,BlinkMacSystemFont,'Inter','Segoe UI',sans-serif;font-size:14px;line-height:1.6;min-height:100vh;-webkit-font-smoothing:antialiased;overflow-x:hidden}
    .blob{position:fixed;border-radius:50%;pointer-events:none;z-index:0;filter:blur(100px)}
    .blob-1{width:600px;height:600px;background:radial-gradient(circle,rgba(88,101,242,0.10),transparent 70%);top:-150px;left:-150px}
    .blob-2{width:500px;height:500px;background:radial-gradient(circle,rgba(124,109,245,0.06),transparent 70%);bottom:-100px;right:-100px}
    .app{position:relative;z-index:1;display:flex;flex-direction:column;min-height:100vh}
    nav{display:flex;align-items:center;justify-content:space-between;padding:20px 32px;border-bottom:1px solid var(--border)}
    .logo{display:flex;align-items:center;gap:10px}
    .logo-mark{width:32px;height:32px;border-radius:8px;background:linear-gradient(135deg,var(--accent),var(--accent2));display:flex;align-items:center;justify-content:center;font-size:16px;flex-shrink:0}
    .logo-name{font-size:15px;font-weight:600;letter-spacing:-0.2px}
    .logo-name span{color:var(--accent)}
    .tabs{display:flex;gap:2px;background:var(--surface);border:1px solid var(--border2);border-radius:var(--r-sm);padding:3px}
    .tab{font-size:12px;padding:6px 16px;border-radius:5px;cursor:pointer;color:var(--text2);border:none;background:none;transition:all 0.18s;font-family:inherit;white-space:nowrap}
    .tab:hover{color:var(--text)}
    .tab.active{background:var(--surface2);color:var(--text);border:1px solid var(--border2)}
    .page{display:none}.page.active{display:block}
    .hero{text-align:center;padding:56px 24px 40px;max-width:560px;margin:0 auto}
    .eyebrow{display:inline-flex;align-items:center;gap:6px;font-size:11px;letter-spacing:0.1em;text-transform:uppercase;color:var(--accent);background:rgba(124,109,245,0.08);border:1px solid rgba(124,109,245,0.2);padding:5px 14px;border-radius:20px;margin-bottom:20px}
    .pulse{width:6px;height:6px;border-radius:50%;background:var(--accent);animation:pulse 2s infinite}
    @keyframes pulse{0%,100%{opacity:1;transform:scale(1)}50%{opacity:.4;transform:scale(.7)}}
    h1{font-size:38px;font-weight:700;letter-spacing:-1.5px;line-height:1.12;margin-bottom:12px;background:linear-gradient(135deg,#fff 40%,#7878cc);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text}
    .hero p{color:var(--text2);font-size:14px;line-height:1.7}
    .main{max-width:860px;margin:0 auto;padding:0 24px 80px;width:100%}
    .card{background:var(--surface);border:1px solid var(--border2);border-radius:14px;padding:22px;margin-bottom:22px;transition:border-color .2s}
    .card:focus-within{border-color:rgba(124,109,245,.35);box-shadow:0 0 0 3px var(--glow)}
    .card-label{font-size:11px;text-transform:uppercase;letter-spacing:.08em;color:var(--text3);margin-bottom:10px;display:block}
    .input-row{display:flex;gap:8px;margin-bottom:14px}
    .txt-input{flex:1;background:var(--surface2);border:1px solid var(--border2);border-radius:var(--r-sm);padding:11px 14px;color:var(--text);font-size:14px;font-family:inherit;outline:none;transition:border-color .18s}
    .txt-input::placeholder{color:var(--text3)}
    .txt-input:focus{border-color:rgba(124,109,245,.5)}
    .btn{border:none;border-radius:var(--r-sm);padding:11px 20px;font-size:13px;font-weight:600;cursor:pointer;transition:opacity .18s,transform .15s;white-space:nowrap;font-family:inherit}
    .btn:active{transform:scale(.96)}
    .btn-primary{background:linear-gradient(135deg,var(--accent),var(--accent2));color:#fff;min-width:100px}
    .btn-primary:hover{opacity:.87}
    .btn-primary:disabled{opacity:.35;cursor:not-allowed;transform:none}
    .btn-ghost{background:var(--surface2);border:1px solid var(--border2);color:var(--text2)}
    .btn-ghost:hover{color:var(--text);background:var(--surface3)}
    .btn-ghost:disabled{opacity:.35;cursor:not-allowed}
    .btn-sm{padding:7px 14px;font-size:12px}
    .spinning::after{content:'';display:inline-block;width:12px;height:12px;border:2px solid rgba(255,255,255,.25);border-top-color:#fff;border-radius:50%;animation:spin .65s linear infinite;margin-left:8px;vertical-align:middle}
    @keyframes spin{to{transform:rotate(360deg)}}
    .preset-row{display:flex;flex-wrap:wrap;gap:6px}
    .preset{display:flex;align-items:center;gap:6px;background:var(--surface2);border:1px solid var(--border2);border-radius:var(--r-sm);padding:6px 12px;cursor:pointer;transition:all .18s;user-select:none}
    .preset:hover{border-color:var(--accent);color:var(--text)}
    .preset.active{background:rgba(124,109,245,.12);border-color:rgba(124,109,245,.4);color:var(--accent)}
    .preset .dot{width:6px;height:6px;border-radius:50%;background:currentColor;flex-shrink:0}
    .preset-name{font-size:12px;font-weight:500}
    /* Pagination */
    .pagination{display:flex;align-items:center;justify-content:space-between;gap:10px;margin-bottom:14px;background:var(--surface);border:1px solid var(--border2);border-radius:var(--r-sm);padding:10px 14px}
    .pag-info{font-size:12px;color:var(--text2);flex:1;text-align:center}
    .pag-info strong{color:var(--text)}
    /* Progress */
    .progress{display:none;margin-bottom:16px}
    .progress-box{background:var(--surface);border:1px solid var(--border2);border-radius:var(--r-sm);padding:14px 16px}
    .progress-txt{font-size:13px;color:var(--text2);margin-bottom:8px}
    .progress-bg{height:3px;background:var(--surface3);border-radius:2px;overflow:hidden}
    .progress-bar{height:100%;background:linear-gradient(90deg,var(--accent),var(--accent2));border-radius:2px;width:0%;transition:width .4s var(--ease)}
    .status{display:none;padding:12px 16px;border-radius:var(--r-sm);font-size:13px;margin-bottom:16px}
    .status.error{background:rgba(242,90,90,.07);border:1px solid rgba(242,90,90,.2);color:var(--red)}
    .status.info{background:rgba(124,109,245,.07);border:1px solid rgba(124,109,245,.2);color:var(--accent)}
    .status.warn{background:rgba(245,200,66,.07);border:1px solid rgba(245,200,66,.2);color:var(--yellow)}
    .results{display:none}
    .results-bar{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px;margin-bottom:14px}
    .results-title{font-size:14px;font-weight:600;display:flex;align-items:center;gap:8px}
    .count-pill{font-size:11px;background:rgba(124,109,245,.13);border:1px solid rgba(124,109,245,.25);color:var(--accent);padding:3px 9px;border-radius:20px}
    .action-row{display:flex;gap:7px;flex-wrap:wrap}
    .filter-row{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px}
    .chip{font-size:11px;padding:4px 12px;border-radius:20px;border:1px solid var(--border2);background:var(--surface);color:var(--text2);cursor:pointer;transition:all .18s;white-space:nowrap}
    .chip:hover{border-color:var(--accent);color:var(--text)}
    .chip.active{background:rgba(124,109,245,.13);border-color:rgba(124,109,245,.35);color:var(--accent)}
    .kw-row{display:flex;gap:8px;margin-bottom:14px}
    .kw-input{flex:1;background:var(--surface);border:1px solid var(--border2);border-radius:var(--r-sm);padding:9px 12px;color:var(--text);font-size:13px;font-family:inherit;outline:none;transition:border-color .18s}
    .kw-input::placeholder{color:var(--text3)}
    .kw-input:focus{border-color:rgba(124,109,245,.45)}
    .server-list{display:flex;flex-direction:column;gap:8px}
    .server-card{background:var(--surface);border:1px solid var(--border);border-radius:var(--r);padding:16px 18px;display:grid;grid-template-columns:1fr auto;gap:14px;align-items:start;transition:border-color .18s,transform .18s;animation:fadeUp .2s ease both}
    .server-card:hover{border-color:var(--border2);transform:translateY(-1px)}
    .server-card.hidden{display:none}
    @keyframes fadeUp{from{opacity:0;transform:translateY(6px)}to{opacity:1;transform:translateY(0)}}
    .card-name{font-size:14px;font-weight:600;color:var(--text);margin-bottom:5px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
    .card-meta{display:flex;align-items:center;gap:7px;flex-wrap:wrap;margin-bottom:7px}
    .src-tag{font-size:10px;padding:2px 8px;border-radius:20px;font-weight:500;background:rgba(124,109,245,.1);color:var(--accent);border:1px solid rgba(124,109,245,.18)}
    .stat{font-size:11px;color:var(--text3);display:flex;align-items:center;gap:3px}
    .stat-dot{width:5px;height:5px;border-radius:50%;background:var(--green)}
    .card-desc{font-size:12px;color:var(--text2);line-height:1.6;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
    .card-desc.exp{display:block}
    .exp-btn{background:none;border:none;color:var(--text3);font-size:11px;cursor:pointer;padding:2px 0;margin-top:3px;transition:color .15s}
    .exp-btn:hover{color:var(--text2)}
    .card-tags{display:flex;gap:4px;flex-wrap:wrap;margin-top:7px}
    .card-tag{font-size:10px;padding:2px 7px;border-radius:20px;background:var(--surface3);color:var(--text3);border:1px solid var(--border)}
    .card-right{display:flex;flex-direction:column;gap:6px;align-items:flex-end;flex-shrink:0}
    .btn-join{background:linear-gradient(135deg,var(--accent),var(--accent2));color:#fff;border:none;border-radius:var(--r-sm);padding:7px 14px;font-size:12px;font-weight:600;cursor:pointer;text-decoration:none;display:inline-block;text-align:center;transition:opacity .18s;white-space:nowrap}
    .btn-join:hover{opacity:.85}
    .btn-copy{background:var(--surface2);border:1px solid var(--border2);border-radius:var(--r-sm);padding:6px 12px;color:var(--text2);font-size:11px;cursor:pointer;transition:all .18s;white-space:nowrap}
    .btn-copy:hover{color:var(--text)}
    .btn-copy.copied{color:var(--green);border-color:rgba(62,207,142,.3)}
    /* note cards */
    .note-card{background:var(--surface);border:1px solid var(--border);border-radius:var(--r);padding:16px 18px;animation:fadeUp .2s ease both;transition:border-color .18s,transform .18s}
    .note-card:hover{border-color:var(--border2);transform:translateY(-1px)}
    .note-card.hidden{display:none}
    .note-card-inner{display:grid;grid-template-columns:1fr auto;gap:14px;align-items:start}
    .discord-url{font-family:'SF Mono','Fira Code',monospace;font-size:13px;font-weight:600;color:var(--accent);text-decoration:none;display:block;margin-bottom:6px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
    .discord-url:hover{text-decoration:underline}
    .note-meta{display:flex;align-items:center;gap:7px;flex-wrap:wrap;margin-bottom:7px}
    .date-pill{font-size:10px;padding:2px 8px;border-radius:20px;font-weight:500}
    .date-fresh{background:rgba(62,207,142,.1);color:var(--green);border:1px solid rgba(62,207,142,.2)}
    .date-old{background:rgba(245,166,35,.1);color:var(--orange);border:1px solid rgba(245,166,35,.2)}
    .art-link{font-size:11px;color:var(--text3);text-decoration:none;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;max-width:300px;display:inline-block;vertical-align:middle}
    .art-link:hover{color:var(--text2);text-decoration:underline}
    .note-ctx{font-size:12px;color:var(--text2);line-height:1.6;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;margin-top:6px}
    .note-ctx.exp{display:block}
    .toggle-row{display:flex;align-items:center;gap:10px;margin-top:12px}
    .toggle{position:relative;width:36px;height:20px;flex-shrink:0}
    .toggle input{opacity:0;width:0;height:0}
    .toggle-slider{position:absolute;inset:0;background:var(--surface3);border-radius:20px;cursor:pointer;transition:.2s}
    .toggle-slider::before{content:'';position:absolute;width:14px;height:14px;left:3px;top:3px;background:#fff;border-radius:50%;transition:.2s}
    .toggle input:checked + .toggle-slider{background:var(--accent)}
    .toggle input:checked + .toggle-slider::before{transform:translateX(16px)}
    .toggle-label{font-size:12px;color:var(--text2)}
    ::-webkit-scrollbar{width:5px}
    ::-webkit-scrollbar-track{background:transparent}
    ::-webkit-scrollbar-thumb{background:var(--border2);border-radius:3px}
    @media(max-width:600px){
      h1{font-size:26px}
      .hero{padding:40px 16px 28px}
      nav{padding:14px 16px;flex-wrap:wrap;gap:10px}
      .main{padding:0 14px 60px}
      .input-row{flex-direction:column}
      .server-card,.note-card-inner{grid-template-columns:1fr}
      .card-right{flex-direction:row;justify-content:flex-start}
    }
  </style>
</head>
<body>
<div class="app">
  <div class="blob blob-1"></div>
  <div class="blob blob-2"></div>

  <nav>
    <div class="logo">
      <div class="logo-mark">⚡</div>
      <div class="logo-name">Discord<span>Harvest</span></div>
    </div>
    <div class="tabs">
      <button class="tab active" onclick="switchTab('disboard',this)">🔍 Search</button>
      $noteTabHtml
    </div>
  </nav>

  <!-- ═══ DISBOARD PAGE ═══ -->
  <div class="page active" id="page-disboard">
    <div class="hero">
      <div class="eyebrow"><div class="pulse"></div>Finance Communities</div>
      <h1>Find Trading<br/>Servers</h1>
      <p>Search for finance and trading Discord communities by category.</p>
    </div>
    <div class="main">
      <div class="card" id="db-search-card">
        <span class="card-label">Tag to search</span>
        <div class="input-row">
          <input id="db-tag-input" class="txt-input" type="text" placeholder="e.g. forex, crypto, trading-signals…" autocomplete="off" spellcheck="false"/>
          <button class="btn btn-primary" id="db-btn" onclick="dbSearch()">Search</button>
          <button class="btn btn-ghost" onclick="dbClear()">Clear</button>
        </div>
        <span class="card-label">Quick presets</span>
        <div class="preset-row" id="db-presets" style="margin-bottom:15px"></div>
      </div>

      <div class="progress" id="db-progress">
        <div class="progress-box">
          <div class="progress-txt" id="db-progress-txt">Fetching results…</div>
          <div class="progress-bg"><div class="progress-bar" id="db-progress-bar"></div></div>
        </div>
      </div>
      <div class="status" id="db-status"></div>

      <div class="results" id="db-results">
        <div class="results-bar">
          <div class="results-title">Results <span class="count-pill" id="db-count">0</span></div>
          <div class="action-row">
            <button class="btn btn-ghost btn-sm" onclick="dbExcelExport()">⬇ Excel</button>
            <button class="btn btn-ghost btn-sm" onclick="dbCsvExport()">⬇ CSV</button>
            <button class="btn btn-ghost btn-sm" onclick="dbCopyAll()">Copy All Links</button>
          </div>
        </div>

        <!-- Pagination controls -->
        <div class="pagination" id="db-pagination">
          <button class="btn btn-ghost btn-sm" id="db-prev" onclick="dbChangePage(-1)" disabled>← Prev</button>
          <span class="pag-info" id="db-pag-info">Page <strong>1</strong></span>
          <button class="btn btn-ghost btn-sm" id="db-next" onclick="dbChangePage(1)" disabled>Next →</button>
        </div>

        <div id="db-filter-row" style="display:flex;gap:5px;flex-wrap:wrap;margin-bottom:8px;"></div>

        <div style="display:flex;gap:8px;flex-wrap:wrap;margin-bottom:10px;align-items:center;">
          <input class="kw-input" id="db-kw" style="flex:1;min-width:180px" type="text" placeholder="Search name, description, tags, member count…" oninput="dbFilter()"/>
          <select id="db-sort" class="txt-input" style="width:auto;padding:9px 12px;flex-shrink:0;cursor:pointer" onchange="dbSort()">
            <option value="default">Sort: Default</option>
            <option value="name">Name A–Z</option>
            <option value="online-desc">Most Online ↓</option>
          </select>
          <button class="btn btn-ghost btn-sm" onclick="dbFilterClear()">Clear</button>
        </div>
        <div class="server-list" id="db-list"></div>
      </div>
    </div>
  </div>

  $notePageHtml
</div>

<script>
// ═══════════════════════════════════════════════════════════════════
// SHARED
// ═══════════════════════════════════════════════════════════════════
function switchTab(name, el) {
  document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
  document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
  el.classList.add('active');
  document.getElementById('page-' + name).classList.add('active');
}
function esc(s) {
  return String(s||'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
}
function csvDownload(content, name) {
  const b = new Blob([content], {type:'text/csv'});
  const a = document.createElement('a'); a.href = URL.createObjectURL(b); a.download = name; a.click();
}
function xlsxDownload(bytes, name) {
  const b = new Blob([bytes], {type:'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'});
  const a = document.createElement('a'); a.href = URL.createObjectURL(b); a.download = name; a.click();
}
function copyToClipboard(text, btn, resetLabel) {
  navigator.clipboard.writeText(text).then(() => {
    if (btn) { btn.classList.add('copied'); btn.textContent = 'Copied ✓'; }
    setTimeout(() => { if (btn) { btn.classList.remove('copied'); btn.textContent = resetLabel; }}, 2000);
  });
}
function showProgress(pfx, text, pct) {
  document.getElementById(pfx+'-progress-txt').textContent = text;
  document.getElementById(pfx+'-progress-bar').style.width = pct+'%';
  document.getElementById(pfx+'-progress').style.display = 'block';
}
function setProgress(pfx, pct) { document.getElementById(pfx+'-progress-bar').style.width = pct+'%'; }
function hideProgress(pfx)    { document.getElementById(pfx+'-progress').style.display = 'none'; }
function showStatus(pfx, msg, type) {
  const el = document.getElementById(pfx+'-status');
  el.className = 'status ' + type; el.textContent = msg; el.style.display = 'block';
}
function hideStatus(pfx) { document.getElementById(pfx+'-status').style.display = 'none'; }

// ═══════════════════════════════════════════════════════════════════
// DISBOARD
// ═══════════════════════════════════════════════════════════════════
const DB_PRESETS = {
  'Forex':   ['forex','forex-trading','forex-signals','forex-signal'],
  'Crypto':  ['crypto','cryptocurrency','bitcoin','defi'],
  'Stocks':  ['stocks','stock-market','day-trading','options-trading'],
  'Trading': ['trading','trading-signals','signals','funded-trading'],
  'Gold':    ['xauusd','gold','commodities'],
  'Finance': ['finance','investing','investment'],
};

// State
let dbServers    = [];        // servers on current page
let dbAllServers = {};        // { pageNum: [servers] } — accumulates across page fetches
let dbCurrentTag = '';
let dbCurrentPage = 1;
let dbHasNext    = false;
let dbActivePreset = null;

(function initPresets() {
  const wrap = document.getElementById('db-presets');
  Object.entries(DB_PRESETS).forEach(([name, tags]) => {
    const el = document.createElement('div');
    el.className = 'preset'; el.dataset.name = name;
    el.innerHTML = \`<div class="dot"></div><span class="preset-name">\${name}</span><span style="font-size:10px;color:var(--text3);margin-left:2px">\${tags.length}t</span>\`;
    el.onclick = () => {
      if (dbActivePreset === name) {
        dbActivePreset = null;
        document.querySelectorAll('#db-presets .preset').forEach(e => e.classList.remove('active'));
        document.getElementById('db-tag-input').value = '';
        return;
      }
      dbActivePreset = name;
      document.querySelectorAll('#db-presets .preset').forEach(e => e.classList.remove('active'));
      el.classList.add('active');
      // Use the first tag of the preset as the search tag
      document.getElementById('db-tag-input').value = tags[0];
    };
    wrap.appendChild(el);
  });
})();

async function dbSearch() {
  const raw = document.getElementById('db-tag-input').value.trim();
  if (!raw) { showStatus('db', 'Enter a tag or select a preset.', 'warn'); return; }
  // Use first tag only — pagination is per-tag
  const tag = raw.split(/[,\\s]+/)[0].trim().toLowerCase();

  dbCurrentTag  = tag;
  dbCurrentPage = 1;
  dbAllServers  = {};
  await dbFetchPage(1);
}

async function dbChangePage(delta) {
  const newPage = dbCurrentPage + delta;
  if (newPage < 1) return;
  dbCurrentPage = newPage;
  await dbFetchPage(newPage);
}

async function dbFetchPage(page) {
  // If we already have this page cached, render immediately
  if (dbAllServers[page]) {
    dbServers = dbAllServers[page];
    dbRenderPage();
    return;
  }

  const btn = document.getElementById('db-btn');
  const prevBtn = document.getElementById('db-prev');
  const nextBtn = document.getElementById('db-next');
  btn.disabled = true; btn.classList.add('spinning'); btn.textContent = 'Loading';
  if (prevBtn) prevBtn.disabled = true;
  if (nextBtn) nextBtn.disabled = true;
  hideStatus('db');
  showProgress('db', \`Fetching page \${page} for "\${dbCurrentTag}"…\`, 30);

  try {
    const res = await fetch('/scrape/disboard/page', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ tag: dbCurrentTag, page }),
    });
    setProgress('db', 85);
    const data = await res.json();
    setProgress('db', 100);
    setTimeout(() => {
      hideProgress('db');
      if (!data.success) {
        showStatus('db', data.error || 'Unknown error.', 'error');
        return;
      }
      dbAllServers[page] = data.servers || [];
      dbServers  = dbAllServers[page];
      dbHasNext  = data.hasNextPage || false;
      if (!dbServers.length && page === 1) {
        showStatus('db', \`No servers found for tag "\${dbCurrentTag}". Try a different tag.\`, 'warn');
        return;
      }
      if (!dbServers.length) {
        // Went past the last page
        dbCurrentPage = page - 1;
        dbHasNext = false;
        showStatus('db', 'No more pages.', 'info');
        setTimeout(() => hideStatus('db'), 3000);
        dbRenderPage();
        return;
      }
      dbRenderPage();
    }, 250);
  } catch (e) {
    hideProgress('db');
    showStatus('db', 'Request failed: ' + e.message, 'error');
  } finally {
    btn.disabled = false; btn.classList.remove('spinning'); btn.textContent = 'Search';
  }
}

function dbRenderPage() {
  document.getElementById('db-kw').value = '';
  document.getElementById('db-results').style.display = 'block';

  // Pagination controls
  document.getElementById('db-prev').disabled = dbCurrentPage <= 1;
  document.getElementById('db-next').disabled = !dbHasNext;
  document.getElementById('db-pag-info').innerHTML =
    \`Page <strong>\${dbCurrentPage}</strong>\${dbHasNext ? ' — more available' : ' (last page)'}\`;

  // Source tag chips
  const row = document.getElementById('db-filter-row');
  row.innerHTML = '';
  const allChip = makeChip('all', 'All', true);
  row.appendChild(allChip);

  // Cards
  const list = document.getElementById('db-list');
  list.innerHTML = '';
  dbServers.forEach((s, i) => list.appendChild(dbCard(s, i)));
  dbUpdateCount();

  const total = Object.values(dbAllServers).reduce((n, arr) => n + arr.length, 0);
  showStatus('db', \`Page \${dbCurrentPage}: \${dbServers.length} servers (total fetched: \${total})\`, 'info');
  window.scrollTo({ top: 0, behavior: 'smooth' });
}

function dbCard(s, i) {
  const el = document.createElement('div');
  el.className = 'server-card';
  el.dataset.tag    = s.sourceTag || '';
  el.dataset.name   = (s.name || '').toLowerCase();
  el.dataset.online = s.onlineCount ? s.onlineCount.replace(/[^0-9]/g, '') || '0' : '0';
  el.dataset.search = (s.name + ' ' + s.description + ' ' + s.sourceTag + ' ' + (s.tags||[]).join(' ') + ' ' + (s.onlineCount||'') + ' ' + (s.memberCount||'')).toLowerCase();
  el.style.animationDelay = Math.min(i * 22, 300) + 'ms';
  const tags = (s.tags || []).slice(0, 5).map(t => \`<span class="card-tag">#\${esc(t)}</span>\`).join('');
  const mem  = s.memberCount ? \`<span class="stat"><span class="stat-dot"></span>\${esc(s.memberCount)}</span>\` : '';
  const online = s.onlineCount ? \`<span class="stat"><span class="stat-dot"></span>\${esc(s.onlineCount)} online</span>\` : '';
  const descId = 'dbd-' + i;
  el.innerHTML = \`
    <div>
      <div class="card-name">\${esc(s.name)}</div>
      <div class="card-meta"><span class="src-tag">#\${esc(s.sourceTag)}</span>\${mem}\${online}</div>
      \${s.description ? \`<div class="card-desc" id="\${descId}">\${esc(s.description)}</div>
      \${s.description.length > 100 ? \`<button class="exp-btn" onclick="toggleDesc('\${descId}',this)">Show more ↓</button>\` : ''}\` : ''}
      \${tags ? \`<div class="card-tags">\${tags}</div>\` : ''}
    </div>
    <div class="card-right">
      <a class="btn-join" href="\${esc(s.joinUrl)}" target="_blank" rel="noopener">Join ↗</a>
      <button class="btn-copy btn-sm" onclick="copyToClipboard('\${esc(s.joinUrl)}',this,'Copy link')">Copy link</button>
    </div>\`;
  return el;
}

function makeChip(value, label, active) {
  const el = document.createElement('div');
  el.className = 'chip' + (active ? ' active' : '');
  el.dataset.tag = value; el.textContent = label;
  el.onclick = () => {
    document.querySelectorAll('#db-filter-row .chip').forEach(c => c.classList.remove('active'));
    el.classList.add('active');
    dbFilter();
  };
  return el;
}

let dbSortMode = 'default';
function dbSort() { dbSortMode = document.getElementById('db-sort').value; dbFilter(); }

function dbFilter() {
  const kw = document.getElementById('db-kw').value.toLowerCase().trim();
  const activeChip = document.querySelector('#db-filter-row .chip.active');
  const activeTag  = activeChip ? activeChip.dataset.tag : 'all';
  const cards = [...document.querySelectorAll('.server-card')];

  // Apply text + tag filter
  cards.forEach(c => {
    const kwOk  = !kw || c.dataset.search.includes(kw);
    const tagOk = activeTag === 'all' || c.dataset.tag === activeTag;
    c.classList.toggle('hidden', !kwOk || !tagOk);
  });

  // Sort visible cards in-place
  const list = document.getElementById('db-list');
  const visible = cards.filter(c => !c.classList.contains('hidden'));
  const hidden  = cards.filter(c =>  c.classList.contains('hidden'));
  if (dbSortMode === 'name') {
    visible.sort((a, b) => (a.dataset.name||'').localeCompare(b.dataset.name||''));
  } else if (dbSortMode === 'online-desc') {
    visible.sort((a, b) => parseInt(b.dataset.online||'0') - parseInt(a.dataset.online||'0'));
  }
  [...visible, ...hidden].forEach(c => list.appendChild(c));
  dbUpdateCount();
}
function dbFilterClear() {
  document.getElementById('db-kw').value = '';
  document.getElementById('db-sort').value = 'default';
  dbSortMode = 'default';
  dbFilter();
}
function dbUpdateCount() {
  const n = document.querySelectorAll('.server-card:not(.hidden)').length;
  document.getElementById('db-count').textContent = n + ' server' + (n !== 1 ? 's' : '');
}
function dbClear() {
  document.getElementById('db-tag-input').value = '';
  document.getElementById('db-kw').value = '';
  document.querySelectorAll('#db-presets .preset').forEach(e => e.classList.remove('active'));
  dbActivePreset = null; dbServers = []; dbAllServers = {};
  document.getElementById('db-results').style.display = 'none';
  hideStatus('db');
}
function dbCopyAll() {
  const links = [...document.querySelectorAll('.server-card:not(.hidden) .btn-join')].map(a => a.href);
  navigator.clipboard.writeText(links.join('\\n')).then(() => {
    showStatus('db', links.length + ' links copied.', 'info');
    setTimeout(() => hideStatus('db'), 3000);
  });
}
function dbCsvExport() {
  // Export ALL fetched pages combined
  const all = Object.values(dbAllServers).flat();
  const h = ['Name','Description','Join URL','Source Tag','Online Count','Tags'];
  const rows = all.map(s => [
    s.name, \`"\${(s.description||'').replace(/"/g,'""')}"\`, s.joinUrl,
    s.sourceTag, s.onlineCount||'', (s.tags||[]).join(';')
  ].join(','));
  csvDownload([h.join(','), ...rows].join('\\n'), 'discord_servers.csv');
}
async function dbExcelExport() {
  const all = Object.values(dbAllServers).flat();
  const res = await fetch('/export/disboard', {
    method: 'POST', headers: {'Content-Type':'application/json'},
    body: JSON.stringify({ servers: all }),
  });
  const bytes = await res.arrayBuffer();
  xlsxDownload(new Uint8Array(bytes), 'discord_servers.xlsx');
}


// ═══════════════════════════════════════════════════════════════════
// NOTE.COM  (only rendered when noteEnabled=true server-side)
// ═══════════════════════════════════════════════════════════════════
let noteResults = [];
function notePreset(kw) { document.getElementById('note-kw-input').value = kw; }

async function noteSearch() {
  const kw = document.getElementById('note-kw-input')?.value.trim();
  if (!kw) { showStatus('note', 'Enter a keyword.', 'warn'); return; }
  const onlyRecent = document.getElementById('note-recent-toggle')?.checked ?? true;
  const btn = document.getElementById('note-btn');
  btn.disabled = true; btn.classList.add('spinning'); btn.textContent = 'Harvesting';
  hideStatus('note'); document.getElementById('note-results').style.display = 'none';
  showProgress('note', 'Searching note.com articles…', 20);
  try {
    const res = await fetch('/scrape/note', {
      method: 'POST', headers: {'Content-Type':'application/json'},
      body: JSON.stringify({ keyword: kw, onlyRecent }),
    });
    setProgress('note', 70);
    const data = await res.json();
    if (!data.success) { hideProgress('note'); showStatus('note', data.error || 'Error.', 'error'); return; }
    noteResults = data.results || [];
    setProgress('note', 100);
    setTimeout(() => {
      hideProgress('note');
      if (!noteResults.length) { showStatus('note', \`No Discord links found for "\${kw}".\`, 'warn'); return; }
      noteRender(data);
    }, 250);
  } catch (e) { hideProgress('note'); showStatus('note', 'Request failed: ' + e.message, 'error'); }
  finally { btn.disabled = false; btn.classList.remove('spinning'); btn.textContent = 'Harvest'; }
}

function noteRender(data) {
  document.getElementById('note-filter-kw').value = '';
  const list = document.getElementById('note-list'); list.innerHTML = '';
  noteResults.forEach((r, i) => list.appendChild(noteCard(r, i)));
  document.getElementById('note-results').style.display = 'block';
  noteUpdateCount();
  showStatus('note', \`Found \${data.totalLinksFound} link(s) across \${data.totalArticlesChecked} article(s).\`, 'info');
}
function noteCard(r, i) {
  const el = document.createElement('div');
  el.className = 'note-card';
  el.dataset.search = (r.discordUrl + ' ' + r.inviteCode + ' ' + r.articleTitle + ' ' + r.context).toLowerCase();
  el.dataset.days   = (r.daysAgo !== null && r.daysAgo !== undefined) ? String(r.daysAgo) : '999999';
  el.style.animationDelay = Math.min(i * 22, 300) + 'ms';
  const daysAgo = r.daysAgo;
  const dateTxt = r.publishedDate ? (daysAgo !== null ? \`\${daysAgo}d ago\` : r.publishedDate.substring(0,10)) : 'Date unknown';
  const dateClass = (daysAgo !== null && daysAgo <= 365) ? 'date-fresh' : 'date-old';
  const ctxId = 'nctx-' + i;
  const hasLong = r.context && r.context.length > 120;
  el.innerHTML = \`
    <div class="note-card-inner">
      <div>
        <a class="discord-url" href="\${esc(r.discordUrl)}" target="_blank" rel="noopener">\${esc(r.discordUrl)}</a>
        <div class="note-meta">
          <span class="date-pill \${dateClass}">\${dateTxt}</span>
          <a class="art-link" href="\${esc(r.articleUrl)}" target="_blank" rel="noopener" title="\${esc(r.articleTitle)}">\${esc(r.articleTitle||r.articleUrl)}</a>
        </div>
        \${r.context ? \`<div class="note-ctx" id="\${ctxId}">\${esc(r.context)}</div>
        \${hasLong ? \`<button class="exp-btn" onclick="toggleDesc('\${ctxId}',this)">Show more ↓</button>\` : ''}\` : ''}
      </div>
      <div class="card-right">
        <a class="btn-join" href="\${esc(r.discordUrl)}" target="_blank" rel="noopener">Join ↗</a>
        <button class="btn-copy btn-sm" onclick="copyToClipboard('\${esc(r.discordUrl)}',this,'Copy link')">Copy link</button>
      </div>
    </div>\`;
  return el;
}
let noteDateMaxDays = 0;

function noteDateFilter(chip) {
  document.querySelectorAll('#note-date-row .chip').forEach(c => c.classList.remove('active'));
  chip.classList.add('active');
  noteDateMaxDays = parseInt(chip.dataset.days || '0');
  noteApplyFilters();
}

function noteApplyFilters() {
  const kw       = document.getElementById('note-filter-kw').value.toLowerCase().trim();
  const sortMode = document.getElementById('note-sort')?.value || 'newest';
  const cards    = [...document.querySelectorAll('.note-card')];

  // Filter by keyword + date
  cards.forEach(c => {
    const kwOk   = !kw || c.dataset.search.includes(kw);
    const days   = parseInt(c.dataset.days || '999999');
    const dateOk = !noteDateMaxDays || days <= noteDateMaxDays;
    c.classList.toggle('hidden', !kwOk || !dateOk);
  });

  // Sort visible cards
  const list    = document.getElementById('note-list');
  const visible = cards.filter(c => !c.classList.contains('hidden'));
  const hidden  = cards.filter(c =>  c.classList.contains('hidden'));
  if (sortMode === 'newest') {
    visible.sort((a, b) => parseInt(a.dataset.days||'999999') - parseInt(b.dataset.days||'999999'));
  } else {
    visible.sort((a, b) => parseInt(b.dataset.days||'999999') - parseInt(a.dataset.days||'999999'));
  }
  [...visible, ...hidden].forEach(c => list.appendChild(c));
  noteUpdateCount();
}

function noteFilter()      { noteApplyFilters(); }
function noteFilterClear() { document.getElementById('note-filter-kw').value = ''; noteApplyFilters(); }
function noteUpdateCount() {
  const n = document.querySelectorAll('.note-card:not(.hidden)').length;
  document.getElementById('note-count').textContent = n + ' link' + (n !== 1 ? 's' : '');
}
function noteClear() {
  document.getElementById('note-kw-input').value = '';
  document.getElementById('note-filter-kw').value = '';
  noteDateMaxDays = 0;
  document.querySelectorAll('#note-date-row .chip').forEach((c,i) => c.classList.toggle('active', i===0));
  if (document.getElementById('note-sort')) document.getElementById('note-sort').value = 'newest';
  noteResults = []; document.getElementById('note-results').style.display = 'none'; hideStatus('note');
}
function noteCopyAll() {
  const links = [...document.querySelectorAll('.note-card:not(.hidden) .discord-url')].map(a => a.href);
  navigator.clipboard.writeText(links.join('\\n')).then(() => {
    showStatus('note', links.length + ' links copied.', 'info'); setTimeout(() => hideStatus('note'), 3000);
  });
}
function noteCsvExport() {
  const h = ['Discord URL','Invite Code','Article Title','Article URL','Published Date','Days Ago','Context'];
  const rows = noteResults.map(r => [
    r.discordUrl||'', r.inviteCode||'', \`"\${(r.articleTitle||'').replace(/"/g,'""')}"\`,
    r.articleUrl||'', r.publishedDate||'', r.daysAgo||'', \`"\${(r.context||'').replace(/"/g,'""')}"\`
  ].join(','));
  csvDownload([h.join(','), ...rows].join('\\n'), 'note_discord_links.csv');
}
async function noteExcelExport() {
  const res = await fetch('/export/note', {
    method: 'POST', headers: {'Content-Type':'application/json'},
    body: JSON.stringify({ results: noteResults }),
  });
  const bytes = await res.arrayBuffer();
  xlsxDownload(new Uint8Array(bytes), 'note_discord_links.xlsx');
}
async function noteUploadFile(input) {
  const file = input.files[0]; if (!file) return;
  document.getElementById('note-file-name').textContent = file.name;
  hideStatus('note'); document.getElementById('note-results').style.display = 'none';
  showProgress('note', 'Parsing note.com article HTML…', 50);
  const reader = new FileReader();
  reader.onload = async (e) => {
    try {
      const res = await fetch('/parse/note', {
        method: 'POST', headers: {'Content-Type':'application/json'},
        body: JSON.stringify({ html: e.target.result, url: 'Uploaded File (' + file.name + ')' }),
      });
      setProgress('note', 100); const data = await res.json(); hideProgress('note');
      if (!data.success) { showStatus('note', data.error || 'Parse error.', 'error'); return; }
      noteResults = data.results || [];
      if (!noteResults.length) { showStatus('note', 'No Discord links found.', 'warn'); return; }
      noteRender(data);
    } catch (err) { hideProgress('note'); showStatus('note', 'Parse failed: ' + err.message, 'error'); }
  };
  reader.readAsText(file);
}

// ═══════════════════════════════════════════════════════════════════
// SHARED UTILS
// ═══════════════════════════════════════════════════════════════════
function toggleDesc(id, btn) {
  const el = document.getElementById(id);
  el.classList.toggle('exp');
  btn.textContent = el.classList.contains('exp') ? 'Show less ↑' : 'Show more ↓';
}

document.getElementById('db-tag-input').addEventListener('keydown', e => { if (e.key === 'Enter') dbSearch(); });
const noteInput = document.getElementById('note-kw-input');
if (noteInput) noteInput.addEventListener('keydown', e => { if (e.key === 'Enter') noteSearch(); });
</script>
</body>
</html>
''';
}

// ─── note.com page HTML (injected only when noteEnabled=true) ─────────────────
const String _notePage = '''
  <div class="page" id="page-note">
    <div class="hero">
      <div class="eyebrow"><div class="pulse"></div>note.com Scraper</div>
      <h1>Harvest from<br/>note.com</h1>
      <p>Finds finance Discord links inside note.com articles. Only shows servers from articles published within the last 3 years.</p>
    </div>
    <div class="main">
      <div class="card">
        <span class="card-label">Finance keyword</span>
        <div class="input-row">
          <input id="note-kw-input" class="txt-input" type="text" placeholder="e.g. forex, crypto, bitcoin…" autocomplete="off" spellcheck="false"/>
          <button class="btn btn-primary" id="note-btn" onclick="noteSearch()">Harvest</button>
          <button class="btn btn-ghost" onclick="noteClear()">Clear</button>
        </div>
        <div class="preset-row" style="margin-bottom:14px">
          <div class="preset" onclick="notePreset('forex')"><div class="dot"></div><span class="preset-name">Forex</span></div>
          <div class="preset" onclick="notePreset('crypto trading')"><div class="dot"></div><span class="preset-name">Crypto</span></div>
          <div class="preset" onclick="notePreset('bitcoin')"><div class="dot"></div><span class="preset-name">Bitcoin</span></div>
          <div class="preset" onclick="notePreset('stock trading')"><div class="dot"></div><span class="preset-name">Stocks</span></div>
          <div class="preset" onclick="notePreset('xauusd gold trading')"><div class="dot"></div><span class="preset-name">Gold / XAUUSD</span></div>
          <div class="preset" onclick="notePreset('funded trader prop firm')"><div class="dot"></div><span class="preset-name">Prop Firms</span></div>
        </div>
        <div class="toggle-row">
          <label class="toggle"><input type="checkbox" id="note-recent-toggle" checked><span class="toggle-slider"></span></label>
          <span class="toggle-label">Only articles from the last 3 years</span>
        </div>
        <div style="margin-top:15px;padding-top:15px;border-top:1px dashed var(--border2);">
          <span class="card-label">Or upload a saved note.com article HTML</span>
          <div style="display:flex;gap:8px;align-items:center;">
            <input type="file" id="note-file-input" accept=".html,.htm,.txt" style="display:none" onchange="noteUploadFile(this)"/>
            <button class="btn btn-ghost btn-sm" onclick="document.getElementById('note-file-input').click()">📁 Select HTML File</button>
            <span id="note-file-name" style="font-size:12px;color:var(--text2)">No file selected</span>
          </div>
        </div>
      </div>
      <div class="card" style="background:rgba(62,207,142,0.04);border-color:rgba(62,207,142,0.15)">
        <span style="font-size:12px;color:var(--green);line-height:1.7">
          ✓ Uses note.com's own search API to find articles containing Discord links, then fetches each article's content directly — no Google needed.
        </span>
      </div>
      <div class="progress" id="note-progress">
        <div class="progress-box">
          <div class="progress-txt" id="note-progress-txt">Discovering articles…</div>
          <div class="progress-bg"><div class="progress-bar" id="note-progress-bar"></div></div>
        </div>
      </div>
      <div class="status" id="note-status"></div>
      <div class="results" id="note-results">
        <div class="results-bar">
          <div class="results-title">Results <span class="count-pill" id="note-count">0</span></div>
          <div class="action-row">
            <button class="btn btn-ghost btn-sm" onclick="noteExcelExport()">⬇ Excel</button>
            <button class="btn btn-ghost btn-sm" onclick="noteCsvExport()">⬇ CSV</button>
            <button class="btn btn-ghost btn-sm" onclick="noteCopyAll()">Copy All Links</button>
          </div>
        </div>
        <div style="display:flex;gap:6px;flex-wrap:wrap;align-items:center;margin-bottom:10px;">
          <div id="note-date-row" style="display:flex;gap:5px;flex-wrap:wrap;">
            <div class="chip active" data-days="0"    onclick="noteDateFilter(this)">Any time</div>
            <div class="chip"        data-days="30"   onclick="noteDateFilter(this)">Last 30 days</div>
            <div class="chip"        data-days="180"  onclick="noteDateFilter(this)">Last 6 months</div>
            <div class="chip"        data-days="365"  onclick="noteDateFilter(this)">Last year</div>
          </div>
          <select id="note-sort" class="txt-input" style="width:auto;padding:7px 10px;font-size:12px;flex-shrink:0;cursor:pointer;margin-left:auto" onchange="noteApplyFilters()">
            <option value="newest">Newest first</option>
            <option value="oldest">Oldest first</option>
          </select>
        </div>
        <div class="kw-row">
          <input class="kw-input" id="note-filter-kw" type="text" placeholder="Search invite code, title, article context…" oninput="noteApplyFilters()"/>
          <button class="btn btn-ghost btn-sm" onclick="noteFilterClear()">Clear</button>
        </div>
        <div class="server-list" id="note-list"></div>
      </div>
    </div>
  </div>
''';