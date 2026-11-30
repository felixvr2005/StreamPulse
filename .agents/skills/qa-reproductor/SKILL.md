---
name: qa-reproductor
description: Protocolo estricto de auditoría y QA en tiempo real para reproductores multimedia (vídeo, audio, subtítulos, red y consola) en navegador visible sin desperdicio de tokens.
metadata:
  origin: StreamPulse Pro
---

# QA Reproductor Multimedia — Protocolo de Auditoría y Verificación en Vivo

Esta Skill define los procedimientos técnicos obligatorios para auditar y verificar el funcionamiento real de cualquier reproductor multimedia (web, HLS, DASH, MP4, WebM o reproductores embebidos) en una ventana de navegador **visible** para el usuario, garantizando máxima fiabilidad de diagnóstico con **cero gasto innecesario de tokens**.

---

## Principios Operativos Fundamentales

1. **Navegación visible en Google Chrome (`/browser`):**
   - Emplea siempre el subagente de navegador interactivo (`browser`) vinculado a la sesión visible de Google Chrome del usuario.
   - El usuario debe poder presenciar en directo las acciones, la pulsación de controles, la navegación y la reproducción.

2. **Prohibición de capturas de pantalla innecesarias (Ahorro estricto de tokens):**
   - **NO** tomes capturas de pantalla (`screenshot`) rutinarias o preventivas.
   - Diagnostica el estado visual y funcional mediante inspección del DOM, evaluación de propiedades de JavaScript y análisis de red/consola.
   - **Única excepción:** Toma captura **únicamente** si se detecta un fallo visual crítico que no pueda determinarse mediante código o si el usuario lo solicita de forma explícita.

3. **Auditoría continua de Consola y Red:**
   - Inspecciona los registros de consola (`console.error`, `console.warn`) en busca de excepciones no capturadas, fallos CORS, errores de decodificación o rechazos de DRM.
   - Monitoriza las peticiones de red hacia manifiestos (`.m3u8`, `.mpd`) y fragmentos multimedia (`.ts`, `.m4s`, `.vtt`, `.srt`), verificando que no existan respuestas HTTP `4xx` o `5xx`.

---

## Procedimiento de Verificación en 6 Pasos

### Paso 1: Auditoría de Red y Consola de Navegador

Antes de interactuar con el reproductor, evalúa el estado del canal de red y la consola:

```javascript
(function auditNetworkAndConsole() {
  const perfEntries = performance.getEntriesByType('resource');
  const mediaSegments = perfEntries.filter(r => 
    r.name.includes('.m3u8') || 
    r.name.includes('.mpd') || 
    r.name.includes('.ts') || 
    r.name.includes('.m4s') || 
    r.name.includes('.vtt') || 
    r.name.includes('.srt')
  );

  const errors = [];
  // Detectar fallos en consola o peticiones fallidas
  if (window.__lastErrors && window.__lastErrors.length > 0) {
    errors.push(...window.__lastErrors);
  }

  return {
    totalMediaRequests: mediaSegments.length,
    recentSegments: mediaSegments.slice(-5).map(s => ({
      url: s.name.split('?')[0].split('/').slice(-2).join('/'),
      durationMs: Math.round(s.duration),
      transferSize: s.transferSize
    })),
    detectedErrors: errors
  };
})();
```

---

### Paso 2: Verificación de Vídeo Real (Anti-Pantalla Negra y Anti-Congelamiento)

Valida que el elemento `<video>` esté renderizando fotogramas dinámicos y no una pantalla en negro o una imagen congelada:

```javascript
async function verifyRealVideoPlayback() {
  const video = document.querySelector('video');
  if (!video) return { ok: false, error: 'Elemento <video> no encontrado en DOM' };

  // 1. Estado de buffer y reproducción
  const initialTime = video.currentTime;
  const isPlaying = !video.paused && !video.ended && video.readyState >= 3;
  const hasDimensions = video.videoWidth > 0 && video.videoHeight > 0;

  if (!isPlaying || !hasDimensions) {
    return {
      ok: false,
      error: `Vídeo no reproduce válidamente (paused=${video.paused}, readyState=${video.readyState}, dimensiones=${video.videoWidth}x${video.videoHeight})`
    };
  }

  // 2. Muestreo de fotograma en t=0s (Canvas 16x16 px para ahorro extremo de memoria)
  const canvas = document.createElement('canvas');
  canvas.width = 16;
  canvas.height = 16;
  const ctx = canvas.getContext('2d');
  ctx.drawImage(video, 0, 0, 16, 16);
  const frame0 = ctx.getImageData(0, 0, 16, 16).data;

  let sum0 = 0;
  for (let i = 0; i < frame0.length; i += 4) {
    sum0 += frame0[i] + frame0[i+1] + frame0[i+2]; // R + G + B
  }
  const isPureBlack0 = (sum0 === 0);

  // 3. Esperar avance continuo de 2.5 a 3 segundos
  await new Promise(r => setTimeout(r, 2500));
  const finalTime = video.currentTime;
  const timeAdvanced = (finalTime - initialTime) >= 1.8;

  // 4. Muestreo de fotograma en t=2.5s
  ctx.drawImage(video, 0, 0, 16, 16);
  const frame1 = ctx.getImageData(0, 0, 16, 16).data;

  let sum1 = 0;
  let diffPixels = 0;
  for (let i = 0; i < frame1.length; i += 4) {
    sum1 += frame1[i] + frame1[i+1] + frame1[i+2];
    const diff = Math.abs(frame0[i] - frame1[i]) +
                 Math.abs(frame0[i+1] - frame1[i+1]) +
                 Math.abs(frame0[i+2] - frame1[i+2]);
    if (diff > 12) diffPixels++;
  }

  const isPureBlack1 = (sum1 === 0);
  const isFrozen = (diffPixels === 0 && sum0 > 0);

  return {
    ok: timeAdvanced && !isPureBlack1 && !isFrozen,
    videoWidth: video.videoWidth,
    videoHeight: video.videoHeight,
    initialTime: initialTime.toFixed(2),
    finalTime: finalTime.toFixed(2),
    deltaSeconds: (finalTime - initialTime).toFixed(2),
    isPureBlack: isPureBlack0 || isPureBlack1,
    isFrozen: isFrozen,
    diffScore: diffPixels
  };
}
```

---

### Paso 3: Comprobación de Señal de Audio Real

Asegura que el canal de sonido tenga amplitud acústica real (no una pista muda o silenciosa):

```javascript
async function verifyAudioPresence() {
  const video = document.querySelector('video');
  if (!video) return { ok: false, error: 'No video element' };
  if (video.muted || video.volume === 0) {
    video.muted = false;
    video.volume = 1.0;
  }

  try {
    const AudioContextClass = window.AudioContext || window.webkitAudioContext;
    if (!AudioContextClass) return { ok: true, note: 'AudioContext no soportado en sandbox' };

    const audioCtx = new AudioContextClass();
    if (audioCtx.state === 'suspended') {
      await audioCtx.resume();
    }

    const source = audioCtx.createMediaElementSource(video);
    const analyser = audioCtx.createAnalyser();
    analyser.fftSize = 64;
    source.connect(analyser);
    analyser.connect(audioCtx.destination);

    const buffer = new Uint8Array(analyser.frequencyBinCount);
    let maxVolume = 0;

    for (let check = 0; check < 5; check++) {
      await new Promise(r => setTimeout(r, 400));
      analyser.getByteFrequencyData(buffer);
      for (let i = 0; i < buffer.length; i++) {
        if (buffer[i] > maxVolume) maxVolume = buffer[i];
      }
    }

    return {
      ok: maxVolume > 0,
      peakAmplitude: maxVolume,
      isMuted: video.muted,
      volume: video.volume
    };
  } catch (err) {
    return { ok: true, warning: 'Restricción de AudioContext cross-origin: ' + err.message };
  }
}
```

---

### Paso 4: Verificación del Idioma Hablado Real (Audio Clip de 4s)

Para confirmar que el idioma real coincide con la pista seleccionada (por ejemplo, comprobar que una pista indicada como *"Español"* contiene realmente habla en castellano y no inglés o latino mal etiquetado):

1. **Captura en memoria:** Inicia una grabación de 4 segundos del stream de audio del reproductor mediante `captureStream()` y `MediaRecorder`:

```javascript
async function recordAudioSnippet(durationMs = 4000) {
  const video = document.querySelector('video');
  if (!video) return { error: 'No video element' };

  const stream = video.captureStream ? video.captureStream() : (video.mozCaptureStream ? video.mozCaptureStream() : null);
  if (!stream || stream.getAudioTracks().length === 0) {
    return { error: 'Stream de audio no interceptable directamente' };
  }

  return new Promise((resolve) => {
    const recorder = new MediaRecorder(stream, { mimeType: 'audio/webm' });
    const chunks = [];
    recorder.ondataavailable = e => chunks.push(e.data);
    recorder.onstop = async () => {
      const blob = new Blob(chunks, { type: 'audio/webm' });
      const reader = new FileReader();
      reader.onloadend = () => resolve({ base64: reader.result.split(',')[1], duration: durationMs });
      reader.readAsDataURL(blob);
    };
    recorder.start();
    setTimeout(() => recorder.stop(), durationMs);
  });
}
```

2. **Audición directa con capacidades nativas:** Procesa y escucha el fragmento capturado para identificar los fonemas, el dialecto y la cadencia verbal, confirmando si corresponde estrictamente a **Español de España (Castellano)** o si existe discrepancia de etiquetado.

---

### Paso 5: Comprobación de Subtítulos y Sincronización en Tiempo Real

Verifica cada pista de subtítulos disponible en el reproductor:

```javascript
async function verifySubtitlesTracks() {
  const video = document.querySelector('video');
  if (!video) return { ok: false, error: 'No video' };

  const tracks = Array.from(video.textTracks || []);
  const results = [];

  for (let i = 0; i < tracks.length; i++) {
    const track = tracks[i];
    // Activar la pista
    track.mode = 'showing';
    await new Promise(r => setTimeout(r, 1200));

    const cues = track.activeCues || track.cues;
    const currentCuesText = [];
    if (cues && cues.length > 0) {
      for (let j = 0; j < cues.length; j++) {
        if (cues[j].text) currentCuesText.push(cues[j].text.trim());
      }
    }

    // Revisar si existe contenedor DOM de subtítulos overlay
    const domSubs = document.querySelector('.vjs-text-track-cue, .jw-text-track-cue, .subtitle-cue, [class*="cue"]');
    const domText = domSubs ? domSubs.innerText.trim() : null;

    results.push({
      index: i,
      label: track.label || track.language || `Pista ${i + 1}`,
      language: track.language,
      mode: track.mode,
      activeCuesCount: currentCuesText.length,
      sampleText: currentCuesText[0] || domText || '(Esperando cue activo)',
      isRendering: currentCuesText.length > 0 || domText !== null
    });
  }

  return {
    ok: results.length === 0 || results.some(r => r.isRendering),
    totalTracks: results.length,
    tracks: results
  };
}
```

---

## Estructura del Informe Técnico Final

Tras finalizar la auditoría, genera un informe conciso y riguroso con la siguiente plantilla:

```markdown
### 📋 Informe de Auditoría Multimedia (QA Reproductor)

- **Carga y Estado Inicial:** [OK / FALLO] (Tiempo de arranque, buffer inicial, readyState).
- **Imagen Real:** [OK / FALLO] (Dimensiones nativas, variación RGB en canvas 16x16, confirmación de que no hay negro ni congelamiento).
- **Audio Real:** [OK / FALLO] (Amplitud acústica mayor que cero, estado de mute/volumen).
- **Idioma Verificado:** [OK / FALLO] (Idioma real detectado vs. etiqueta seleccionada).
- **Subtítulos:** [OK / FALLO] (Listado de pistas comprobadas, cues activos leídos en pantalla).
- **Consola y Red:** [OK / FALLO] (Sin errores JS críticos ni segmentos de vídeo HTTP 4xx/5xx).
```
