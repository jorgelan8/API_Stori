#!/bin/bash
# Script para ejecutar la aplicación en modo desarrollo

set -e

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Starting development environment...${NC}"

# Verificar que el archivo de configuración existe
if [ ! -f "env.development" ]; then
    echo -e "${YELLOW}❌ Error: env.development not found${NC}"
    echo -e "${YELLOW}💡 Make sure you're in the project root directory${NC}"
    exit 1
fi

# Copiar configuración de desarrollo
echo -e "${YELLOW}📋 Loading development configuration...${NC}"
cp env.development .env

# Mostrar configuración
echo -e "${GREEN}✅ Configuration loaded:${NC}"
echo "  Environment: development"
echo "  Database: $(grep DB_TYPE .env | cut -d'=' -f2)"
echo "  Host: $(grep HOST .env | cut -d'=' -f2)"
echo "  Port: $(grep PORT .env | cut -d'=' -f2)"
echo ""

# Ejecutar la aplicación
echo -e "${BLUE}🏃 Starting application...${NC}"
go run main.go
