#!/bin/bash
# Ruta absoluta a tu clave para que funcione desde cualquier subcarpeta
export KEY_PATH="$(pwd)/vockey.pem"

# Asegurar permisos correctos (Requisito de seguridad de AWS)
chmod 400 "$KEY_PATH"

# Otras variables útiles para tu proyecto
export STUDENT_ID="tu_usuario_racima"
export REGION="us-east-1" [cite: 18]

echo "✅ Variables de entorno cargadas. Clave en: $KEY_PATH"