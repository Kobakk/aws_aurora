-- Crear base de datos principal
CREATE DATABASE IF NOT EXISTS aurora_db;
USE aurora_db;

-- Tabla para Producto A: Funnel de conversión diario [cite: 290, 336]
CREATE TABLE IF NOT EXISTS metrics_funnel_daily (
    dt DATE NOT NULL,
    sessions_total INT,
    sessions_event_list INT,
    sessions_event_detail INT,
    sessions_begin_checkout INT,
    sessions_purchase INT,
    conversion_rate DECIMAL(5,2),
    PRIMARY KEY (dt)
);

-- Tabla para Producto B: Ranking de eventos interest vs revenue [cite: 300, 337]
CREATE TABLE IF NOT EXISTS metrics_event_rank (
    dt DATE NOT NULL,
    event_id VARCHAR(50) NOT NULL,
    detail_views INT,
    purchases INT,
    revenue_total DECIMAL(10,2),
    interest_to_purchase_ratio DECIMAL(5,2),
    PRIMARY KEY (dt, event_id)
);

-- Tabla para Producto C: Detección de anomalías [cite: 325, 338]
CREATE TABLE IF NOT EXISTS metrics_anomalies (
    id INT AUTO_INCREMENT PRIMARY KEY,
    dt DATE NOT NULL,
    dimension VARCHAR(100), -- ip, endpoint o event_id [cite: 330]
    requests INT,
    errors INT,
    purchases INT,
    is_anomaly BOOLEAN,
    reason TEXT -- Explicación de la regla estadística [cite: 333]
);