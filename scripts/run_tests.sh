#!/bin/bash
# Script para ejecutar tests con configuración específica

set -e

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}🧪 Running tests...${NC}"

# Verificar que el archivo de configuración existe
if [ ! -f "env.testing" ]; then
    echo -e "${RED}❌ Error: env.testing not found${NC}"
    echo -e "${YELLOW}💡 Make sure you're in the project root directory${NC}"
    exit 1
fi

# Copiar configuración de testing
echo -e "${YELLOW}📋 Loading testing configuration...${NC}"
cp env.testing .env

# Mostrar configuración
echo -e "${GREEN}✅ Test configuration loaded:${NC}"
echo "  Environment: testing"
echo "  Database: $(grep DB_TYPE .env | cut -d'=' -f2)"
echo "  DB Name: $(grep DB_NAME .env | cut -d'=' -f2)"
echo "  DB Host: $(grep DB_HOST .env | cut -d'=' -f2)"
echo ""

# Si es MySQL, verificar conexión
if grep -q "DB_TYPE=mysql" .env; then
    echo -e "${YELLOW}🔍 Verifying MySQL connection...${NC}"
    DB_HOST=$(grep DB_HOST .env | cut -d'=' -f2)
    DB_PORT=$(grep DB_PORT .env | cut -d'=' -f2)
    DB_USER=$(grep DB_USER .env | cut -d'=' -f2)
    DB_PASSWORD=$(grep DB_PASSWORD .env | cut -d'=' -f2)
    
    if ! mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" -e "SELECT 1;" > /dev/null 2>&1; then
        echo -e "${RED}❌ Cannot connect to MySQL${NC}"
        echo -e "${YELLOW}💡 Make sure MySQL is running: docker-compose up -d mysql${NC}"
        exit 1
    fi
    
    # Crear base de datos de test si no existe
    DB_NAME=$(grep DB_NAME .env | cut -d'=' -f2)
    echo -e "${YELLOW}🗄️  Preparing test database...${NC}"
    mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" -e "CREATE DATABASE IF NOT EXISTS $DB_NAME;" > /dev/null 2>&1
    echo -e "${GREEN}✅ Test database ready${NC}"
fi

# Ejecutar tests
echo -e "${BLUE}🚀 Running tests...${NC}"
go test -v ./...

echo -e "${GREEN}✅ Tests completed successfully${NC}"
