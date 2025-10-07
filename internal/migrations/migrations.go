package migrations

import (
	"context"
	"database/sql"
	"fmt"
	"log"
	"time"
)

// RunMigrations ejecuta todas las migraciones necesarias
func RunMigrations(db *sql.DB) error {
	log.Println("Starting database migrations...")

	migrations := []Migration{
		{
			Name:        "create_user_transactions_table",
			Description: "Create user_transactions table with indexes",
			SQL:         createTransactionsTable,
		},
		{
			Name:        "create_indexes",
			Description: "Create additional indexes for optimization",
			SQL:         createIndexes,
		},
	}

	for i, migration := range migrations {
		log.Printf("Running migration %d: %s", i+1, migration.Name)

		if _, err := db.Exec(migration.SQL); err != nil {
			return fmt.Errorf("migration %d (%s) failed: %v", i+1, migration.Name, err)
		}

		log.Printf("Migration %s completed successfully", migration.Name)
	}

	log.Println("All migrations completed successfully")
	return nil
}

// Migration representa una migración de base de datos
type Migration struct {
	Name        string
	Description string
	SQL         string
}

// createTransactionsTable SQL para crear la tabla de transacciones
const createTransactionsTable = `
CREATE TABLE IF NOT EXISTS user_transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    datetime DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_datetime (datetime),
    INDEX idx_user_datetime (user_id, datetime)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
`

// createIndexes SQL para crear índices adicionales
const createIndexes = `
-- Índices adicionales para optimización
CREATE INDEX IF NOT EXISTS idx_user_amount ON user_transactions (user_id, amount);
CREATE INDEX IF NOT EXISTS idx_datetime_range ON user_transactions (datetime, user_id);
`

// CheckConnection verifica la conexión a la base de datos
func CheckConnection(db *sql.DB) error {
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if err := db.PingContext(ctx); err != nil {
		return fmt.Errorf("database connection failed: %v", err)
	}

	log.Println("Database connection successful")
	return nil
}
