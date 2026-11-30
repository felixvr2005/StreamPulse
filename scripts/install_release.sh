#!/bin/bash
DEVICE="00008150-000528110A3A401C"
APP="build/ios/iphoneos/Runner.app"
BUNDLE="com.felixvr.streampulse"
LOG="scripts/install.log"

echo "============================================================" | tee "$LOG"
echo " [StreamPulse] AUTO-INSTALADOR RELEASE PARA IPHONE" | tee -a "$LOG"
echo " Dispositivo: iPhone de Felix ($DEVICE)" | tee -a "$LOG"
echo " Binario: $APP (48.3MB, Release, Firmado con TY29846M38)" | tee -a "$LOG"
echo " IPA: build/ios/StreamPulse-Release.ipa (16.99 MB)" | tee -a "$LOG"
echo " Esperando a que el iPhone sea conectado por cable o desbloqueado..." | tee -a "$LOG"
echo "============================================================" | tee -a "$LOG"

ATTEMPT=1
MAX_ATTEMPTS=300

while [ $ATTEMPT -le $MAX_ATTEMPTS ]; do
  STATUS_LINE=$(xcrun devicectl list devices 2>/dev/null | grep "$DEVICE" || true)

  # Check specifically for "available" and NOT "unavailable"
  if echo "$STATUS_LINE" | grep -qE "available|connected"; then
    echo "[StreamPulse] ¡iPhone DISPONIBLE! Instalando versión Release..." | tee -a "$LOG"
    OUTPUT=$(xcrun devicectl device install app --device "$DEVICE" "$APP" 2>&1)
    INSTALL_CODE=$?

    if [ $INSTALL_CODE -eq 0 ]; then
      echo "============================================================" | tee -a "$LOG"
      echo " [StreamPulse] ¡VERSIÓN RELEASE INSTALADA CON ÉXITO EN TU IPHONE!" | tee -a "$LOG"
      echo "============================================================" | tee -a "$LOG"
      echo "[StreamPulse] Arrancando aplicación en modo independiente..." | tee -a "$LOG"
      xcrun devicectl device process launch --device "$DEVICE" "$BUNDLE" 2>&1 | tee -a "$LOG"
      echo "[StreamPulse] App lanzada exitosamente en el iPhone." | tee -a "$LOG"
      exit 0
    else
      echo "[StreamPulse] Intento #$ATTEMPT: $OUTPUT" | tee -a "$LOG"
    fi
  else
    if [ $((ATTEMPT % 10)) -eq 0 ]; then
      echo "[StreamPulse] [Intento #$ATTEMPT/$MAX_ATTEMPTS] Esperando conexión del iPhone (conectar cable USB o desbloquear pantalla)..." | tee -a "$LOG"
    fi
  fi

  ATTEMPT=$((ATTEMPT + 1))
  sleep 2
done

echo "[StreamPulse] Timeout alcanzado. Conecta el iPhone por USB o desbloquéalo y vuelve a ejecutar: ./scripts/install_release.sh" | tee -a "$LOG"
exit 1
