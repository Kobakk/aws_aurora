#!/bin/bash
# Instalar Docker en Amazon Linux 2023
dnf update -y
dnf install -y docker
systemctl start docker
systemctl enable docker
# Dar permisos al usuario ec2-user para que no uses 'sudo' siempre
usermod -aG docker ec2-user

docker pull bitnami/spark:3.5.1