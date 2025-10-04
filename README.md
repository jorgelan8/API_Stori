# API Stori - Migration & Balance Service

API RESTful en Go para migración de transacciones y consulta de balance de usuarios.


## 🚀 Características

- **Migración de transacciones** desde archivos CSV
- **Consulta de balance** de usuarios con filtros de fecha
- **Reportes automáticos** por email después de la migración
- **Documentación OpenAPI** completa (Swagger UI)
- **Suite de pruebas** completa (unitarias, integración, carga, rendimiento)
- **Configuración flexible** mediante variables de entorno
- **Docker** para despliegue y desarrollo
- **Base de datos flexible** (Mock o MySQL)
- **Arquitectura SOLID** con interfaces y factory patterns
- **Scripts de utilidad** para gestión de Docker


## 📋 Endpoints de la API

### Health Check
- `GET /api/v1/health` - Estado de salud de la API

### Migración
- `POST /api/v1/migrate` - Subir y procesar archivo CSV de transacciones

### Balance
- `GET /api/v1/users/{user_id}/balance` - Obtener balance de usuario
  - Query params: `from_date`, `to_date` (opcionales)

### Documentación
- `GET /api/v1/docs` - Swagger UI interactivo
- `GET /api/v1/swagger.yaml` - Especificación OpenAPI en YAML
- `GET /api/v1/swagger.json` - Especificación OpenAPI en JSON

##### [Ver Historial de cambios](CHANGELOG.md)

## 🛠️ Instalación y Uso

### Prerrequisitos
- Go 1.21+ (Descargalo [aqui][UrlGo])
- Docker (opcional) (Solo si se quiere probar localmente) (Descargalo [aquí][UrlDocker])

### Instalación local (Comandos para MacOS)
#### Abre una terminal y ejecuta los siguientes comandos

- Clonar el repositorio
```bash
git clone https://github.com/jorgelan8/API_Stori.git
```

- Instalar dependencias
```bash
# Cambiar al directorio del repositorio clonado por default el directorio es API_Stori
cd API_Stori 

go mod tidy
```

- Configurar variables de entorno
```bash
# Debe crearse el archivo .env a partir del template env.example
#   Indispensable si se quiere comprobar que se envia el email con el Summary Report en el endpoint /migrate
cp env.example .env

# Editar .env con tus configuraciones, usa nano o tu editor favorito
nano .env
```

- Ejecutar el API (server)
```bash
go run cmd/api/main.go
```
*** Ahora ya puedes hacer request a la API ***

### 🧪 Testing API endpoints local
#### El server local esta configurado para usar el puerto 8080
##### Abrir una terminal y ejecutar los siguientes comandos

- Probar health endpoint
```bash
curl -s http://localhost:8080/api/v1/health
```

- Probar root endpoint...
```bash
curl -s http://localhost:8080/
```
- Probar migrate endpoint con archivo CSV ([Ver Doc][EPmigrate])
```bash
# Asegurate de colocar la ruta correcta del archivo a cargar
# el repositoro del API contiene un archivo de ejemplo para el exito de estas pruebas

curl -X POST http://localhost:8080/api/v1/migrate -F "csv_file=@examples/sample_transactions.csv"

# Puede crear un nuevo archivo, debe asegurarse que el formato del archivo sea el correcto
```

- Probar balance endpoint ([Ver Doc][EPBalance]), primero debió haber cargado un archivo en el endpoint migrate
```bash
curl -s "http://localhost:8080/api/v1/users/1001/balance"

# Si carga un archivo diferente al del ejemplo, debe ajustar el "1001" al user_id que quiere probar
```

### Usar el API con Docker (Comandos para MacOS)
#### (requiere estar instalado Docker) (Descargalo [aquí][UrlDocker]) 

##### Opción 1: Con MySQL Database (Recomendado)
```bash
# Cambiar al directorio del repositorio clonado por default el directorio es API_Stori
cd API_Stori

# Crear archivo .env con configuración de base de datos
cp docker.env.production .env

# Editar configuración si es necesario
nano .env

# Construir y ejecutar contenedores (API + MySQL)
docker-compose up --build

# O usar el script de utilidades
./scripts/docker-utils.sh start
```

##### Opción 2: Solo API con Mock Database (Testing)
```bash
# Usar configuración de testing
docker-compose -f docker-compose.test.yml up --build
```

##### Opción 3: Configuración Legacy (Solo API)
```bash
# Editar el archivo docker.env.development con tus datos
nano docker.env.development

# Construir y ejecutar contenedor
docker-compose up
```

*** Listo el ya puedes hacer request hacia el API en el Contenedor ***


### 🧪 Testing API endpoints en Docker
#### El contenedor esta configurado para usar el puerto 8081
##### Abrir una terminal y ejecutar los siguientes comandos
- Probar health endpoint
```bash
curl -s http://localhost:8081/api/v1/health
```

- Probar root endpoint
``` bash
curl -s http://localhost:8081/
```

- Probar migrate endpoint con archivo CSV ([Ver Doc][EPmigrate])
```bash
# Asegurate de colocar la ruta correcta del archivo a cargar
# el repositoro del API contiene un arhivo de ejemplo para el exito de estas pruebas

curl -X POST http://localhost:8081/api/v1/migrate -F "csv_file=@examples/sample_transactions.csv"

#Puede crear un nuevo archivo, debe asegurarse que el formato del archivo sea el correcto
```

- Probar balance endpoint ([Ver Doc][EPBalance]), primero debió haber cargado un archivo en el endpoint migrate
```bash
curl -s "http://localhost:8081/api/v1/users/1001/balance"

# Si carga un archivo diferente al de ejemplo, debe ajustar el "1001" al user_id que quiere probar
```



## Desarrollo

### 🧪 Testing
- Ejecutar pruebas unitarias
```bash
# Cambiar al directorio del repositorio clonado por default el directorio es API_Stori
cd API_Stori

go test -v ./internal/services/... ./internal/handlers/...
```
- Ejecutar pruebas integrales
```bash
# Cambiar al directorio del repositorio clonado por default el directorio es API_Stori
cd API_Stori

go test -v ./tests/integration/...
```
- Ejecutar todas las pruebas
```bash
# Cambiar al directorio del repositorio clonado por default el directorio es API_Stori
cd API_Stori

# dar permiso de ejecución chmod +x run_test.sh
./run_tests.sh
```

## Testing sofisticados

- ⚡ Tests de Carga(rendimiento bajo stress)

- **`load_test.go`** - Tests de carga con múltiples requests concurrentes ([Ver Doc][LoadTest])


### Ejecutar tests de carga:
```bash
go test -v ./tests/load/...
```

- 📊 Tests de Rendimiento

- **`performance_test.go`** - Tests de rendimiento y benchmarks ([Ver Doc][PerfTest])

### Ejecutar tests de rendimiento:
```bash
go test -v ./tests/performance/...
```

## 🔧 Variables de Entorno

Ver `env.example` para todas las variables disponibles.

### Principales:
- `APP_ENV` - Entorno (development/production)
- `PORT` - Puerto del servidor (default: 8080)
- `SMTP_HOST` - Servidor SMTP para reportes
- `SMTP_USER` - Usuario SMTP
- `SMTP_PASS` - Contraseña SMTP
- `TO_EMAILS` - Emails destino para reportes

## 📚 Documentación Técnica

### 🏗️ Arquitectura y Diseño
- [Arquitectura del Sistema](docs/architecture/) - Diseño y componentes del sistema
- [Planes de Desarrollo](docs/plans/) - Roadmaps y estrategias
- [Mejoras Implementadas](docs/improvements/) - Mejoras y optimizaciones

### 🚀 Operaciones
- [Guía de Despliegue](docs/deployment/) - Docker, entornos y configuración
- [Solución de Problemas](docs/troubleshooting/) - Debugging y troubleshooting

### 📋 API Endpoints
- [Documentación Endpoint /migrate][EPmigrate]
- [Documentación Endpoint /users/{user_id}/balance][EPBalance]
- [Documentación pruebas de stress][LoadTest]
- [Documentacion pruebas de performance][PerfTest]
- [Documentación Docker][DockerDoc]
- [Decisión de Arquitectura de Base de Datos][DBDecision]


## 🐳 Docker Avanzado

### Scripts de Utilidad

El proyecto incluye varios scripts de utilidades para facilitar el desarrollo y testing:

#### Docker Management
```bash
# Ver todas las opciones disponibles
./scripts/docker-utils.sh help

# Comandos más útiles
./scripts/docker-utils.sh start      # Iniciar servicios
./scripts/docker-utils.sh stop       # Parar servicios
./scripts/docker-utils.sh logs       # Ver logs
./scripts/docker-utils.sh health     # Verificar salud
./scripts/docker-utils.sh backup     # Crear backup de BD
./scripts/docker-utils.sh test       # Ejecutar tests
```

#### Environment Setup
```bash
# Configurar entorno automáticamente
./scripts/setup_env.sh development   # Desarrollo con Mock DB
./scripts/setup_env.sh production    # Producción con MySQL
./scripts/setup_env.sh testing       # Testing con Mock DB
./scripts/setup_env.sh mysql         # Desarrollo con MySQL
./scripts/setup_env.sh docker        # Configuración para Docker
```

#### Testing
```bash
# Ejecutar tests con diferentes configuraciones
./scripts/test_with_mock.sh          # Tests con Mock Database
./scripts/test_with_mysql.sh         # Tests con MySQL Database
```

#### Configuration Validation
```bash
# Validar configuración
./scripts/validate_config.sh --all        # Validar toda la configuración
./scripts/validate_config.sh --database   # Solo base de datos
./scripts/validate_config.sh --email      # Solo email
./scripts/validate_config.sh --app        # Solo aplicación
./scripts/validate_config.sh --test       # Solo testing
```

### Configuraciones Disponibles

| **Archivo** | **Descripción** | **Base de Datos** |
|-------------|-----------------|-------------------|
| `docker-compose.yml` | Producción con MySQL | MySQL 8.0 |
| `docker-compose.test.yml` | Testing con Mock | Mock (memoria) |
| `docker.env.production` | Variables de producción | MySQL |
| `docker.env.testing` | Variables de testing | Mock |

### Conectar a MySQL

```bash
# Desde el host
mysql -h localhost -P 3306 -u api_user -p api_stori

# Desde dentro del contenedor
docker exec -it api-stori-mysql mysql -u api_user -p api_stori
```

### Backup y Restauración

```bash
# Crear backup
./scripts/docker-utils.sh backup

# Restaurar backup
./scripts/docker-utils.sh restore backup_20250126_143022.sql
```


## 🎯 Próximos Pasos

- [X] **Pruebas de Stress**: Swagger/OpenAPI para documentación interactiva
- [X] **Pruebas de Performance**: Swagger/OpenAPI para documentación interactiva
- [ ] **Base de datos**: Guardado permanente de las transacciones
- [ ] **Autenticación/Autorización**: Agregar modulo de identidad y autorización a la API
- [ ] **CI/CD**: Integración continua con pruebas automáticas
- [ ] **Usar Secrets**: Cambiar las variables de entorno por secrets
- [ ] **Monitoreo**: Mejorar de logging, monitoreo y control de errores
- [ ] **Reportes de comportamiento de usuarios**: Promedio de saldo al mes, identificacion de temporada baja
- [ ] **Soportar conexiones fuera del dominio**: Middleware para CORS

## 🤝 Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para detalles.


[UrlGo]:https://go.dev/doc/install "Golang"
[UrlDocker]:https://www.docker.com/products/docker-desktop/ "Docker"
[EPmigrate]:api/docs/migration_endpoints.md "Endpoint /migrate"
[EPBalance]:api/docs/balance_endpoints.md "Endpoint users/{user_id}/balance"
[LoadTest]:tests/load/load_test.md "Load Test"
[PerfTest]:tests/performance/performance_test.md "Performance Test"
[DockerDoc]:DOCKER.md "Docker Documentation"
[DBDecision]:docs/DATABASE_DECISION.md "Database Architecture Decision"



