# 🐳 Docker Setup - API Stori

Este documento describe cómo configurar y ejecutar la API Stori usando Docker Compose con MySQL.

## 📋 Prerrequisitos

- Docker
- Docker Compose
- Puerto 8081 disponible (para la API)
- Puerto 3306 disponible (para MySQL)

## 🚀 Inicio Rápido

### 1. Configurar Variables de Entorno

Crea un archivo `.env` en la raíz del proyecto con las siguientes variables:

```bash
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
SMTP_USERNAME=your_email@gmail.com
SMTP_PASSWORD="your_app_password"
FROM_EMAIL=your_email@gmail.com
TO_EMAILS=admin@yourcompany.com,notifications@yourcompany.com

# Report Configuration
REPORT_MODE=production
REPORT_CHANNELS=email
REPORT_SUBJECT="Migration Report API Stori JPS"
```

### 2. Ejecutar con Docker Compose

```bash
# Construir y ejecutar todos los servicios
docker-compose up --build

# Ejecutar en segundo plano
docker-compose up -d --build

# Ver logs
docker-compose logs -f

# Parar servicios
docker-compose down
```

## 🏗️ Arquitectura de Servicios

### Servicios Incluidos

1. **MySQL Database** (`mysql`)
   - Puerto: 3306
   - Base de datos: `api_stori`
   - Usuario: `api_user`
   - Contraseña: `rootpassword`

2. **API Service** (`jps-api-stori`)
   - Puerto: 8081 (mapeado a 8080 interno)
   - Depende de MySQL
   - Health checks configurados

### Volúmenes

- `mysql_data`: Persistencia de datos de MySQL
- `./examples:/app/examples:ro`: Archivos CSV de ejemplo (solo lectura)

## 🔧 Configuración Avanzada

### Cambiar Puerto de la API

```yaml
# En docker-compose.yml
ports:
  - "8082:8080"  # Cambiar 8081 por 8082
```

### Cambiar Puerto de MySQL

```yaml
# En docker-compose.yml
ports:
  - "3307:3306"  # Cambiar 3306 por 3307
```

### Usar Base de Datos Externa

Para usar una base de datos MySQL externa, modifica las variables de entorno:

```bash
DB_TYPE=mysql
DB_HOST=your-external-mysql-host
DB_PORT=3306
DB_NAME=your_database
DB_USER=your_user
DB_PASSWORD=your_password
```

## 🧪 Testing

### Probar la API

```bash
# Health check
curl http://localhost:8081/api/v1/health

# Migrar datos CSV
curl -X POST -F "csv_file=@examples/sample.csv" http://localhost:8081/api/v1/migrate

# Obtener balance de usuario
curl http://localhost:8081/api/v1/users/1001/balance
```

### Conectar a MySQL

```bash
# Conectar desde el host
mysql -h localhost -P 3306 -u api_user -p api_stori

# Conectar desde dentro del contenedor
docker exec -it api-stori-mysql mysql -u api_user -p api_stori
```

## 📊 Monitoreo

### Health Checks

- **MySQL**: Verifica conexión cada 30s
- **API**: Verifica endpoint `/api/v1/health` cada 30s

### Logs

```bash
# Ver logs de todos los servicios
docker-compose logs -f

# Ver logs de un servicio específico
docker-compose logs -f jps-api-stori
docker-compose logs -f mysql
```

## 🗄️ Gestión de Datos

### Backup de Base de Datos

```bash
# Crear backup
docker exec api-stori-mysql mysqldump -u api_user -p api_stori > backup.sql

# Restaurar backup
docker exec -i api-stori-mysql mysql -u api_user -p api_stori < backup.sql
```

### Limpiar Datos

```bash
# Parar servicios y eliminar volúmenes
docker-compose down -v

# Eliminar imágenes
docker-compose down --rmi all
```

## 🚨 Troubleshooting

### Puerto en Uso

```bash
# Verificar puertos en uso
netstat -tulpn | grep :8081
netstat -tulpn | grep :3306

# Cambiar puertos en docker-compose.yml si es necesario
```

### Problemas de Conexión a MySQL

```bash
# Verificar que MySQL esté corriendo
docker-compose ps

# Ver logs de MySQL
docker-compose logs mysql

# Verificar conectividad
docker-compose exec jps-api-stori ping mysql
```

### Problemas de Permisos

```bash
# Verificar permisos de archivos
ls -la scripts/init.sql

# Ajustar permisos si es necesario
chmod 644 scripts/init.sql
```

## 📝 Notas Importantes

1. **Seguridad**: Cambia las contraseñas por defecto en producción
2. **Persistencia**: Los datos de MySQL se persisten en el volumen `mysql_data`
3. **Migraciones**: Las migraciones de base de datos se ejecutan automáticamente al iniciar la API
4. **Red**: Los servicios se comunican a través de la red `api-stori-network`

## 🔄 Actualizaciones

Para actualizar la aplicación:

```bash
# Reconstruir y reiniciar
docker-compose up --build -d

# O solo reiniciar la API
docker-compose restart jps-api-stori
```
