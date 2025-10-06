#!/bin/bash
# Script para ejecutar la aplicación en modo producción

set -e

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}🏭 Starting production environment...${NC}"

# Verificar que el archivo de configuración existe
if [ ! -f "env.production" ]; then
    echo -e "${RED}❌ Error: env.production not found${NC}"
    echo -e "${YELLOW}💡 Make sure you're in the project root directory${NC}"
    exit 1
fi

# Copiar configuración de producción
echo -e "${YELLOW}📋 Loading production configuration...${NC}"
cp env.production .env

# Mostrar configuración
echo -e "${GREEN}✅ Production configuration loaded:${NC}"
echo "  Environment: production"
echo "  Database: $(grep DB_TYPE .env | cut -d'=' -f2)"
echo "  Host: $(grep HOST .env | cut -d'=' -f2)"
echo "  Port: $(grep PORT .env | cut -d'=' -f2)"
echo ""

# Verificar conexión a MySQL en producción
if grep -q "DB_TYPE=mysql" .env; then
    echo -e "${YELLOW}🔍 Verifying MySQL connection...${NC}"
    DB_HOST=$(grep DB_HOST .env | cut -d'=' -f2)
    DB_PORT=$(grep DB_PORT .env | cut -d'=' -f2)
    DB_USER=$(grep DB_USER .env | cut -d'=' -f2)
    DB_PASSWORD=$(grep DB_PASSWORD .env | cut -d'=' -f2)
    
    if ! mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" -e "SELECT 1;" > /dev/null 2>&1; then
        echo -e "${RED}❌ Cannot connect to MySQL${NC}"
        echo -e "${YELLOW}💡 Make sure MySQL is running and accessible${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ MySQL connection verified${NC}"
fi

# Ejecutar la aplicación
echo -e "${BLUE}🏃 Starting production application...${NC}"
go run main.go
