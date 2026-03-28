#!/bin/bash
SG_ID=$(cat sg_id.txt)
DB_NAME="aurora_db"
DB_USER="aurora_admin"
DB_PASS="Aurora12345" # ¡Pon una contraseña fuerte!

echo "--- 🐘 Creando Base de Datos RDS (PostgreSQL) ---"

aws rds create-db-instance \
    --db-instance-identifier aurora-instance \
    --db-instance-class db.t3.micro \
    --engine postgres \
    --allocated-storage 20 \
    --db-name $DB_NAME \
    --master-username $DB_USER \
    --master-user-password $DB_PASS \
    --vpc-security-group-ids $SG_ID \
    --publicly-accessible \
    --region us-east-1

echo "⏳ La base de datos se está creando. Tardará unos 5-10 minutos."
echo "IMPORTANTE: Guarda tus credenciales: User: $DB_USER | Pass: $DB_PASS"