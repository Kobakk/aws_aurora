#!/bin/bash
# Recuperar el ID del Security Group
SG_ID=$(cat sg_id.txt)
REGION="us-east-1"

echo "🛡️ Configurando Security Group para Aurora-Web-Server: $SG_ID"

# 1. Puertos Públicos (Acceso desde cualquier IP)
# 22: SSH para administración
# 80: HTTP Obligatorio para la web [cite: 133]
# 8000: FastAPI Docs / Desarrollo
for port in 22 80 8000; do
    aws ec2 authorize-security-group-ingress \
        --region $REGION \
        --group-id $SG_ID \
        --protocol tcp \
        --port $port \
        --cidr 0.0.0.0/0
    echo "✅ Puerto $port abierto al mundo (Ingreso)"
done

# 2. Puertos de Salida (Opcional/Verificación)
# El CloudWatch Agent necesita salida HTTPS (443) para enviar logs. 
# Por defecto, los SG de AWS permiten toda la salida, pero lo recordamos aquí.
echo "ℹ️ Nota: Asegúrate de que el SG permite salida al puerto 443 para CloudWatch."

echo "🚀 Configuración de red para el Nodo de Visualización completada."