#!/bin/bash

# Script de utilidades para Docker - API Stori
# Este script proporciona comandos útiles para gestionar el entorno Docker

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para mostrar ayuda
show_help() {
    echo -e "${BLUE}🐳 Docker Utils - API Stori${NC}"
    echo ""
    echo "Uso: $0 [COMANDO]"
    echo ""
    echo "Comandos disponibles:"
    echo "  start       - Iniciar todos los servicios"
    echo "  stop        - Parar todos los servicios"
    echo "  restart     - Reiniciar todos los servicios"
    echo "  build       - Construir las imágenes"
    echo "  logs        - Ver logs de todos los servicios"
    echo "  logs-api    - Ver logs solo de la API"
    echo "  logs-mysql  - Ver logs solo de MySQL"
    echo "  status      - Ver estado de los servicios"
    echo "  health      - Verificar health checks"
    echo "  shell-api   - Abrir shell en el contenedor de la API"
    echo "  shell-mysql - Abrir shell en el contenedor de MySQL"
    echo "  backup      - Crear backup de la base de datos"
    echo "  restore     - Restaurar backup de la base de datos"
    echo "  clean       - Limpiar contenedores y volúmenes"
    echo "  test        - Ejecutar tests de integración"
    echo "  help        - Mostrar esta ayuda"
    echo ""
}

# Función para verificar si Docker está corriendo
check_docker() {
    if ! docker info > /dev/null 2>&1; then
        echo -e "${RED}❌ Docker no está corriendo. Por favor, inicia Docker primero.${NC}"
        exit 1
    fi
}

# Función para verificar si docker-compose está disponible
check_compose() {
    if ! command -v docker-compose > /dev/null 2>&1; then
        echo -e "${RED}❌ docker-compose no está instalado.${NC}"
        exit 1
    fi
}

# Función para iniciar servicios
start_services() {
    echo -e "${GREEN}🚀 Iniciando servicios...${NC}"
    docker-compose up -d --build
    echo -e "${GREEN}✅ Servicios iniciados correctamente${NC}"
    echo -e "${BLUE}📊 API disponible en: http://localhost:8081${NC}"
    echo -e "${BLUE}🗄️  MySQL disponible en: localhost:3306${NC}"
}

# Función para parar servicios
stop_services() {
    echo -e "${YELLOW}⏹️  Parando servicios...${NC}"
    docker-compose down
    echo -e "${GREEN}✅ Servicios parados correctamente${NC}"
}

# Función para reiniciar servicios
restart_services() {
    echo -e "${YELLOW}🔄 Reiniciando servicios...${NC}"
    docker-compose restart
    echo -e "${GREEN}✅ Servicios reiniciados correctamente${NC}"
}

# Función para construir imágenes
build_images() {
    echo -e "${BLUE}🔨 Construyendo imágenes...${NC}"
    docker-compose build --no-cache
    echo -e "${GREEN}✅ Imágenes construidas correctamente${NC}"
}

# Función para ver logs
show_logs() {
    echo -e "${BLUE}📋 Mostrando logs de todos los servicios...${NC}"
    docker-compose logs -f
}

# Función para ver logs de la API
show_logs_api() {
    echo -e "${BLUE}📋 Mostrando logs de la API...${NC}"
    docker-compose logs -f jps-api-stori
}

# Función para ver logs de MySQL
show_logs_mysql() {
    echo -e "${BLUE}📋 Mostrando logs de MySQL...${NC}"
    docker-compose logs -f mysql
}

# Función para ver estado
show_status() {
    echo -e "${BLUE}📊 Estado de los servicios:${NC}"
    docker-compose ps
}

# Función para verificar health checks
check_health() {
    echo -e "${BLUE}🏥 Verificando health checks...${NC}"
    
    # Verificar MySQL
    echo -e "${YELLOW}🗄️  Verificando MySQL...${NC}"
    if docker-compose exec mysql mysqladmin ping -h localhost -u root -prootpassword > /dev/null 2>&1; then
        echo -e "${GREEN}✅ MySQL está saludable${NC}"
    else
        echo -e "${RED}❌ MySQL no está respondiendo${NC}"
    fi
    
    # Verificar API
    echo -e "${YELLOW}🌐 Verificando API...${NC}"
    if curl -s http://localhost:8081/api/v1/health > /dev/null 2>&1; then
        echo -e "${GREEN}✅ API está saludable${NC}"
    else
        echo -e "${RED}❌ API no está respondiendo${NC}"
    fi
}

# Función para abrir shell en la API
shell_api() {
    echo -e "${BLUE}🐚 Abriendo shell en el contenedor de la API...${NC}"
    docker-compose exec jps-api-stori /bin/bash
}

# Función para abrir shell en MySQL
shell_mysql() {
    echo -e "${BLUE}🐚 Abriendo shell en el contenedor de MySQL...${NC}"
    docker-compose exec mysql mysql -u api_user -p api_stori
}

# Función para crear backup
create_backup() {
    echo -e "${BLUE}💾 Creando backup de la base de datos...${NC}"
    BACKUP_FILE="backup_$(date +%Y%m%d_%H%M%S).sql"
    docker-compose exec mysql mysqldump -u api_user -prootpassword api_stori > "$BACKUP_FILE"
    echo -e "${GREEN}✅ Backup creado: $BACKUP_FILE${NC}"
}

# Función para restaurar backup
restore_backup() {
    if [ -z "$1" ]; then
        echo -e "${RED}❌ Por favor, especifica el archivo de backup${NC}"
        echo "Uso: $0 restore <archivo_backup.sql>"
        exit 1
    fi
    
    if [ ! -f "$1" ]; then
        echo -e "${RED}❌ El archivo de backup no existe: $1${NC}"
        exit 1
    fi
    
    echo -e "${BLUE}🔄 Restaurando backup: $1${NC}"
    docker-compose exec -T mysql mysql -u api_user -prootpassword api_stori < "$1"
    echo -e "${GREEN}✅ Backup restaurado correctamente${NC}"
}

# Función para limpiar
clean_all() {
    echo -e "${YELLOW}🧹 Limpiando contenedores y volúmenes...${NC}"
    docker-compose down -v --rmi all
    echo -e "${GREEN}✅ Limpieza completada${NC}"
}

# Función para ejecutar tests
run_tests() {
    echo -e "${BLUE}🧪 Ejecutando tests de integración...${NC}"
    
    # Verificar que los servicios estén corriendo
    if ! docker-compose ps | grep -q "Up"; then
        echo -e "${YELLOW}⚠️  Los servicios no están corriendo. Iniciando...${NC}"
        start_services
        sleep 10
    fi
    
    # Ejecutar tests
    docker-compose exec jps-api-stori go test ./tests/integration/... -v
    echo -e "${GREEN}✅ Tests completados${NC}"
}

# Función principal
main() {
    check_docker
    check_compose
    
    case "${1:-help}" in
        start)
            start_services
            ;;
        stop)
            stop_services
            ;;
        restart)
            restart_services
            ;;
        build)
            build_images
            ;;
        logs)
            show_logs
            ;;
        logs-api)
            show_logs_api
            ;;
        logs-mysql)
            show_logs_mysql
            ;;
        status)
            show_status
            ;;
        health)
            check_health
            ;;
        shell-api)
            shell_api
            ;;
        shell-mysql)
            shell_mysql
            ;;
        backup)
            create_backup
            ;;
        restore)
            restore_backup "$2"
            ;;
        clean)
            clean_all
            ;;
        test)
            run_tests
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo -e "${RED}❌ Comando desconocido: $1${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# Ejecutar función principal
main "$@"
