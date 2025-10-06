# Configuration Guide

## 🎯 Environment-Specific Configuration

This project uses **environment-specific configuration files** instead of confusing `TEST_DB_*` variables.

### 📁 Configuration Files

| File | Purpose | Database | Use Case |
|------|---------|----------|----------|
| `env.development` | Local development | Mock | Quick development, no DB setup |
| `env.testing` | Running tests | MySQL | Test execution with real DB |
| `env.production` | Production deployment | MySQL | Live application |

### 🚀 Quick Start

#### **Development (Mock Database)**
```bash
# Setup development environment
./scripts/setup_env_clean.sh development

# Run application
./scripts/run_dev.sh
```

#### **Testing (MySQL Database)**
```bash
# Start MySQL (if using Docker)
docker-compose up -d mysql

# Setup testing environment
./scripts/setup_env_clean.sh testing

# Run tests
./scripts/run_tests.sh
```

#### **Production (MySQL Database)**
```bash
# Setup production environment
./scripts/setup_env_clean.sh production

# Run application
./scripts/run_prod.sh
```

### 🔧 Manual Configuration

If you prefer manual setup:

```bash
# Copy specific environment file
cp env.development .env    # For development
cp env.testing .env        # For testing
cp env.production .env     # For production

# Run application
go run main.go
```

### 📊 Environment Details

#### **Development Environment**
- **Database**: Mock (in-memory)
- **Purpose**: Quick local development
- **Setup**: No database required
- **Performance**: Fastest

#### **Testing Environment**
- **Database**: MySQL
- **Purpose**: Test execution
- **Setup**: Requires MySQL running
- **Database Name**: `api_stori_test`

#### **Production Environment**
- **Database**: MySQL
- **Purpose**: Live application
- **Setup**: Requires MySQL running
- **Database Name**: `api_stori`

### 🛠️ Available Scripts

| Script | Purpose | Description |
|--------|---------|-------------|
| `setup_env_clean.sh` | Environment setup | Switch between environments |
| `run_dev.sh` | Development | Run app with mock database |
| `run_tests.sh` | Testing | Run tests with MySQL |
| `run_prod.sh` | Production | Run app with MySQL |

### 🔍 Troubleshooting

#### **MySQL Connection Issues**
```bash
# Check if MySQL is running
docker-compose ps mysql

# Start MySQL
docker-compose up -d mysql

# Test connection
mysql -h localhost -P 3306 -u root -p
```

#### **Configuration Issues**
```bash
# Verify current configuration
cat .env | grep DB_TYPE

# Reset to development
./scripts/setup_env_clean.sh development
```

### ✅ Benefits of This Approach

1. **🎯 Clear Purpose**: Each file has a specific use case
2. **🚫 No Confusion**: No duplicate or unused variables
3. **⚡ Simple**: One command to switch environments
4. **🛠️ Maintainable**: Easy to understand and modify
5. **🔒 Secure**: Production configs can be separate from dev

### 📝 Migration from Old System

**Old way (confusing):**
```bash
export TEST_DB_TYPE=mysql
export TEST_DB_NAME=api_stori_test
./scripts/test_with_mysql.sh
```

**New way (clean):**
```bash
./scripts/setup_env_clean.sh testing
./scripts/run_tests.sh
```

Much cleaner and more intuitive! 🎉
