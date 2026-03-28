#!/bin/bash
REGION="us-east-1"

# 1. DETECTAR EL MASTER (EL JEFE)
echo -e "\n🔹 MASTER (Para UI 8080 y Conexión 7077):"
aws ec2 describe-instances \
    --region $REGION \
    --filters "Name=tag:Name,Values=Spark-Master" "Name=instance-state-name,Values=running" \
    --query 'Reservations[*].Instances[*].{ID:InstanceId, PublicIP:PublicIpAddress, PrivateIP:PrivateIpAddress}' \
    --output table

echo $MASTER_PRIVATE_IP > /aurora-project/master_ip.txt
echo "✅ IP Privada del Master guardada: $(cat /aurora-project/master_ip.txt)"

# 2. DETECTAR LOS WORKERS (LOS OBREROS)
echo -e "\n🔹 WORKERS:"
aws ec2 describe-instances \
    --region $REGION \
    --filters "Name=tag:Name,Values=Spark-Worker-*" "Name=instance-state-name,Values=running" \
    --query 'Reservations[*].Instances[*].{Name:Tags[?Key==`Name`]|[0].Value, PublicIP:PublicIpAddress, PrivateIP:PrivateIpAddress}' \
    --output table

# 3. DETECTAR EL NODO SUBMIT (EL LANZADOR)
echo -e "\n🔹 SUBMIT NODE:"
aws ec2 describe-instances \
    --region $REGION \
    --filters "Name=tag:Name,Values=Spark-Submit" "Name=instance-state-name,Values=running" \
    --query 'Reservations[*].Instances[*].{ID:InstanceId, PublicIP:PublicIpAddress, PrivateIP:PrivateIpAddress}' \
    --output table
