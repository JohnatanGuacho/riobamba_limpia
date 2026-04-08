// --- CONFIGURACIÓN DE ELEMENTOS ---
const dropArea = document.getElementById('drop-area');
const fileInput = document.getElementById('file-input');
const previewImg = document.getElementById('image-preview');
const previewContainer = document.getElementById('preview-container');
const btnAnalizar = document.getElementById('btn-analizar');
const spinner = document.getElementById('spinner');

// Elementos de Navegación
const tabAnalisis = document.getElementById('tab-analisis');
const tabHistorial = document.getElementById('tab-historial');
const contentAnalisis = document.getElementById('content-analisis');
const contentHistorial = document.getElementById('content-historial');

let base64Image = "";
let map;
let marker;

// --- 1. INICIALIZACIÓN DEL MAPA ---
function initMap() {
    // Coordenadas iniciales (Riobamba)
    const initialCoords = [-1.6709, -78.6471];
    
    map = L.map('map').setView(initialCoords, 13);
    
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '© OpenStreetMap contributors'
    }).addTo(map);

    marker = L.marker(initialCoords).addTo(map)
        .bindPopup('Ubicación del Reporte')
        .openPopup();

    // Fix para renderizado en layouts complejos
    setTimeout(() => map.invalidateSize(), 500);
}

// --- 2. GESTIÓN DE PESTAÑAS (TABS) ---
tabAnalisis.addEventListener('click', () => {
    tabAnalisis.classList.add('tab-active');
    tabHistorial.classList.remove('tab-active');
    tabHistorial.classList.add('text-slate-400');
    contentAnalisis.classList.remove('hidden');
    contentHistorial.classList.add('hidden');
    map.invalidateSize(); // Refrescar mapa al volver a la pestaña
});

tabHistorial.addEventListener('click', () => {
    tabHistorial.classList.add('tab-active');
    tabAnalisis.classList.remove('tab-active');
    tabAnalisis.classList.add('text-slate-400');
    contentHistorial.classList.remove('hidden');
    contentAnalisis.classList.add('hidden');
    cargarHistorial(); // Cargar datos de la BD al abrir historial
});

// --- 3. MANEJO DE ARCHIVOS ---
dropArea.addEventListener('click', () => fileInput.click());

dropArea.addEventListener('dragover', (e) => {
    e.preventDefault();
    dropArea.classList.add('dragover');
});

dropArea.addEventListener('dragleave', () => dropArea.classList.remove('dragover'));

dropArea.addEventListener('drop', (e) => {
    e.preventDefault();
    dropArea.classList.remove('dragover');
    handleFile(e.dataTransfer.files[0]);
});

fileInput.addEventListener('change', (e) => handleFile(e.target.files[0]));

function handleFile(file) {
    if (!file || !file.type.startsWith('image/')) return;
    const reader = new FileReader();
    reader.onload = (e) => {
        base64Image = e.target.result;
        previewImg.src = base64Image;
        previewContainer.classList.remove('hidden');
        btnAnalizar.disabled = false;
    };
    reader.readAsDataURL(file);
}

// --- 4. GEOLOCALIZACIÓN ---
function obtenerUbicacion() {
    return new Promise((resolve, reject) => {
        if (!navigator.geolocation) reject(new Error("No compatible"));
        navigator.geolocation.getCurrentPosition(
            (pos) => resolve({ lat: pos.coords.latitude, lng: pos.coords.longitude }),
            (err) => reject(err),
            { enableHighAccuracy: true, timeout: 10000 }
        );
    });
}

// --- 5. LÓGICA DE ENVÍO Y ANÁLISIS ---
btnAnalizar.addEventListener('click', async () => {
    // 1. Estado visual inicial
    btnAnalizar.disabled = true;
    spinner.classList.remove('hidden');
    
    const dashboard = document.getElementById('results-dashboard');
    const emptyState = document.getElementById('empty-state');
    
    if (dashboard) dashboard.classList.add('hidden');
    if (emptyState) emptyState.classList.remove('hidden');

    try {
        let coords = { lat: -1.6709, lng: -78.6471 }; 
        try {
            coords = await obtenerUbicacion();
            updateMap(coords.lat, coords.lng, "Tu ubicación actual");
        } catch (e) {
            console.warn("Usando ubicación por defecto de Riobamba");
        }

        if (!base64Image) {
            alert("Por favor, selecciona una imagen primero.");
            return;
        }
        const cleanBase64 = base64Image.split(',')[1];

        const response = await fetch('http://localhost:3000/reportes/subir', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                base64: cleanBase64,
                lat: coords.lat,
                lng: coords.lng
            })
        });

        const result = await response.json();

        if (response.ok && result.success) {
            try {
                renderDashboard(result);
                
                const tituloMapa = result.ia_debug?.analisis_estructurado?.titulo || "Residuo detectado";
                updateMap(result.data.latitud, result.data.longitud, tituloMapa);
                
            } catch (renderError) {
                console.error("Error en renderDashboard (revisa los IDs):", renderError);
            }
        } else {
            alert(`Error del Servidor: ${result.message || 'Error desconocido'}`);
        }

    } catch (error) {
        console.error("Fallo crítico:", error);
        
        if (error.name === 'TypeError' && error.message.includes('fetch')) {
            alert("No se pudo conectar con el servidor. ¿Está encendido NestJS?");
        } else if (error instanceof SyntaxError) {
            console.error("El servidor no respondió con un JSON válido.");
        }
    } finally {
        btnAnalizar.disabled = false;
        spinner.classList.add('hidden');
    }
});

// --- 6. RENDERIZADO Y ACTUALIZACIÓN ---
// --- 6. RENDERIZADO Y ACTUALIZACIÓN ---
function updateMap(lat, lng, title) {
    if (!map) return;
    map.setView([lat, lng], 17);
    if (marker) map.removeLayer(marker);
    marker = L.marker([lat, lng]).addTo(map)
        .bindPopup(`<b>${title}</b>`)
        .openPopup();
    
    setTimeout(() => map.invalidateSize(), 400);
}

function renderDashboard(res) {
    const { data, ia_debug } = res;
    // Manejo de errores si la IA no devuelve la estructura esperada
    const ai = ia_debug?.analisis_estructurado || {
        titulo: "Reporte de Residuo",
        analisis: data.descripcion,
        instruccionManejo: "Proceder con precaución.",
        colores: "N/A",
        probabilidadReciclaje: "NO"
    };

    document.getElementById('empty-state').classList.add('hidden');
    const dashboard = document.getElementById('results-dashboard');
    if (dashboard) dashboard.classList.remove('hidden');

    // Mapeo a los elementos del HTML
    document.getElementById('res-tipo').textContent = (data.tipoResiduo || 'N/A').toUpperCase();
    document.getElementById('res-peligro').textContent = (data.nivelPeligro || 'BAJO').toUpperCase();
    document.getElementById('res-prioridad').textContent = data.prioridad || '1';
    document.getElementById('res-reciclable').textContent = ai.probabilidadReciclaje || 'NO';
    document.getElementById('res-titulo').textContent = ai.titulo;
    document.getElementById('res-analisis').textContent = ai.analisis;
    document.getElementById('res-manejo').textContent = ai.instruccionManejo;
    document.getElementById('res-colores').textContent = ai.colores;
    document.getElementById('res-id').textContent = `ID: ${data.id.substring(0, 8)}`;
    
    const debugElem = document.getElementById('res-debug');
    if (debugElem) debugElem.textContent = ia_debug?.vision_cruda || "";
}

function mostrarDetalleReporte(reporte) {
    // 1. Cambiar visualmente a la pestaña de Análisis
    tabAnalisis.click(); 

    // 2. Mostrar la imagen (URL de la BD)
    previewImg.src = reporte.imageUrl;
    previewContainer.classList.remove('hidden');

    // 3. Simular la estructura que espera renderDashboard para reutilizarla
    // Esto es mejor que re-escribir todo el DOM aquí
    const fakeResponse = {
        success: true,
        data: reporte,
        ia_debug: {
            analisis_estructurado: {
                titulo: reporte.tipoResiduo,
                analisis: reporte.descripcion,
                instruccionManejo: "Dato recuperado del historial.",
                colores: "Ver imagen",
                probabilidadReciclaje: "Consultar detalle"
            }
        }
    };
    
    renderDashboard(fakeResponse);
    updateMap(reporte.latitud, reporte.longitud, reporte.tipoResiduo);
}

// --- 7. CARGAR HISTORIAL DESDE BD (Versión Final) ---
async function cargarHistorial() {
    const contenedor = document.getElementById('historial-lista');
    if (!contenedor) return;
    
    contenedor.innerHTML = '<p class="p-10 text-center text-slate-400 animate-pulse">Consultando base de datos...</p>';

    try {
        const response = await fetch('http://localhost:3000/reportes');
        const reportes = await response.json();

        contenedor.innerHTML = "";

        if (!reportes || reportes.length === 0) {
            contenedor.innerHTML = '<p class="p-10 text-center text-slate-400">No hay reportes previos.</p>';
            return;
        }

        // Ordenar por fecha (más reciente primero) y renderizar
        [...reportes].reverse().forEach(rep => {
            const div = document.createElement('div');
            div.className = "p-4 hover:bg-slate-50 transition-all flex justify-between items-center cursor-pointer border-b border-slate-50 history-item";
            
            // ASIGNACIÓN DEL EVENTO: Al hacer clic, cargamos el detalle completo
            div.onclick = () => mostrarDetalleReporte(rep);

            div.innerHTML = `
                <div class="flex items-center gap-4">
                    <div class="w-8 h-8 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center text-[10px] font-black">
                        ${rep.tipoResiduo.charAt(0).toUpperCase()}
                    </div>
                    <div>
                        <p class="text-sm font-bold text-slate-700">${rep.tipoResiduo.toUpperCase()}</p>
                        <p class="text-[10px] text-slate-400">${new Date(rep.createdAt).toLocaleString()}</p>
                    </div>
                </div>
                <span class="text-[9px] font-black px-2 py-1 rounded bg-slate-100 text-slate-500 uppercase border border-slate-200">${rep.nivelPeligro}</span>
            `;
            contenedor.appendChild(div);
        });
    } catch (error) {
        console.error("Error cargando historial:", error);
        contenedor.innerHTML = '<p class="p-10 text-center text-red-400">Error al conectar con el servidor.</p>';
    }
}

// Inicializar al cargar
document.addEventListener('DOMContentLoaded', initMap);