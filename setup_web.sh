#!/bin/bash
set -e

# Dependencias
apt-get update -y
apt-get install -y docker.io git awscli

# Clonar repo
git clone https://github.com/rjalamanac/SBD /opt/aurora

# Crear directorio de logs
mkdir -p /var/log/aurora
mkdir -p /etc/aurora

# Identidad del alumno
echo "STUDENT_ID=tu_id_aqui" > /etc/aurora/aurora.env

# Construir imagen Docker desde el backend
cd /opt/aurora/Tema\ 4/webapp
docker build -t aurora-web ./backend

# Lanzar contenedor (1 solo, sin Compose)
docker run -d \
    --name aurora-web \
    --restart unless-stopped \
    --env-file /etc/aurora/aurora.env \
    -p 80:80 \
    -v /var/log/aurora:/var/log/aurora \
    aurora-web

# Instalar y arrancar CloudWatch Agent
wget -q https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
dpkg -i amazon-cloudwatch-agent.deb

# Configuración del agente (sustituye student_id)
STUDENT_ID=$(grep STUDENT_ID /etc/aurora/aurora.env | cut -d= -f2)
sed "s/__STUDENT_ID__/$STUDENT_ID/g" \
    /opt/aurora/Tema\ 4/cloudwatch/cw_agent_config.template.json \
    > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json

# Arrancar agente
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
    -a fetch-config \
    -m ec2 \
    -s \
    -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json

echo "Setup EC2-6 completado."