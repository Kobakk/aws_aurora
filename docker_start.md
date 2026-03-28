## master

```bash
docker run -d --name spark-master \
  --network host \
  -e SPARK_MODE=master \
  bitnami/spark:3.5.1
```
## worker
```bash
docker run -d --name spark-worker \
  --network host \
  -e SPARK_MODE=worker \
  -e SPARK_MASTER_URL=spark://IP_PRIVADA_DEL_MASTER:7077 \
  bitnami/spark:3.5.1
```