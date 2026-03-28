# Usamos la imagen oficial de Amazon Linux 2023 [cite: 18]
FROM amazonlinux:2023

# Instalamos las herramientas necesarias para Aurora Tickets [cite: 7, 388]
RUN dnf update -y && dnf install -y \
    aws-cli \
    openssh-clients \
    python3-pip \
    tar \
    wget \
    nano \
    shadow-utils \
    && dnf clean all

# Instalamos librerías de Python para los generadores y la web [cite: 135-136, 200]
RUN pip3 install boto3 requests uvicorn fastapi

# Creamos el directorio de trabajo
WORKDIR /aurora-project

# Mensaje de bienvenida al entrar (ahora con RUN)
RUN echo 'echo "🚀 Bienvenido al Búnker de Aurora Tickets"' >> /root/.bashrc && \
    echo 'echo "Recuerda mapear tus credenciales en ~/.aws"' >> /root/.bashrc

CMD ["/bin/bash"]