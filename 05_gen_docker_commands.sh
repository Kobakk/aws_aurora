#!/bin/bash
REGION="us-east-1"
KEY="vockey.pem" 

echo "--- Generando comandos de despliegue Docker ---"

# 1. Obtener datos del MASTER
MASTER_DATA=$(aws ec2 describe-instances --region $REGION --filters "Name=tag:Name,Values=Spark-Master" "Name=instance-state-name,Values=running" --query 'Reservations[*].Instances[*].[PublicIpAddress,PrivateIpAddress]' --output text)
MASTER_PUBLIC=$(echo $MASTER_DATA | awk '{print $1}')
MASTER_PRIVATE=$(echo $MASTER_DATA | awk '{print $2}')

# 2. Obtener datos de los WORKERS
WORKERS_IPS=$(aws ec2 describe-instances --region $REGION --filters "Name=tag:Name,Values=Spark-Worker*" "Name=instance-state-name,Values=running" --query 'Reservations[*].Instances[*].PublicIpAddress' --output text)

echo "========================================================="
echo "💻 PASO 1: CONFIGURAR EL MASTER"
echo "Conexión: ssh -i $KEY ec2-user@$MASTER_PUBLIC" # <--- CAMBIADO A ec2-user
echo "Comando Docker:"
echo "docker run -d --name spark-master --network host -e SPARK_MODE=master bitnami/spark:3.5.1"
echo "🌐 Ver UI: http://$MASTER_PUBLIC:8080"
echo "========================================================="

echo -e "\n🛠️ PASO 2: CONFIGURAR LOS WORKERS"
for W_PUBLIC in $WORKERS_IPS; do
    echo "--- Nodo ($W_PUBLIC) ---"
    echo "ssh -i $KEY ec2-user@$W_PUBLIC"
    echo "docker run -d --name spark-worker --network host -e SPARK_MODE=worker -e SPARK_MASTER_URL=spark://$MASTER_PRIVATE:7077 bitnami/spark:3.5.1"
    echo "---------------------------------------------------------"
done