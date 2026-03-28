#!/bin/bash
# --- Configuración de Inteligencia (Sus Coordenadas) ---
KEY="vockey.pem"
MASTER_PUBLIC="54.163.32.74"
MASTER_PRIVATE="172.31.28.29"
WORKERS=("100.55.25.144" "13.217.226.213" "98.81.143.0")
SUBMIT="34.204.15.178"
DOCKERFILE_PATH="spark/Dockerfile"

# Verificación de munición
if [ ! -f "$DOCKERFILE_PATH" ]; then
    echo "❌ Error: No encuentro el Dockerfile en $DOCKERFILE_PATH"
    exit 1
fi

# Leemos el Dockerfile una sola vez para distribuirlo
DOCKER_CONTENT=$(cat "$DOCKERFILE_PATH")

# --- Función de Despliegue con Escudo Térmico (Variables Blindadas) ---
deploy_spark() {
    local IP=$1
    local NODE_NAME=$2
    local START_CMD=$3

    echo "---------------------------------------------------------"
    echo "🚢 Desplegando $NODE_NAME en $IP..."
    
    ssh -i "$KEY" -o StrictHostKeyChecking=no ec2-user@"$IP" << SSH_EOF
        # 1. Limpieza de zona de aterrizaje
        sudo docker rm -f aurora-spark spark-master spark-worker spark-submit 2>/dev/null
        
        # 2. Re-construcción del Dockerfile (Usamos comillas en 'EOF' para evitar el 404)
        cat <<'EOF' > Dockerfile
$DOCKER_CONTENT
EOF

        # 3. Construcción de la imagen (Esto asegura que Spark 3.5.1 se instale bien)
        sudo docker build -t aurora-spark .

        # 4. Lanzamiento del contenedor
        sudo $START_CMD
SSH_EOF
}

# --- Ejecución de la Maniobra ---

# 1. Desplegar el Mando Central (MASTER)
deploy_spark "$MASTER_PUBLIC" "Spark-Master" \
"docker run -d --name spark-master --network host aurora-spark /opt/spark/bin/spark-class org.apache.spark.deploy.master.Master"

# 2. Desplegar los Batallones (WORKERS)
for W_IP in "${WORKERS[@]}"; do
    deploy_spark "$W_IP" "Spark-Worker" \
    "docker run -d --name spark-worker --network host aurora-spark /opt/spark/bin/spark-class org.apache.spark.deploy.worker.Worker spark://$MASTER_PRIVATE:7077"
done

# 3. Desplegar el Centro de Operaciones (SUBMIT)
deploy_spark "$SUBMIT" "Spark-Submit" \
"docker run -d --name spark-submit --network host aurora-spark tail -f /dev/null"

echo "========================================================="
echo "✅ ¡INVASIÓN COMPLETADA, MI COMANDANTE!"
echo "🌐 Verifique la UI del Master: http://$MASTER_PUBLIC:8080"
echo "💻 Para lanzar Jobs, entre al Submit: ssh -i $KEY ec2-user@$SUBMIT"
echo "========================================================="