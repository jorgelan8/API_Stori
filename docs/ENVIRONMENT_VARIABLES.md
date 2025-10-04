# 🔧 Variables de Entorno - API Stori

Este documento describe todas las variables de entorno disponibles para configurar la API Stori.

## 📋 Variables de Base de Datos

### Configuración Principal

| **Variable** | **Descripción** | **Valores** | **Por Defecto** |
|--------------|-----------------|-------------|------------------|
| `DB_TYPE` | Tipo de base de datos | `mock`, `mysql` | `mock` |
| `DB_HOST` | Host de la base de datos | IP o hostname | `localhost` |
| `DB_PORT` | Puerto de la base de datos | Número de puerto | `3306` |
| `DB_NAME` | Nombre de la base de datos | String | `api_stori` |
| `DB_USER` | Usuario de la base de datos | String | `root` |
| `DB_PASSWORD` | Contraseña de la base de datos | String | - |
| `DB_CHARSET` | Charset de la base de datos | String | `utf8mb4` |
| `DB_MAX_CONNS` | Máximo de conexiones | Número | `10` |
| `DB_MAX_IDLE` | Máximo de conexiones inactivas | Número | `5` |

### Configuración de Testing

| **Variable** | **Descripción** | **Valores** | **Por Defecto** |
|--------------|-----------------|-------------|------------------|
| `TEST_DB_TYPE` | Tipo de BD para tests | `mock`, `mysql` | `mock` |
| `TEST_DB_HOST` | Host de BD para tests | IP o hostname | `localhost` |
| `TEST_DB_PORT` | Puerto de BD para tests | Número de puerto | `3306` |
| `TEST_DB_NAME` | Nombre de BD para tests | String | `api_stori_test` |
| `TEST_DB_USER` | Usuario de BD para tests | String | `root` |
| `TEST_DB_PASSWORD` | Contraseña de BD para tests | String | - |

## 📧 Variables de Email

| **Variable** | **Descripción** | **Ejemplo** |
|--------------|-----------------|-------------|
| `SMTP_HOST` | Servidor SMTP | `smtp.gmail.com` |
| `SMTP_PORT` | Puerto SMTP | `587` |
| `SMTP_USERNAME` | Usuario SMTP | `tu-email@gmail.com` |
| `SMTP_PASSWORD` | Contraseña SMTP | `tu-app-password` |
| `FROM_EMAIL` | Email remitente | `tu-email@gmail.com` |
| `TO_EMAILS` | Emails destinatarios | `admin@empresa.com,notifications@empresa.com` |

## 📊 Variables de Reportes

| **Variable** | **Descripción** | **Valores** | **Por Defecto** |
|--------------|-----------------|-------------|------------------|
| `REPORT_CHANNELS` | Canales de reporte | `email`, `log`, `email,log` | `email,log` |
| `REPORT_SUBJECT` | Asunto del reporte | String | `Migration Report - API Stori (JPS)` |

## 🌐 Variables de Aplicación

| **Variable** | **Descripción** | **Valores** | **Por Defecto** |
|--------------|-----------------|-------------|------------------|
| `APP_ENV` | Entorno de la aplicación | `development`, `production`, `testing` | `development` |
| `PORT` | Puerto de la aplicación | Número de puerto | `8080` |
| `HOST` | Host de la aplicación | IP o hostname | `localhost` |

## 🚀 Configuraciones por Entorno

### Desarrollo Local (Mock Database)

```bash
# Base de datos en memoria (Mock)
DB_TYPE=mock
DB_HOST=localhost
DB_PORT=3306
DB_NAME=api_stori
DB_USER=root
DB_PASSWORD=your_password

# Testing con Mock
TEST_DB_TYPE=mock
TEST_DB_HOST=localhost
TEST_DB_PORT=3306
TEST_DB_NAME=api_stori_test
TEST_DB_USER=root
TEST_DB_PASSWORD=your_password

# Aplicación
APP_ENV=development
PORT=8080
HOST=localhost
```

### Desarrollo Local (MySQL Database)

```bash
# Base de datos MySQL
DB_TYPE=mysql
DB_HOST=localhost
DB_PORT=3306
DB_NAME=api_stori
DB_USER=root
DB_PASSWORD=rootpassword

# Testing con MySQL
TEST_DB_TYPE=mysql
TEST_DB_HOST=localhost
TEST_DB_PORT=3306
TEST_DB_NAME=api_stori_test
TEST_DB_USER=root
TEST_DB_PASSWORD=rootpassword

# Aplicación
APP_ENV=development
PORT=8080
HOST=localhost
```

### Producción

```bash
# Base de datos MySQL
DB_TYPE=mysql
DB_HOST=your-mysql-host
DB_PORT=3306
DB_NAME=api_stori_prod
DB_USER=api_user
DB_PASSWORD=your_secure_password

# Testing con MySQL
TEST_DB_TYPE=mysql
TEST_DB_HOST=your-mysql-host
DB_PORT=3306
TEST_DB_NAME=api_stori_test
TEST_DB_USER=api_user
TEST_DB_PASSWORD=your_secure_password

# Aplicación
APP_ENV=production
PORT=8080
HOST=0.0.0.0
```

### Docker

```bash
# Base de datos MySQL (contenedor)
DB_TYPE=mysql
DB_HOST=mysql
DB_PORT=3306
DB_NAME=api_stori
DB_USER=api_user
DB_PASSWORD=rootpassword

# Aplicación
APP_ENV=production
PORT=8080
HOST=0.0.0.0
```

## 🧪 Scripts de Configuración

### Configuración Automática

```bash
# Configurar entorno de desarrollo
./scripts/setup_env.sh development

# Configurar entorno de producción
./scripts/setup_env.sh production

# Configurar entorno de testing
./scripts/setup_env.sh testing

# Configurar entorno con MySQL
./scripts/setup_env.sh mysql

# Configurar entorno para Docker
./scripts/setup_env.sh docker
```

### Testing

```bash
# Ejecutar tests con Mock Database
./scripts/test_with_mock.sh

# Ejecutar tests con MySQL Database
./scripts/test_with_mysql.sh
```

## 🔒 Consideraciones de Seguridad

### Variables Sensibles

Las siguientes variables contienen información sensible y deben protegerse:

- `DB_PASSWORD`
- `TEST_DB_PASSWORD`
- `SMTP_PASSWORD`

### Recomendaciones

1. **Nunca** commitees archivos `.env` al repositorio
2. Usa **contraseñas fuertes** en producción
3. **Rota** las contraseñas regularmente
4. Usa **variables de entorno** del sistema en producción
5. Considera usar **secretos** en contenedores

### Ejemplo de .gitignore

```gitignore
# Variables de entorno
.env
.env.local
.env.production
.env.testing

# Archivos de configuración sensibles
config/secrets.yml
config/database.yml
```

## 🐳 Docker y Variables de Entorno

### Docker Compose

```yaml
# docker-compose.yml
services:
  api:
    environment:
      - DB_TYPE=mysql
      - DB_HOST=mysql
      - DB_PASSWORD=${DB_PASSWORD}
```

### Dockerfile

```dockerfile
# Dockerfile
ARG DB_TYPE=mock
ENV DB_TYPE=${DB_TYPE}
```

## 🔧 Troubleshooting

### Problemas Comunes

1. **Error de conexión a MySQL**
   ```bash
   # Verificar que MySQL esté corriendo
   mysql -h localhost -P 3306 -u root -p
   ```

2. **Variables no cargadas**
   ```bash
   # Verificar que el archivo .env existe
   ls -la .env
   
   # Verificar que las variables estén definidas
   env | grep DB_
   ```

3. **Tests fallando**
   ```bash
   # Verificar configuración de test
   echo $TEST_DB_TYPE
   
   # Ejecutar tests con verbose
   go test -v ./tests/...
   ```

### Comandos de Diagnóstico

```bash
# Verificar configuración cargada
go run cmd/api/main.go --config-check

# Verificar conexión a base de datos
go run cmd/api/main.go --db-check

# Verificar variables de entorno
env | grep -E "(DB_|TEST_|SMTP_)"
```

## 📚 Referencias

- [Documentación Docker](DOCKER.md)
- [Guía de Testing](tests/README.md)
- [Configuración de Base de Datos](docs/plans/2025-09-26_database_abstraction_plan.md)
