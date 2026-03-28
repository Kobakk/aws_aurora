#!/bin/bash
REGION="us-east-1"

echo "--- 1. Detectando VPC ---"
VPC_ID=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
echo "VPC: $VPC_ID"

echo "--- 2. Creando Security Group ---"
SG_ID=$(aws ec2 create-security-group \
  --group-name "aurora-spark-sg" \
  --description "Spark Cluster" \
  --vpc-id $VPC_ID \
  --query 'GroupId' --output text)

# Guardamos el ID en un archivo para el siguiente script
echo $SG_ID > sg_id.txt
echo "SG ID ($SG_ID) guardado en sg_id.txt"