#!/bin/bash

# Script para ejecutar tests con MySQL Database
# Este script configura las variables de entorno para usar MySQL Database en los tests
# Requiere que MySQL esté corriendo y accesible

set -e

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}🧪 Ejecutando tests con MySQL Database...${NC}"

# Configurar variables de entorno para MySQL Database
export TEST_DB_TYPE=mysql
export TEST_DB_HOST=localhost
export TEST_DB_PORT=3306
export TEST_DB_NAME=api_stori_test
export TEST_DB_USER=root
export TEST_DB_PASSWORD=rootpassword

# Verificar que MySQL esté disponible
echo -e "${YELLOW}🔍 Verificando conexión a MySQL...${NC}"
if ! mysql -h "$TEST_DB_HOST" -P "$TEST_DB_PORT" -u "$TEST_DB_USER" -p"$TEST_DB_PASSWORD" -e "SELECT 1;" > /dev/null 2>&1; then
    echo -e "${RED}❌ No se puede conectar a MySQL${NC}"
    echo -e "${YELLOW}💡 Asegúrate de que MySQL esté corriendo y accesible${NC}"
    echo -e "${YELLOW}💡 Puedes usar Docker: docker-compose up mysql${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Conexión a MySQL verificada${NC}"

# Crear base de datos de test si no existe
echo -e "${YELLOW}🗄️  Preparando base de datos de test...${NC}"
mysql -h "$TEST_DB_HOST" -P "$TEST_DB_PORT" -u "$TEST_DB_USER" -p"$TEST_DB_PASSWORD" -e "CREATE DATABASE IF NOT EXISTS $TEST_DB_NAME;" > /dev/null 2>&1

# Mostrar configuración
echo -e "${GREEN}📋 Configuración de Test:${NC}"
echo "  DB_TYPE: $TEST_DB_TYPE"
echo "  DB_HOST: $TEST_DB_HOST"
echo "  DB_PORT: $TEST_DB_PORT"
echo "  DB_NAME: $TEST_DB_NAME"
echo "  DB_USER: $TEST_DB_USER"
echo ""

# Ejecutar tests
echo -e "${BLUE}🚀 Ejecutando tests...${NC}"
go test -v ./tests/...

echo -e "${GREEN}✅ Tests completados con MySQL Database${NC}"

# Limpiar base de datos de test (opcional)
read -p "¿Deseas limpiar la base de datos de test? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}🧹 Limpiando base de datos de test...${NC}"
    mysql -h "$TEST_DB_HOST" -P "$TEST_DB_PORT" -u "$TEST_DB_USER" -p"$TEST_DB_PASSWORD" -e "DROP DATABASE IF EXISTS $TEST_DB_NAME;" > /dev/null 2>&1
    echo -e "${GREEN}✅ Base de datos de test limpiada${NC}"
fi
