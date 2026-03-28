#!/bin/bash
SG_ID=$(cat sg_id.txt)
AMI="ami-0c101f26f147fa7fd" # Amazon Linux 2023 en us-east-1
KEY_NAME="vockey"        # El nombre de tu .pem sin la extensión

echo "Lanzando 5 instancias Spark..."
aws ec2 run-instances \
    --image-id $AMI \
    --count 5 \
    --instance-type t2.micro \
    --key-name $KEY_NAME \
    --security-group-ids $SG_ID \
    --user-data file://install_docker.sh \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=Spark-Node}]'

echo "¡Hecho! Revisa tu consola de AWS."