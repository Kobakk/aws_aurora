# Usamos una base de Python oficial, más estable que Bitnami
FROM python:3.11-slim-bookworm

# 1. Instalamos Java (imprescindible para Spark) y herramientas de red
RUN apt-get update && apt-get install -y \
    openjdk-17-jre-headless \
    curl \
    wget \
    && apt-get clean

# 2. Variables de entorno para Spark
ENV SPARK_VERSION=3.5.1
ENV HADOOP_VERSION=3
ENV SPARK_HOME=/opt/spark
ENV PATH=$PATH:$SPARK_HOME/bin:$SPARK_HOME/sbin

# 3. Descargamos Spark oficial desde los servidores de Apache
# Usamos el mirror de archive para asegurar que la versión 3.5.1 siempre esté disponible
RUN wget https://archive.apache.org/dist/spark/spark-${SPARK_VERSION}/spark-${SPARK_VERSION}-bin-hadoop${HADOOP_VERSION}.tgz \
    && tar -xvzf spark-${SPARK_VERSION}-bin-hadoop${HADOOP_VERSION}.tgz \
    && mv spark-${SPARK_VERSION}-bin-hadoop${HADOOP_VERSION} $SPARK_HOME \
    && rm spark-${SPARK_VERSION}-bin-hadoop${HADOOP_VERSION}.tgz

# 4. Instalamos PySpark y librerías clave para Aurora/RDS y AWS S3
RUN pip install --no-cache-dir pyspark==${SPARK_VERSION} boto3 psycopg2-binary

# 5. Directorio de trabajo
WORKDIR $SPARK_HOME

# Exponemos los puertos: 8080 (UI Master), 7077 (Com. Master), 4040 (UI Job), 8081 (UI Worker)
EXPOSE 4040 6066 7077 8080 8081

# Comando por defecto
CMD ["/bin/bash"]