# 🗄️ Decisión de Arquitectura de Base de Datos

Este documento explica la decisión arquitectónica de usar `database/sql` nativo de Go en lugar de GORM para la API Stori.

## 📋 Resumen Ejecutivo

**Decisión:** Mantener implementación con `database/sql` nativo de Go  
**Fecha:** 2025-09-26  
**Justificación:** Performance crítica, simplicidad del dominio, y control total sobre queries

## 🎯 Contexto del Proyecto

### **Características Actuales**
- **2 tablas principales:** `transactions`, `users` (implícito)
- **Queries simples:** INSERT, SELECT, COUNT, filtros básicos
- **Sin relaciones complejas** entre entidades
- **Performance crítica:** 2,000+ requests/segundo
- **Volumen alto:** 300,000+ records/segundo en tests

### **Métricas de Performance Actual**
```
Load Tests:
- Migration: 2,175 req/sec
- Balance: 2,172 req/sec  
- Balance with date range: 2,336 req/sec

Performance Tests:
- CSV Processing: 96,800-423,875 records/sec
- Memory usage: 337,689 records/sec
- Concurrent requests: 2,061 req/sec
```

## 🔄 Comparación: database/sql vs GORM

### **Implementación Actual (database/sql)**

#### **✅ Ventajas**
- **Performance superior:** Sin overhead de abstracción
- **Control total:** SQL optimizado manualmente
- **Debugging fácil:** Queries explícitas y visibles
- **Dependencias mínimas:** Solo `github.com/go-sql-driver/mysql`
- **Memoria eficiente:** Uso directo de `sql.DB`
- **Transparencia:** Cada query es explícita

#### **❌ Desventajas**
- **Más código boilerplate:** ~30% más líneas de código
- **Migrations manuales:** Requiere scripts SQL explícitos
- **Validaciones manuales:** Hay que implementarlas en la lógica de negocio
- **Sin ORM features:** No hay associations automáticas

#### **Ejemplo de Código Actual**
```go
func (r *MySQLTransactionRepository) Save(ctx context.Context, transaction *models.UserTransaction) (*models.UserTransaction, error) {
    query := `INSERT INTO transactions (user_id, amount, datetime) VALUES (?, ?, ?)`
    result, err := r.db.ExecContext(ctx, query, transaction.UserID, transaction.Amount, transaction.DateTime)
    if err != nil {
        return nil, fmt.Errorf("failed to save transaction: %v", err)
    }
    
    id, err := result.LastInsertId()
    if err != nil {
        return nil, fmt.Errorf("failed to get last insert id: %v", err)
    }
    
    transaction.ID = int(id)
    return transaction, nil
}
```

### **Alternativa con GORM**

#### **✅ Ventajas**
- **Menos código:** ~50-70% menos boilerplate
- **Migrations automáticas:** `db.AutoMigrate(&Model{})`
- **Validaciones integradas:** Tags en structs
- **Associations:** Relaciones automáticas
- **Hooks:** Callbacks automáticos
- **Query builder:** Sintaxis más fluida

#### **❌ Desventajas**
- **Overhead de performance:** 5-15% más lento
- **Memoria adicional:** Estructuras internas de GORM
- **SQL menos optimizado:** Generación automática puede ser subóptima
- **Debugging complejo:** Queries generadas automáticamente
- **Dependencia externa:** Versioning y breaking changes
- **Menos control:** Magic que puede ser confuso

#### **Ejemplo con GORM**
```go
func (r *GORMTransactionRepository) Save(ctx context.Context, transaction *models.UserTransaction) (*models.UserTransaction, error) {
    return transaction, r.db.WithContext(ctx).Create(transaction).Error
}

// Migrations automáticas
db.AutoMigrate(&models.UserTransaction{})

// Validaciones en el modelo
type UserTransaction struct {
    ID       uint      `gorm:"primaryKey"`
    UserID   int       `gorm:"not null;index"`
    Amount   float64   `gorm:"not null"`
    DateTime time.Time `gorm:"not null;index"`
}
```

## 📊 Análisis de Decisión

### **Criterios de Evaluación**

| **Criterio** | **Peso** | **database/sql** | **GORM** | **Ganador** |
|--------------|----------|------------------|----------|-------------|
| **Performance** | 40% | 10/10 | 7/10 | database/sql |
| **Simplicidad** | 25% | 8/10 | 9/10 | GORM |
| **Control** | 20% | 10/10 | 6/10 | database/sql |
| **Mantenibilidad** | 15% | 8/10 | 8/10 | Empate |

### **Puntuación Final**
- **database/sql:** 9.2/10
- **GORM:** 7.4/10

## 🎯 Cuándo Usar GORM

### **✅ Recomendado usar GORM cuando:**

#### **1. Complejidad del Dominio**
- **Múltiples tablas** (>5 tablas)
- **Relaciones complejas** (many-to-many, nested associations)
- **Validaciones complejas** (cross-field validation, business rules)
- **Queries complejas** (joins múltiples, subqueries)

#### **2. Equipo y Desarrollo**
- **Equipo prefiere** menos código SQL
- **Rapid prototyping** es prioritario
- **Desarrolladores junior** que necesitan productividad
- **Time-to-market** crítico

#### **3. Performance No Crítica**
- **Aplicaciones internas** con <100 req/sec
- **Batch processing** donde la latencia no importa
- **Admin panels** o herramientas internas
- **Prototipos** o MVPs

#### **4. Funcionalidades Avanzadas**
- **Soft deletes** automáticos
- **Audit trails** automáticos
- **Caching** integrado
- **Multi-tenancy** automático

### **📈 Ejemplos de Casos de Uso para GORM**

#### **E-commerce Platform**
```go
type User struct {
    ID       uint   `gorm:"primaryKey"`
    Orders   []Order `gorm:"foreignKey:UserID"`
    Profile  UserProfile `gorm:"foreignKey:UserID"`
}

type Order struct {
    ID       uint   `gorm:"primaryKey"`
    UserID   uint   `gorm:"not null"`
    Items    []OrderItem `gorm:"foreignKey:OrderID"`
    Status   string `gorm:"default:'pending'"`
}

type OrderItem struct {
    ID       uint   `gorm:"primaryKey"`
    OrderID  uint   `gorm:"not null"`
    ProductID uint  `gorm:"not null"`
    Quantity int    `gorm:"not null"`
}
```

#### **Content Management System**
```go
type Article struct {
    ID        uint      `gorm:"primaryKey"`
    Title     string    `gorm:"not null;size:255"`
    Content   string    `gorm:"type:text"`
    AuthorID  uint      `gorm:"not null"`
    Author    User      `gorm:"foreignKey:AuthorID"`
    Tags      []Tag     `gorm:"many2many:article_tags;"`
    Comments  []Comment `gorm:"foreignKey:ArticleID"`
    CreatedAt time.Time
    UpdatedAt time.Time
    DeletedAt gorm.DeletedAt `gorm:"index"` // Soft delete
}
```

## 🚫 Cuándo NO Usar GORM

### **❌ Evitar GORM cuando:**

#### **1. Performance Crítica**
- **APIs de alto tráfico** (>1,000 req/sec)
- **Sistemas de tiempo real**
- **Procesamiento de datos masivos**
- **Latencia ultra-baja** requerida

#### **2. Control Total Necesario**
- **Queries optimizadas** específicas
- **Debugging de performance** crítico
- **SQL complejo** con optimizaciones manuales
- **Integración con sistemas legacy**

#### **3. Simplicidad del Dominio**
- **Pocas tablas** (<5 tablas)
- **Queries simples** (CRUD básico)
- **Sin relaciones complejas**
- **Lógica de negocio simple**

#### **4. Restricciones del Proyecto**
- **Dependencias mínimas** requeridas
- **Tamaño del binario** crítico
- **Compliance** estricto
- **Equipo experto** en SQL

## 🔮 Migración Futura

### **Estrategia de Migración (si fuera necesaria)**

#### **Opción 1: Wrapper Pattern**
```go
type Repository interface {
    Save(ctx context.Context, transaction *models.UserTransaction) (*models.UserTransaction, error)
    GetByID(ctx context.Context, id int) (*models.UserTransaction, error)
    // ... otros métodos
}

// Implementación actual
type SQLRepository struct { db *sql.DB }

// Implementación GORM (futura)
type GORMRepository struct { db *gorm.DB }
```

#### **Opción 2: Configuración Flexible**
```go
type DatabaseConfig struct {
    Type string `json:"type"` // "sql" | "gorm"
    // ... otras configuraciones
}
```

### **Triggers para Migración**
- **Escalamiento** a >10 tablas
- **Relaciones complejas** requeridas
- **Equipo prefiere** GORM
- **Performance** ya no es crítica

## 📚 Referencias

### **Documentación Oficial**
- [GORM Documentation](https://gorm.io/docs/)
- [Go database/sql Tutorial](https://go.dev/doc/database/)
- [MySQL Driver for Go](https://github.com/go-sql-driver/mysql)

### **Benchmarks y Comparaciones**
- [GORM vs database/sql Performance](https://github.com/jinzhu/gorm/issues/2013)
- [Go ORM Comparison](https://github.com/golang/go/wiki/Projects#database)

### **Mejores Prácticas**
- [Go Database Best Practices](https://www.alexedwards.net/blog/organising-database-access)
- [GORM Best Practices](https://gorm.io/docs/best_practices.html)

## 🎯 Conclusión

Para la **API Stori**, la decisión de usar `database/sql` nativo es **óptima** porque:

1. **✅ Performance crítica** - 2,000+ req/sec requeridos
2. **✅ Dominio simple** - Solo 2 tablas principales
3. **✅ Control total** - SQL optimizado manualmente
4. **✅ Dependencias mínimas** - Solo driver MySQL
5. **✅ Arquitectura sólida** - Ya implementada y funcionando

**GORM sería overkill** para este proyecto específico, pero es una excelente opción para proyectos más complejos con múltiples tablas y relaciones.

---

**Última actualización:** 2025-09-26  
**Revisado por:** Equipo de Desarrollo API Stori  
**Próxima revisión:** Cuando el proyecto escale significativamente
