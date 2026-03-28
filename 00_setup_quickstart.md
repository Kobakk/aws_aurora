Este proyecto corre en AWS Academy Learner Lab (Región: us-east-1). Las credenciales son temporales y caducan cada pocas horas.

1. Configurar AWS CLI (Credenciales Temporales)
Cada vez que inicies el Lab, ve al botón "AWS Details" y copia el bloque de texto de "AWS CLI".

En Mac/Linux:
Pega ese bloque en tu archivo de credenciales:

```Bash
nano ~/.aws/credentials 
```

Debe quedar así:

```Ini, TOML
[default]
aws_access_key_id=ASIA...
aws_secret_access_key=p9Eo...
aws_session_token=IQoJ...
```
Nota: No olvides el aws_session_token, sin eso el Lab te dará "Access Denied".

2. Preparar la Llave SSH
Descarga el archivo labsuser.pem desde la consola del Lab.

Muévelo a la raíz de esta carpeta.

Obligatorio: Cambia los permisos para que sea segura, si no SSH fallará:

```Bash
chmod 400 labsuser.pem
```
3. Verificar Conexión
Ejecuta este comando para confirmar que el CLI te reconoce:

```Bash
aws sts get-caller-identity
```
Si ves tu ID de cuenta, estás listo para desplegar los scripts 01, 02 y 03.

4. Estructura de "Aurora Tickets"
- webapp/: Front y Backend (FastAPI).
- generators/: Crea los CSV con errores para Spark.
- simulators/: Genera los +200k eventos de clickstream.
- cloudwatch/: Configuración del agente para logs.

## Checklist de infraestructura

1. Capa de Red (Security Groups)
[ ] Acceso Humano: Puertos 22 (SSH), 8080 (Spark Master UI) y 4040 (Spark Job UI) abiertos a 0.0.0.0/0.

[ ] Acceso Web: Puerto 80 (HTTP) abierto para el público.

[ ] Control Spark: Puerto 7077 abierto internamente para que los Workers se registren en el Master.

[ ] Datos Spark: Rango 7000-7010 abierto internamente para el movimiento de datos entre Workers.

[ ] Base de Datos: Puerto 3306 abierto para que el nodo Submit envíe las métricas al RDS.

2. Almacenamiento y Datos (S3 & RDS)
[ ] Data Lake S3: Bucket s3://aurora-<student_id>-tickets/ creado.

[ ] Capas S3: Carpetas raw/, curated/ y analytics/ creadas dentro del bucket.

[ ] RDS MySQL: Instancia activa (recomendado db.t3.micro).

[ ] Esquema SQL: Las 3 tablas de métricas finales creadas (funnel, rank, anomalies).

3. Cómputo (Las 6 EC2 Obligatorias)
No puedes mezclar roles; cada uno va en su propia "caja":

[ ] EC2-1: Spark Master.

[ ] EC2-2, 3, 4: Tres Spark Workers activos.

[ ] EC2-5: Nodo Submit (donde lanzarás los scripts de Python).

[ ] EC2-6: Servidor Web + FastAPI + CloudWatch Agent.

## Guía de ejecuciñon

Fase 1: El Terreno (S3 y Red)
./01_setup_sg.sh: Crea el grupo de seguridad.
./02_open_ports.sh: Abre los 7 puertos necesarios.
./06_setup_s3.sh: Crea el Data Lake y sube los 3 CSV iniciales a raw/.

Fase 2: Los Obreros (Instancias)
./03_launch_ec2.sh: Lanza las 5 máquinas de Spark (Master, Workers, Submit) usando Docker o User-Data.
./08_launch_web_ec2.sh: Lanza la sexta máquina con Ubuntu para la Web.

Fase 3: Activación
Configurar RDS: Entra a tu MySQL y pega el script 07_setup_rds.sql.

Levantar el Clúster: Usa los comandos de 05_gen_docker_commands.sh para conectar los Workers al Master.

Instalar Web: Sube el código de webapp/ a la EC2-6 y arranca FastAPI.

CloudWatch: Verifica que el agente está enviando logs al Log Group /aurora/<student_id>/clickstream.

Este Job limpia los eventos, elimina duplicados y genera la capa Curated en formato Parquet particionado.

Script Reproducible: ejecutar_job1.sh

Crea este archivo en el nodo Submit para automatizar la ejecución:

```bash
#!/bin/bash
# Lanzamiento optimizado para 3 Workers en t2.micro
spark-submit \
  --master spark://172.31.28.29:7077 \
  --packages org.apache.hadoop:hadoop-aws:3.3.4,com.amazonaws:aws-java-sdk-bundle:1.12.262 \
  --conf spark.hadoop.fs.s3a.impl=org.apache.hadoop.fs.s3a.S3AFileSystem \
  --conf spark.hadoop.fs.s3a.aws.credentials.provider=com.amazonaws.auth.InstanceProfileCredentialsProvider \
  --driver-memory 512M \
  --executor-memory 470M \
  --conf spark.executor.memoryOverhead=100M \
  --executor-cores 1 \
  job1_final.py
```