#!/bin/bash

# Configuración
REGION="us-east-1"
TAG_NAME="Aurora-Web-Server"

echo "🔍 Buscando la IP pública de la instancia: $TAG_NAME..."

# Obtener la IP usando filtros de nombre y estado 'running'
PUBLIC_IP=$(aws ec2 describe-instances \
    --region $REGION \
    --filters "Name=tag:Name,Values=$TAG_NAME" "Name=instance-state-name,Values=running" \
    --query 'Reservations[*].Instances[*].PublicIpAddress' \
    --output text)

# Verificar si se encontró la IP
if [ -z "$PUBLIC_IP" ] || [ "$PUBLIC_IP" == "None" ]; then
    echo "❌ ERROR: No se encontró ninguna instancia activa con el nombre $TAG_NAME."
    exit 1
fi

# Guardar en el archivo web_ip.txt
echo "$PUBLIC_IP" > web_ip.txt

echo "✅ IP guardada en web_ip.txt: $PUBLIC_IP"
echo "🌐 Puedes ver tu web en: http://$PUBLIC_IP"