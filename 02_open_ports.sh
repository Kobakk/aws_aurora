#!/bin/bash
SG_ID=$(cat sg_id.txt)
echo "Configurando puertos para el grupo: $SG_ID"

# Puertos Públicos (SSH, UI Master, UI Job)
for port in 22 8080 4040; do
    aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port $port --cidr 0.0.0.0/0
    echo "Puerto $port abierto al mundo"
done

# Puertos Internos (Control y Datos)
aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 7077 --source-group $SG_ID
aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 7000-7010 --source-group $SG_ID

echo "Puertos internos configurados."