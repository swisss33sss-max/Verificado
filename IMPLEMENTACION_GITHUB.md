# 🔄 Implementación de Sincronización con GitHub

## Análisis de la aplicación Materiales

La aplicación de **Materiales** usa **GitHub como base de datos en la nube**:

### Cómo funciona:

1. **Almacena datos en un archivo JSON** en GitHub (`db.json`)
2. **Lee el archivo** usando la API de GitHub
3. **Modifica datos localmente** (en memoria JavaScript)
4. **Guarda cambios** de vuelta a GitHub cada ~2 segundos

### Estructura del sistema:

```
GitHub Repository
└── db.json
    ├── materiales: []          # Lista de materiales del Excel
    ├── fisicos: {}             # Cantidades físicas ingresadas
    ├── ubicaciones: {}         # Ubicaciones de cajón asignadas
    ├── stockOut: {}            # Stock retirado
    └── nuevos: []              # Materiales agregados manualmente
```

### Ventajas:
✅ Sincronización entre dispositivos
✅ Respaldo automático en la nube
✅ Historial de cambios (commits de GitHub)
✅ Colaboración multi-usuario
✅ No requiere servidor propio

### Desventajas:
⚠️ Requiere token de GitHub
⚠️ Límite de 5000 requests/hora
⚠️ Archivos grandes pueden ser lentos

---

## Plan de Implementación para Verificado

### Estructura propuesta:

```
GitHub Repository (usuario/verificado-data)
├── equipos.json              # Datos principales
│   ├── allSheetsData: {}
│   ├── allSheetsHeaders: {}
│   ├── sheetNames: []
│   ├── currentSheetName: ""
│   ├── fisicos: {}           # Cantidades físicas ingresadas
│   ├── ubicaciones: {}       # Ubicaciones asignadas
│   └── verificados: {}       # Estado de verificación
│
├── estaciones.json           # Datos de estaciones de agua
│   ├── preventivos: []
│   ├── correctivos: []
│   ├── suministros: []
│   ├── volumenes: []
│   └── certificados: []
│
└── imagenes/                 # Carpeta de imágenes
    ├── SC2566AW000912.jpg
    ├── EST-01543.jpg
    └── ...
```

---

## Implementación paso a paso

### 1. Configuración de GitHub

Crear un repositorio en GitHub:
- Nombre: `verificado-data`
- Visibilidad: Privado (para datos sensibles)
- Crear archivo `equipos.json` con estructura inicial
- Crear archivo `estaciones.json` con estructura inicial

### 2. Obtener Token de GitHub

1. Ir a GitHub → Settings → Developer settings → Personal access tokens
2. Generate new token (classic)
3. Permisos necesarios:
   - ✅ repo (Full control of private repositories)
4. Copiar el token generado (empieza con `ghp_`)

### 3. Modificar app.js

Agregar al inicio del archivo:

```javascript
// ═══════════════════════════════════════
// GITHUB SYNC CONFIGURATION
// ═══════════════════════════════════════
let GITHUB_TOKEN = '';
let GITHUB_REPO = '';  // formato: usuario/repo
let GITHUB_BRANCH = 'main';
let GITHUB_EQUIPOS_PATH = 'equipos.json';
let GITHUB_ESTACIONES_PATH = 'estaciones.json';
let GITHUB_SHA_EQUIPOS = '';
let GITHUB_SHA_ESTACIONES = '';
let SYNC_ENABLED = false;
let SYNC_TIMER = null;
let SYNC_DELAY = 2000; // 2 segundos

const GITHUB_CONFIG_KEY = 'verificado_github_config';

// Cargar configuración guardada
function loadGitHubConfig() {
    try {
        const saved = localStorage.getItem(GITHUB_CONFIG_KEY);
        if (saved) {
            const config = JSON.parse(saved);
            GITHUB_TOKEN = config.token || '';
            GITHUB_REPO = config.repo || '';
            return true;
        }
    } catch (e) {
        console.error('Error cargando config GitHub:', e);
    }
    return false;
}

// Guardar configuración
function saveGitHubConfig(token, repo) {
    GITHUB_TOKEN = token;
    GITHUB_REPO = repo;
    localStorage.setItem(GITHUB_CONFIG_KEY, JSON.stringify({
        token: token,
        repo: repo
    }));
    SYNC_ENABLED = !!(token && repo);
}

// Headers para API de GitHub
function githubHeaders() {
    return {
        'Authorization': `Bearer ${GITHUB_TOKEN}`,
        'Accept': 'application/vnd.github.v3+json',
        'Content-Type': 'application/json'
    };
}

// Descargar archivo de GitHub
async function githubDownload(path) {
    if (!SYNC_ENABLED) return null;
    
    try {
        const url = `https://api.github.com/repos/${GITHUB_REPO}/contents/${path}?ref=${GITHUB_BRANCH}&t=${Date.now()}`;
        const response = await fetch(url, { headers: githubHeaders() });
        
        if (!response.ok) {
            throw new Error(`HTTP ${response.status}`);
        }
        
        const data = await response.json();
        
        // Guardar SHA para futuras actualizaciones
        if (path === GITHUB_EQUIPOS_PATH) {
            GITHUB_SHA_EQUIPOS = data.sha;
        } else if (path === GITHUB_ESTACIONES_PATH) {
            GITHUB_SHA_ESTACIONES = data.sha;
        }
        
        // Decodificar contenido Base64
        const content = atob(data.content.replace(/\n/g, ''));
        const bytes = new Uint8Array(content.length);
        for (let i = 0; i < content.length; i++) {
            bytes[i] = content.charCodeAt(i);
        }
        
        return JSON.parse(new TextDecoder('utf-8').decode(bytes));
        
    } catch (error) {
        console.error('Error descargando de GitHub:', error);
        showToast('Error sincronizando: ' + error.message, 'error');
        return null;
    }
}

// Subir archivo a GitHub
async function githubUpload(path, data, sha) {
    if (!SYNC_ENABLED) return false;
    
    try {
        const content = btoa(unescape(encodeURIComponent(JSON.stringify(data, null, 2))));
        const timestamp = new Date().toLocaleString('es-AR');
        
        const response = await fetch(
            `https://api.github.com/repos/${GITHUB_REPO}/contents/${path}`,
            {
                method: 'PUT',
                headers: githubHeaders(),
                body: JSON.stringify({
                    message: `Actualización automática - ${timestamp}`,
                    content: content,
                    sha: sha,
                    branch: GITHUB_BRANCH
                })
            }
        );
        
        if (!response.ok) {
            const error = await response.json();
            throw new Error(error.message || `HTTP ${response.status}`);
        }
        
        const result = await response.json();
        
        // Actualizar SHA
        if (path === GITHUB_EQUIPOS_PATH) {
            GITHUB_SHA_EQUIPOS = result.content.sha;
        } else if (path === GITHUB_ESTACIONES_PATH) {
            GITHUB_SHA_ESTACIONES = result.content.sha;
        }
        
        console.log(`✅ Guardado en GitHub: ${path}`);
        return true;
        
    } catch (error) {
        console.error('Error subiendo a GitHub:', error);
        showToast('Error guardando: ' + error.message, 'error');
        return false;
    }
}

// Programar guardado automático
function scheduleSync() {
    if (!SYNC_ENABLED) return;
    
    clearTimeout(SYNC_TIMER);
    SYNC_TIMER = setTimeout(async () => {
        await syncToGitHub();
    }, SYNC_DELAY);
}

// Sincronizar datos a GitHub
async function syncToGitHub() {
    if (!SYNC_ENABLED) return;
    
    updateSyncStatus('busy', 'Guardando...');
    
    // Preparar datos de equipos
    const equiposData = {
        allSheetsData: globalAllSheetsData,
        allSheetsHeaders: globalAllSheetsHeaders,
        sheetNames: globalSheetNames,
        currentSheetName: globalCurrentSheetName,
        fileName: exportFileName.value,
        lastSync: new Date().toISOString()
    };
    
    // Guardar equipos
    const success = await githubUpload(
        GITHUB_EQUIPOS_PATH,
        equiposData,
        GITHUB_SHA_EQUIPOS
    );
    
    if (success) {
        updateSyncStatus('ok', 'Sincronizado');
        // También guardar en IndexedDB como respaldo
        await saveExcelToDB();
    } else {
        updateSyncStatus('error', 'Error');
    }
}

// Cargar datos desde GitHub
async function loadFromGitHub() {
    if (!SYNC_ENABLED) return false;
    
    updateSyncStatus('busy', 'Cargando...');
    
    const data = await githubDownload(GITHUB_EQUIPOS_PATH);
    
    if (data) {
        // Cargar datos
        globalAllSheetsData = data.allSheetsData || {};
        globalAllSheetsHeaders = data.allSheetsHeaders || {};
        globalSheetNames = data.sheetNames || [];
        globalCurrentSheetName = data.currentSheetName || '';
        
        if (globalCurrentSheetName) {
            globalDataRaw = globalAllSheetsData[globalCurrentSheetName] || [];
            globalHeaders = globalAllSheetsHeaders[globalCurrentSheetName] || [];
        }
        
        if (data.fileName) {
            exportFileName.value = data.fileName;
        }
        
        updateSyncStatus('ok', 'Sincronizado');
        
        // También guardar en IndexedDB
        await saveExcelToDB();
        
        return true;
    }
    
    updateSyncStatus('error', 'Error al cargar');
    return false;
}

// Actualizar indicador de estado
function updateSyncStatus(status, text) {
    const indicator = document.getElementById('syncStatus');
    if (!indicator) return;
    
    indicator.className = status; // 'ok', 'busy', 'error'
    indicator.textContent = text;
}

// Mostrar toast notification
function showToast(message, type = 'info') {
    // Implementar notificación toast
    console.log(`[${type}] ${message}`);
}
```

### 4. Modificar index.html

Agregar barra de configuración de GitHub al principio (después del header):

```html
<div class="github-config-bar" id="githubConfigBar">
    <div class="config-content">
        <div class="sync-status">
            <span id="syncStatus" class="status-indicator">⚪ No sincronizado</span>
        </div>
        <div class="config-inputs">
            <label>
                Token GitHub:
                <input type="password" id="githubToken" placeholder="ghp_xxxxxxxxxxxx" autocomplete="off">
            </label>
            <label>
                Repositorio:
                <input type="text" id="githubRepo" placeholder="usuario/repo" value="">
            </label>
            <button class="btn btn-primary btn-sm" onclick="connectGitHub()">
                🔗 Conectar
            </button>
            <button class="btn btn-secondary btn-sm" onclick="disconnectGitHub()">
                ⛓️‍💥 Desconectar
            </button>
            <button class="btn btn-secondary btn-sm" onclick="toggleGitHubConfig()">
                👁️ Ocultar
            </button>
        </div>
    </div>
</div>

<style>
.github-config-bar {
    background: linear-gradient(135deg, #24292e 0%, #1a1f24 100%);
    padding: 12px 20px;
    border-bottom: 2px solid #00d9ff;
}

.config-content {
    max-width: 1200px;
    margin: 0 auto;
    display: flex;
    gap: 20px;
    align-items: center;
    flex-wrap: wrap;
}

.sync-status {
    display: flex;
    align-items: center;
    gap: 8px;
}

.status-indicator {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    font-size: 0.85rem;
    padding: 4px 10px;
    border-radius: 12px;
    background: rgba(255,255,255,0.1);
    color: #fff;
}

.status-indicator.ok {
    background: rgba(0,255,136,0.2);
    color: #00ff88;
}

.status-indicator.busy {
    background: rgba(255,200,0,0.2);
    color: #ffc800;
}

.status-indicator.error {
    background: rgba(255,100,100,0.2);
    color: #ff6464;
}

.config-inputs {
    display: flex;
    gap: 10px;
    align-items: center;
    flex: 1;
    flex-wrap: wrap;
}

.config-inputs label {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 0.85rem;
    color: #aaa;
}

.config-inputs input {
    padding: 6px 10px;
    border: 1px solid rgba(255,255,255,0.2);
    border-radius: 6px;
    background: rgba(0,0,0,0.3);
    color: #fff;
    font-size: 0.85rem;
    outline: none;
}

.config-inputs input[type="password"] {
    width: 200px;
    font-family: monospace;
    letter-spacing: 2px;
}

.config-inputs input[type="text"] {
    width: 180px;
}

.config-inputs input:focus {
    border-color: #00d9ff;
}

.btn-sm {
    padding: 6px 14px;
    font-size: 0.8rem;
}

.github-config-bar.hidden {
    display: none;
}
</style>

<script>
// Funciones para manejar la configuración
function connectGitHub() {
    const token = document.getElementById('githubToken').value.trim();
    const repo = document.getElementById('githubRepo').value.trim();
    
    if (!token || !repo) {
        alert('⚠️ Ingresa el token y el repositorio');
        return;
    }
    
    saveGitHubConfig(token, repo);
    updateSyncStatus('busy', 'Conectando...');
    
    // Intentar cargar datos desde GitHub
    loadFromGitHub().then(success => {
        if (success) {
            renderTable();
            populateLocations();
            alert('✅ Conectado a GitHub correctamente');
        } else {
            alert('⚠️ Conectado pero no hay datos en GitHub. Los datos locales se subirán al guardar.');
        }
    });
}

function disconnectGitHub() {
    if (!confirm('¿Desconectar de GitHub? Los datos locales no se perderán.')) {
        return;
    }
    
    localStorage.removeItem(GITHUB_CONFIG_KEY);
    SYNC_ENABLED = false;
    GITHUB_TOKEN = '';
    GITHUB_REPO = '';
    document.getElementById('githubToken').value = '';
    document.getElementById('githubRepo').value = '';
    updateSyncStatus('error', 'Desconectado');
}

function toggleGitHubConfig() {
    const bar = document.getElementById('githubConfigBar');
    bar.classList.toggle('hidden');
}

// Al cargar la página, intentar cargar configuración
document.addEventListener('DOMContentLoaded', () => {
    if (loadGitHubConfig()) {
        document.getElementById('githubToken').value = GITHUB_TOKEN;
        document.getElementById('githubRepo').value = GITHUB_REPO;
        
        // Intentar cargar datos desde GitHub
        loadFromGitHub();
    }
});
</script>
```

### 5. Integrar con eventos existentes

Modificar las funciones que guardan datos para que también sincronicen con GitHub:

```javascript
// En saveExcelToDB()
async function saveExcelToDB() {
    // ... código existente de IndexedDB ...
    
    // Sincronizar con GitHub
    scheduleSync();
}

// En el evento confirmRegBtn
confirmRegBtn.addEventListener('click', async () => {
    // ... código existente ...
    
    globalDataRaw.push(newRow);
    renderTable();
    
    // Guardar en IndexedDB automáticamente
    await saveExcelToDB();
    
    // Sincronizar con GitHub
    scheduleSync();
    
    // ... resto del código ...
});

// En el evento updateBtn
updateBtn.addEventListener('click', async () => {
    // ... código existente ...
    
    // Guardar en IndexedDB automáticamente
    await saveExcelToDB();
    
    // Sincronizar con GitHub
    scheduleSync();
    
    // ... resto del código ...
});
```

---

## Instrucciones de uso

### Para el usuario:

1. **Crear repositorio en GitHub**:
   - Ir a https://github.com/new
   - Nombre: `verificado-data`
   - Privado ✅
   - Create repository

2. **Obtener token**:
   - GitHub → Settings → Developer settings → Personal access tokens
   - Generate new token (classic)
   - Marcar: `repo`
   - Generate token
   - Copiar token (guárdalo en un lugar seguro)

3. **Configurar en la app**:
   - Pegar token en "Token GitHub"
   - Escribir "usuario/verificado-data" en "Repositorio"
   - Click en "🔗 Conectar"

4. **Uso normal**:
   - Los datos se guardan automáticamente cada 2 segundos
   - Puedes usar la app desde múltiples dispositivos
   - Todos verán los mismos datos

---

## Próximos pasos

¿Quieres que implemente esta funcionalidad en tu aplicación Verificado?

1. ✅ Crear archivos JSON iniciales para el repositorio
2. ✅ Modificar app.js con la sincronización
3. ✅ Actualizar index.html con la barra de configuración
4. ✅ Agregar sincronización de imágenes (opcional, más complejo)
5. ✅ Probar todo el flujo
