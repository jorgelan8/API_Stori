#!/bin/bash

# Script para validar configuración de variables de entorno
# Este script verifica que todas las variables necesarias estén configuradas correctamente

set -e

# Colores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Función para mostrar ayuda
show_help() {
    echo -e "${BLUE}🔍 Validate Configuration - API Stori${NC}"
    echo ""
    echo "Uso: $0 [OPCIÓN]"
    echo ""
    echo "Opciones:"
    echo "  --all        - Validar toda la configuración"
    echo "  --database   - Validar solo configuración de base de datos"
    echo "  --email      - Validar solo configuración de email"
    echo "  --app        - Validar solo configuración de aplicación"
    echo "  --test       - Validar configuración de testing"
    echo "  --help       - Mostrar esta ayuda"
    echo ""
}

# Función para verificar si una variable está definida
check_variable() {
    local var_name="$1"
    local var_value="${!var_name}"
    
    if [ -z "$var_value" ]; then
        echo -e "${RED}❌ $var_name no está definida${NC}"
        return 1
    else
        echo -e "${GREEN}✅ $var_name: $var_value${NC}"
        return 0
    fi
}

# Función para validar configuración de base de datos
validate_database() {
    echo -e "${BLUE}🗄️  Validando configuración de base de datos...${NC}"
    
    local errors=0
    
    # Variables requeridas
    check_variable "DB_TYPE" || ((errors++))
    check_variable "DB_HOST" || ((errors++))
    check_variable "DB_PORT" || ((errors++))
    check_variable "DB_NAME" || ((errors++))
    check_variable "DB_USER" || ((errors++))
    check_variable "DB_PASSWORD" || ((errors++))
    
    # Variables opcionales con valores por defecto
    if [ -z "$DB_CHARSET" ]; then
        echo -e "${YELLOW}⚠️  DB_CHARSET no definida, usando utf8mb4${NC}"
    else
        echo -e "${GREEN}✅ DB_CHARSET: $DB_CHARSET${NC}"
    fi
    
    if [ -z "$DB_MAX_CONNS" ]; then
        echo -e "${YELLOW}⚠️  DB_MAX_CONNS no definida, usando 10${NC}"
    else
        echo -e "${GREEN}✅ DB_MAX_CONNS: $DB_MAX_CONNS${NC}"
    fi
    
    if [ -z "$DB_MAX_IDLE" ]; then
        echo -e "${YELLOW}⚠️  DB_MAX_IDLE no definida, usando 5${NC}"
    else
        echo -e "${GREEN}✅ DB_MAX_IDLE: $DB_MAX_IDLE${NC}"
    fi
    
    # Validar tipo de base de datos
    if [ "$DB_TYPE" = "mysql" ]; then
        echo -e "${YELLOW}🔍 Verificando conexión a MySQL...${NC}"
        if mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" -e "SELECT 1;" > /dev/null 2>&1; then
            echo -e "${GREEN}✅ Conexión a MySQL exitosa${NC}"
        else
            echo -e "${RED}❌ No se puede conectar a MySQL${NC}"
            ((errors++))
        fi
    elif [ "$DB_TYPE" = "mock" ]; then
        echo -e "${GREEN}✅ Usando Mock Database${NC}"
    else
        echo -e "${RED}❌ Tipo de base de datos no válido: $DB_TYPE${NC}"
        echo -e "${YELLOW}💡 Valores válidos: mock, mysql${NC}"
        ((errors++))
    fi
    
    return $errors
}

# Función para validar configuración de email
validate_email() {
    echo -e "${BLUE}📧 Validando configuración de email...${NC}"
    
    local errors=0
    
    # Variables requeridas
    check_variable "SMTP_HOST" || ((errors++))
    check_variable "SMTP_PORT" || ((errors++))
    check_variable "SMTP_USERNAME" || ((errors++))
    check_variable "SMTP_PASSWORD" || ((errors++))
    check_variable "FROM_EMAIL" || ((errors++))
    check_variable "TO_EMAILS" || ((errors++))
    
    # Validar formato de email
    if [[ "$FROM_EMAIL" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
        echo -e "${GREEN}✅ FROM_EMAIL tiene formato válido${NC}"
    else
        echo -e "${RED}❌ FROM_EMAIL no tiene formato válido: $FROM_EMAIL${NC}"
        ((errors++))
    fi
    
    # Validar puerto SMTP
    if [[ "$SMTP_PORT" =~ ^[0-9]+$ ]] && [ "$SMTP_PORT" -ge 1 ] && [ "$SMTP_PORT" -le 65535 ]; then
        echo -e "${GREEN}✅ SMTP_PORT es válido: $SMTP_PORT${NC}"
    else
        echo -e "${RED}❌ SMTP_PORT no es válido: $SMTP_PORT${NC}"
        ((errors++))
    fi
    
    return $errors
}

# Función para validar configuración de aplicación
validate_app() {
    echo -e "${BLUE}🌐 Validando configuración de aplicación...${NC}"
    
    local errors=0
    
    # Variables requeridas
    check_variable "PORT" || ((errors++))
    check_variable "HOST" || ((errors++))
    
    # Variables opcionales
    if [ -z "$APP_ENV" ]; then
        echo -e "${YELLOW}⚠️  APP_ENV no definida, usando development${NC}"
    else
        echo -e "${GREEN}✅ APP_ENV: $APP_ENV${NC}"
    fi
    
    # Validar puerto
    if [[ "$PORT" =~ ^[0-9]+$ ]] && [ "$PORT" -ge 1 ] && [ "$PORT" -le 65535 ]; then
        echo -e "${GREEN}✅ PORT es válido: $PORT${NC}"
    else
        echo -e "${RED}❌ PORT no es válido: $PORT${NC}"
        ((errors++))
    fi
    
    # Validar host
    if [ "$HOST" = "0.0.0.0" ] || [ "$HOST" = "localhost" ] || [[ "$HOST" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo -e "${GREEN}✅ HOST es válido: $HOST${NC}"
    else
        echo -e "${RED}❌ HOST no es válido: $HOST${NC}"
        ((errors++))
    fi
    
    return $errors
}

# Función para validar configuración de testing
validate_test() {
    echo -e "${BLUE}🧪 Validando configuración de testing...${NC}"
    
    local errors=0
    
    # Variables requeridas
    check_variable "TEST_DB_TYPE" || ((errors++))
    check_variable "TEST_DB_HOST" || ((errors++))
    check_variable "TEST_DB_PORT" || ((errors++))
    check_variable "TEST_DB_NAME" || ((errors++))
    check_variable "TEST_DB_USER" || ((errors++))
    check_variable "TEST_DB_PASSWORD" || ((errors++))
    
    # Validar tipo de base de datos de test
    if [ "$TEST_DB_TYPE" = "mysql" ]; then
        echo -e "${YELLOW}🔍 Verificando conexión a MySQL de test...${NC}"
        if mysql -h "$TEST_DB_HOST" -P "$TEST_DB_PORT" -u "$TEST_DB_USER" -p"$TEST_DB_PASSWORD" -e "SELECT 1;" > /dev/null 2>&1; then
            echo -e "${GREEN}✅ Conexión a MySQL de test exitosa${NC}"
        else
            echo -e "${RED}❌ No se puede conectar a MySQL de test${NC}"
            ((errors++))
        fi
    elif [ "$TEST_DB_TYPE" = "mock" ]; then
        echo -e "${GREEN}✅ Usando Mock Database para tests${NC}"
    else
        echo -e "${RED}❌ Tipo de base de datos de test no válido: $TEST_DB_TYPE${NC}"
        echo -e "${YELLOW}💡 Valores válidos: mock, mysql${NC}"
        ((errors++))
    fi
    
    return $errors
}

# Función para validar toda la configuración
validate_all() {
    echo -e "${BLUE}🔍 Validando toda la configuración...${NC}"
    echo ""
    
    local total_errors=0
    
    # Cargar variables de entorno desde .env si existe
    if [ -f ".env" ]; then
        echo -e "${YELLOW}📄 Cargando variables desde .env...${NC}"
        set -a
        source .env
        set +a
    else
        echo -e "${YELLOW}⚠️  Archivo .env no encontrado, usando variables del sistema${NC}"
    fi
    
    echo ""
    
    # Validar cada sección
    validate_database
    total_errors=$((total_errors + $?))
    echo ""
    
    validate_email
    total_errors=$((total_errors + $?))
    echo ""
    
    validate_app
    total_errors=$((total_errors + $?))
    echo ""
    
    validate_test
    total_errors=$((total_errors + $?))
    echo ""
    
    # Mostrar resumen
    if [ $total_errors -eq 0 ]; then
        echo -e "${GREEN}🎉 ¡Configuración válida!${NC}"
        echo -e "${GREEN}✅ Todas las variables están configuradas correctamente${NC}"
    else
        echo -e "${RED}❌ Configuración inválida${NC}"
        echo -e "${RED}❌ Se encontraron $total_errors errores${NC}"
        echo -e "${YELLOW}💡 Usa './scripts/setup_env.sh help' para configurar el entorno${NC}"
    fi
    
    return $total_errors
}

# Función principal
main() {
    case "${1:---all}" in
        --all)
            validate_all
            ;;
        --database)
            validate_database
            ;;
        --email)
            validate_email
            ;;
        --app)
            validate_app
            ;;
        --test)
            validate_test
            ;;
        --help|-h)
            show_help
            ;;
        *)
            echo -e "${RED}❌ Opción desconocida: $1${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# Ejecutar función principal
main "$@"
