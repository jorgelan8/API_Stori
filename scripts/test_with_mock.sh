#!/bin/bash

# Script para ejecutar tests con Mock Database
# Este script configura las variables de entorno para usar Mock Database en los tests

set -e

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🧪 Ejecutando tests con Mock Database...${NC}"

# Configurar variables de entorno para Mock Database
export TEST_DB_TYPE=mock
export TEST_DB_HOST=localhost
export TEST_DB_PORT=3306
export TEST_DB_NAME=api_stori_test
export TEST_DB_USER=test_user
export TEST_DB_PASSWORD=test_password

# Mostrar configuración
echo -e "${GREEN}📋 Configuración de Test:${NC}"
echo "  DB_TYPE: $TEST_DB_TYPE"
echo "  DB_HOST: $TEST_DB_HOST"
echo "  DB_PORT: $TEST_DB_PORT"
echo "  DB_NAME: $TEST_DB_NAME"
echo ""

# Ejecutar tests
echo -e "${BLUE}🚀 Ejecutando tests...${NC}"
go test -v ./tests/...

echo -e "${GREEN}✅ Tests completados con Mock Database${NC}"
