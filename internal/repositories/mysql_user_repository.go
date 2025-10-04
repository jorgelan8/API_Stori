package repositories

import (
	"api-stori/internal/config"
	"api-stori/internal/models"
	"context"
	"database/sql"
	"fmt"
	"log"

	_ "github.com/go-sql-driver/mysql"
)

// MySQLUserRepository implementa UserRepository usando MySQL
type MySQLUserRepository struct {
	db *sql.DB
}

// NewMySQLUserRepository crea una nueva instancia del repositorio MySQL de usuarios
func NewMySQLUserRepository(config config.MySQLConfig) (*MySQLUserRepository, error) {
	// Construir DSN (Data Source Name)
	dsn := fmt.Sprintf("%s:%s@tcp(%s:%d)/%s?charset=%s&parseTime=true&loc=UTC",
		config.Username, config.Password, config.Host, config.Port,
		config.Database, config.Charset)

	log.Printf("Connecting to MySQL database for users: %s@%s:%d/%s", config.Username, config.Host, config.Port, config.Database)

	// Abrir conexión a la base de datos
	db, err := sql.Open("mysql", dsn)
	if err != nil {
		return nil, fmt.Errorf("failed to open database connection: %v", err)
	}

	// Configurar pool de conexiones
	db.SetMaxOpenConns(config.MaxConns)
	db.SetMaxIdleConns(config.MaxIdle)

	// Verificar conexión
	if err := db.Ping(); err != nil {
		db.Close()
		return nil, fmt.Errorf("database connection failed: %v", err)
	}

	log.Println("MySQL user repository initialized successfully")

	return &MySQLUserRepository{db: db}, nil
}

// GetByID obtiene un usuario por su ID desde MySQL
// En el contexto actual, los usuarios se identifican por las transacciones que tienen
func (r *MySQLUserRepository) GetByID(ctx context.Context, id int) (*models.User, error) {
	// Verificar si el usuario existe buscando transacciones
	exists, err := r.Exists(ctx, id)
	if err != nil {
		return nil, err
	}

	if !exists {
		return nil, fmt.Errorf("user with ID %d not found", id)
	}

	// Crear un usuario básico (en el contexto actual no tenemos tabla de usuarios)
	user := &models.User{
		ID: id,
		// En una implementación real, aquí cargaríamos datos del usuario desde la BD
	}

	return user, nil
}

// Exists verifica si un usuario existe en MySQL
// En el contexto actual, un usuario existe si tiene transacciones
func (r *MySQLUserRepository) Exists(ctx context.Context, id int) (bool, error) {
	query := `SELECT COUNT(*) FROM transactions WHERE user_id = ?`
	var count int
	err := r.db.QueryRowContext(ctx, query, id).Scan(&count)
	if err != nil {
		return false, fmt.Errorf("failed to check if user exists: %v", err)
	}
	return count > 0, nil
}

// Close cierra la conexión a la base de datos
func (r *MySQLUserRepository) Close() error {
	if r.db != nil {
		return r.db.Close()
	}
	return nil
}
