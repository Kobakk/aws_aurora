#!/bin/bash
# Pon tu usuario real (ej: "svelez")
STUDENT_ID="svelez" 
BUCKET_NAME="aurora-${STUDENT_ID}-tickets-$(date +%s)" # Añadimos un timestamp para que el nombre sea único
REGION="us-east-1"

echo "--- 🪣 Creando Data Lake en S3: $BUCKET_NAME ---"

# 1. Crear el Bucket
aws s3 mb s3://$BUCKET_NAME --region $REGION

# 2. Guardar el nombre del bucket para los scripts de Python
echo $BUCKET_NAME > /aurora-project/bucket_name.txt

# 3. Crear estructura RAW, CURATED, ANALYTICS
for folder in raw curated analytics; do
    aws s3api put-object --bucket $BUCKET_NAME --key aurora/${STUDENT_ID}/${folder}/
done

echo "--- 📤 Subiendo datasets iniciales a RAW ---"
# Usamos --quiet para no llenar la pantalla de basura
aws s3 cp events.csv s3://$BUCKET_NAME/aurora/${STUDENT_ID}/raw/
aws s3 cp campaigns.csv s3://$BUCKET_NAME/aurora/${STUDENT_ID}/raw/
aws s3 cp transactions.csv s3://$BUCKET_NAME/aurora/${STUDENT_ID}/raw/

echo "✅ Estructura de S3 lista. Bucket: $BUCKET_NAME"