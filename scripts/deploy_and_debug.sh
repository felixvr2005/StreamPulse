#!/bin/bash
DEVICE="00008150-000528110A3A401C"
APP="build/ios/iphoneos/Runner.app"
BUNDLE="com.felixvr.streampulse"

echo "============================================================"
echo " [StreamPulse] MONITOR CONTINUO DE DESPLIEGUE Y DEBUG EN VIVO"
echo " Dispositivo: iPhone de Felix ($DEVICE)"
echo " Bundle ID: $BUNDLE"
echo "============================================================"

ATTEMPT=1
while true; do
  STATUS_LINE=$(xcrun devicectl list devices | grep "$DEVICE")
  STATE=$(echo "$STATUS_LINE" | awk '{print $4}')

  if echo "$STATUS_LINE" | grep -q "available"; then
    echo "[StreamPulse] [Paso #$ATTEMPT] Dispositivo en estado DISPONIBLE. Transfiriendo versión arreglada..."
    OUTPUT=$(xcrun devicectl device install app --device "$DEVICE" "$APP" 2>&1)
    INSTALL_CODE=$?

    if [ $INSTALL_CODE -eq 0 ]; then
      echo "============================================================"
      echo " [StreamPulse] ¡INSTALACIÓN COMPLETADA EXITOSAMENTE EN IPHONE!"
      echo "============================================================"
      echo "[StreamPulse] Arrancando aplicación con puente de consola activa..."
      xcrun devicectl device process launch --device "$DEVICE" --terminate-existing --console "$BUNDLE"
      EXIT_CODE=$?
      echo "[StreamPulse] Proceso finalizado con código $EXIT_CODE."
      exit $EXIT_CODE
    else
      echo "[StreamPulse] [Paso #$ATTEMPT] Esperando canal seguro: $OUTPUT"
    fi
  else
    echo "[StreamPulse] [Paso #$ATTEMPT] Estado del iPhone: $STATE (esperando enlace local/cable)..."
  fi

  ATTEMPT=$((ATTEMPT + 1))
  sleep 2
done
