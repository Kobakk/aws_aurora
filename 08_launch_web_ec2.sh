#!/bin/bash
SG_ID=$(cat sg_id.txt)
KEY_NAME="vockey" 
REGION="us-east-1"

echo "🔎 Buscando la última AMI de Ubuntu 22.04 LTS..."
AMI_UBUNTU=$(aws ec2 describe-images \
    --region $REGION \
    --owners 099720109477 \
    --filters "Name=name,Values=ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*" \
    --query 'sort_by(Images, &CreationDate)[-1].ImageId' \
    --output text)

echo "🚀 Lanzando Nodo de Visualización (t3.medium)..."

INSTANCE_ID=$(aws ec2 run-instances \
    --region $REGION \
    --image-id $AMI_UBUNTU \
    --count 1 \
    --instance-type t3.medium \
    --key-name $KEY_NAME \
    --security-group-ids $SG_ID \
    --iam-instance-profile Name=LabInstanceProfile \
    --user-data file://setup_web.sh \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=Aurora-Web-Server}]' \
    --query 'Instances[0].InstanceId' \
    --output text)

if [ -z "$INSTANCE_ID" ] || [ "$INSTANCE_ID" == "None" ]; then
    echo "❌ ERROR: Si falla aquí con 'UnauthorizedOperation', es que el Lab NO permite t3.medium."
    exit 1
fi

echo "✅ EC2-6 lanzada: $INSTANCE_ID"
echo $INSTANCE_ID > web_instance_id.txt

sleep 10
PUBLIC_IP=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)

echo "🌐 IP Pública: $PUBLIC_IP"
echo "🔗 URL FastAPI: http://$PUBLIC_IP:8000/docs"