#!/bin/bash

# Script para configurar variables de entorno
# Este script ayuda a configurar el entorno para diferentes escenarios

set -e

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Función para mostrar ayuda
show_help() {
    echo -e "${BLUE}🔧 Setup Environment - API Stori${NC}"
    echo ""
    echo "Uso: $0 [ENTORNO]"
    echo ""
    echo "Entornos disponibles:"
    echo "  development  - Desarrollo local con Mock Database"
    echo "  production   - Producción con MySQL Database"
    echo "  testing      - Testing con Mock Database"
    echo "  mysql        - Desarrollo local con MySQL Database"
    echo "  docker       - Configuración para Docker"
    echo "  help         - Mostrar esta ayuda"
    echo ""
}

# Función para configurar entorno de desarrollo
setup_development() {
    echo -e "${GREEN}🔧 Configurando entorno de desarrollo...${NC}"
    
    # Crear archivo .env para desarrollo
    cat > .env << EOF
APP_ENV=development

# Database Configuration - Mock
DB_TYPE=mock
DB_HOST=localhost
DB_PORT=3306
DB_NAME=api_stori
DB_USER=root
DB_PASSWORD=your_password
DB_CHARSET=utf8mb4
DB_MAX_CONNS=10
DB_MAX_IDLE=5

# Test Database Configuration
TEST_DB_TYPE=mock
TEST_DB_HOST=localhost
TEST_DB_PORT=3306
TEST_DB_NAME=api_stori_test
TEST_DB_USER=root
TEST_DB_PASSWORD=your_password

# Email Configuration
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password
FROM_EMAIL=your-email@gmail.com
TO_EMAILS=admin@api-stori.com,notifications@api-stori.com

# Report Configuration
REPORT_CHANNELS=email,log
REPORT_SUBJECT=Migration Report - API Stori (JPS)

# Application Configuration
PORT=8080
HOST=localhost
EOF

    echo -e "${GREEN}✅ Entorno de desarrollo configurado${NC}"
    echo -e "${YELLOW}💡 Edita el archivo .env con tus configuraciones específicas${NC}"
}

# Función para configurar entorno de producción
setup_production() {
    echo -e "${GREEN}🔧 Configurando entorno de producción...${NC}"
    
    # Crear archivo .env para producción
    cat > .env << EOF
APP_ENV=production

# Database Configuration - MySQL
DB_TYPE=mysql
DB_HOST=localhost
DB_PORT=3306
DB_NAME=api_stori
DB_USER=api_user
DB_PASSWORD=your_secure_password
DB_CHARSET=utf8mb4
DB_MAX_CONNS=20
DB_MAX_IDLE=10

# Test Database Configuration
TEST_DB_TYPE=mysql
TEST_DB_HOST=localhost
TEST_DB_PORT=3306
TEST_DB_NAME=api_stori_test
TEST_DB_USER=api_user
TEST_DB_PASSWORD=your_secure_password

# Email Configuration
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password
FROM_EMAIL=your-email@gmail.com
TO_EMAILS=admin@api-stori.com,notifications@api-stori.com

# Report Configuration
REPORT_CHANNELS=email
REPORT_SUBJECT=Migration Report - API Stori (JPS)

# Application Configuration
PORT=8080
HOST=0.0.0.0
EOF

    echo -e "${GREEN}✅ Entorno de producción configurado${NC}"
    echo -e "${YELLOW}⚠️  IMPORTANTE: Cambia las contraseñas por defecto${NC}"
}

# Función para configurar entorno de testing
setup_testing() {
    echo -e "${GREEN}🔧 Configurando entorno de testing...${NC}"
    
    # Crear archivo .env para testing
    cat > .env << EOF
APP_ENV=testing

# Database Configuration - Mock
DB_TYPE=mock
DB_HOST=localhost
DB_PORT=3306
DB_NAME=api_stori_test
DB_USER=test_user
DB_PASSWORD=test_password
DB_CHARSET=utf8mb4
DB_MAX_CONNS=5
DB_MAX_IDLE=2

# Test Database Configuration
TEST_DB_TYPE=mock
TEST_DB_HOST=localhost
TEST_DB_PORT=3306
TEST_DB_NAME=api_stori_test
TEST_DB_USER=test_user
TEST_DB_PASSWORD=test_password

# Email Configuration - Mock
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=test@gmail.com
SMTP_PASSWORD=test_password
FROM_EMAIL=test@gmail.com
TO_EMAILS=test@example.com

# Report Configuration - Mock
REPORT_CHANNELS=log
REPORT_SUBJECT=Test Migration Report - API Stori (JPS)

# Application Configuration
PORT=8080
HOST=localhost
EOF

    echo -e "${GREEN}✅ Entorno de testing configurado${NC}"
}

# Función para configurar entorno con MySQL
setup_mysql() {
    echo -e "${GREEN}🔧 Configurando entorno con MySQL...${NC}"
    
    # Verificar que MySQL esté disponible
    echo -e "${YELLOW}🔍 Verificando MySQL...${NC}"
    if ! command -v mysql > /dev/null 2>&1; then
        echo -e "${RED}❌ MySQL client no está instalado${NC}"
        echo -e "${YELLOW}💡 Instala MySQL client o usa Docker${NC}"
        exit 1
    fi
    
    # Crear archivo .env para MySQL
    cat > .env << EOF
APP_ENV=development

# Database Configuration - MySQL
DB_TYPE=mysql
DB_HOST=localhost
DB_PORT=3306
DB_NAME=api_stori
DB_USER=root
DB_PASSWORD=rootpassword
DB_CHARSET=utf8mb4
DB_MAX_CONNS=10
DB_MAX_IDLE=5

# Test Database Configuration
TEST_DB_TYPE=mysql
TEST_DB_HOST=localhost
TEST_DB_PORT=3306
TEST_DB_NAME=api_stori_test
TEST_DB_USER=root
TEST_DB_PASSWORD=rootpassword

# Email Configuration
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password
FROM_EMAIL=your-email@gmail.com
TO_EMAILS=admin@api-stori.com,notifications@api-stori.com

# Report Configuration
REPORT_CHANNELS=email,log
REPORT_SUBJECT=Migration Report - API Stori (JPS)

# Application Configuration
PORT=8080
HOST=localhost
EOF

    echo -e "${GREEN}✅ Entorno con MySQL configurado${NC}"
    echo -e "${YELLOW}💡 Asegúrate de que MySQL esté corriendo en localhost:3306${NC}"
}

# Función para configurar entorno de Docker
setup_docker() {
    echo -e "${GREEN}🔧 Configurando entorno para Docker...${NC}"
    
    # Crear archivo .env para Docker
    cat > .env << EOF
# Variables de entorno para Docker Compose
# Este archivo se usa para configurar las variables de entorno del contenedor

# Database Configuration
DB_TYPE=mysql
DB_HOST=mysql
DB_PORT=3306
DB_NAME=api_stori
DB_USER=api_user
DB_PASSWORD=rootpassword
DB_CHARSET=utf8mb4
DB_MAX_CONNS=10
DB_MAX_IDLE=5

# Application Configuration
PORT=8080
HOST=0.0.0.0

# Email Configuration
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password
FROM_EMAIL=your-email@gmail.com
TO_EMAILS=admin@api-stori.com,notifications@api-stori.com

# Report Configuration
REPORT_CHANNELS=email
REPORT_SUBJECT=Migration Report - API Stori (JPS)
EOF

    echo -e "${GREEN}✅ Entorno para Docker configurado${NC}"
    echo -e "${YELLOW}💡 Usa 'docker-compose up --build' para iniciar los servicios${NC}"
}

# Función principal
main() {
    case "${1:-help}" in
        development|dev)
            setup_development
            ;;
        production|prod)
            setup_production
            ;;
        testing|test)
            setup_testing
            ;;
        mysql)
            setup_mysql
            ;;
        docker)
            setup_docker
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo -e "${RED}❌ Entorno desconocido: $1${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# Ejecutar función principal
main "$@"
