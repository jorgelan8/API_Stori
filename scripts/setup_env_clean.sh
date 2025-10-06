#!/bin/bash
# Script simplificado para configurar entorno

set -e

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

ENV_TYPE=$1

if [ -z "$ENV_TYPE" ]; then
    echo -e "${RED}❌ Usage: ./scripts/setup_env_clean.sh [development|testing|production]${NC}"
    echo ""
    echo "Available environments:"
    echo "  development  - Mock database, local development"
    echo "  testing      - MySQL database, for running tests"
    echo "  production   - MySQL database, production deployment"
    exit 1
fi

ENV_FILE=""
case "$ENV_TYPE" in
    development)
        echo -e "${GREEN}🔧 Setting up development environment...${NC}"
        ENV_FILE="env.development"
        ;;
    testing)
        echo -e "${GREEN}🔧 Setting up testing environment...${NC}"
        ENV_FILE="env.testing"
        ;;
    production)
        echo -e "${GREEN}🔧 Setting up production environment...${NC}"
        ENV_FILE="env.production"
        ;;
    *)
        echo -e "${RED}❌ Invalid environment type: $ENV_TYPE${NC}"
        echo -e "${YELLOW}💡 Valid options: development, testing, production${NC}"
        exit 1
        ;;
esac

if [ ! -f "$ENV_FILE" ]; then
    echo -e "${RED}❌ Error: Configuration file '$ENV_FILE' not found${NC}"
    exit 1
fi

# Copiar el archivo de configuración
cp "$ENV_FILE" .env
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Environment '$ENV_TYPE' configured successfully${NC}"
    echo -e "${YELLOW}💡 You can now run:${NC}"
    echo "  ./scripts/run_dev.sh      # For development"
    echo "  ./scripts/run_tests.sh    # For testing"
    echo "  ./scripts/run_prod.sh     # For production"
else
    echo -e "${RED}❌ Error configuring environment${NC}"
    exit 1
fi
