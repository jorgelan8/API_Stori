package repositories

import (
	"api-stori/internal/config"
	"api-stori/internal/migrations"
	"api-stori/internal/models"
	"context"
	"database/sql"
	"fmt"
	"log"
	"time"

	_ "github.com/go-sql-driver/mysql"
)

// MySQLTransactionRepository implementa TransactionRepository usando MySQL
type MySQLTransactionRepository struct {
	db *sql.DB
}

// NewMySQLTransactionRepository crea una nueva instancia del repositorio MySQL
func NewMySQLTransactionRepository(config config.MySQLConfig) (*MySQLTransactionRepository, error) {
	// Construir DSN (Data Source Name)
	dsn := fmt.Sprintf("%s:%s@tcp(%s:%d)/%s?charset=%s&parseTime=true&loc=UTC",
		config.Username, config.Password, config.Host, config.Port,
		config.Database, config.Charset)

	log.Printf("Connecting to MySQL database: %s@%s:%d/%s", config.Username, config.Host, config.Port, config.Database)

	// Abrir conexión a la base de datos
	db, err := sql.Open("mysql", dsn)
	if err != nil {
		return nil, fmt.Errorf("failed to open database connection: %v", err)
	}

	// Configurar pool de conexiones
	db.SetMaxOpenConns(config.MaxConns)
	db.SetMaxIdleConns(config.MaxIdle)
	db.SetConnMaxLifetime(time.Hour)

	// Verificar conexión
	if err := migrations.CheckConnection(db); err != nil {
		db.Close()
		return nil, fmt.Errorf("database connection failed: %v", err)
	}

	// Ejecutar migraciones, no es necesario este control se ejecuta manualmente
	// if err := migrations.RunMigrations(db); err != nil {
	// 	db.Close()
	// 	return nil, fmt.Errorf("migrations failed: %v", err)
	// }

	log.Println("MySQL transaction repository initialized successfully")

	return &MySQLTransactionRepository{db: db}, nil
}

// Save guarda una transacción en MySQL
func (r *MySQLTransactionRepository) Save(ctx context.Context, transaction *models.UserTransaction) (*models.UserTransaction, error) {
	if transaction == nil {
		return nil, fmt.Errorf("transaction cannot be nil")
	}

	query := `INSERT INTO user_transactions (user_id, amount, datetime) VALUES (?, ?, ?)`
	result, err := r.db.ExecContext(ctx, query, transaction.UserID, transaction.Amount, transaction.DateTime)
	if err != nil {
		return nil, fmt.Errorf("failed to save transaction: %v", err)
	}

	id, err := result.LastInsertId()
	if err != nil {
		return nil, fmt.Errorf("failed to get last insert ID: %v", err)
	}

	// Crear una copia de la transacción con el ID asignado
	savedTransaction := *transaction
	savedTransaction.ID = int(id)

	return &savedTransaction, nil
}

// GetByID obtiene una transacción por su ID desde MySQL
func (r *MySQLTransactionRepository) GetByID(ctx context.Context, id int) (*models.UserTransaction, error) {
	query := `SELECT id, user_id, amount, datetime FROM user_transactions WHERE id = ?`
	row := r.db.QueryRowContext(ctx, query, id)

	var transaction models.UserTransaction
	err := row.Scan(&transaction.ID, &transaction.UserID, &transaction.Amount, &transaction.DateTime)
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, fmt.Errorf("transaction with ID %d not found", id)
		}
		return nil, fmt.Errorf("failed to get transaction by ID: %v", err)
	}

	return &transaction, nil
}

// GetByUserID obtiene todas las transacciones de un usuario específico desde MySQL
func (r *MySQLTransactionRepository) GetByUserID(ctx context.Context, userID int) ([]models.UserTransaction, error) {
	query := `SELECT id, user_id, amount, datetime FROM user_transactions WHERE user_id = ? ORDER BY datetime DESC`
	rows, err := r.db.QueryContext(ctx, query, userID)
	if err != nil {
		return nil, fmt.Errorf("failed to get transactions by user ID: %v", err)
	}
	defer rows.Close()

	var transactions []models.UserTransaction
	for rows.Next() {
		var transaction models.UserTransaction
		if err := rows.Scan(&transaction.ID, &transaction.UserID, &transaction.Amount, &transaction.DateTime); err != nil {
			return nil, fmt.Errorf("failed to scan transaction: %v", err)
		}
		transactions = append(transactions, transaction)
	}

	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("error iterating rows: %v", err)
	}

	return transactions, nil
}

// GetByUserIDWithDateRange obtiene transacciones de un usuario filtradas por rango de fechas desde MySQL
func (r *MySQLTransactionRepository) GetByUserIDWithDateRange(ctx context.Context, userID int, fromDate, toDate *time.Time) ([]models.UserTransaction, error) {
	query := `SELECT id, user_id, amount, datetime FROM user_transactions WHERE user_id = ?`
	args := []interface{}{userID}

	if fromDate != nil {
		query += ` AND datetime >= ?`
		args = append(args, *fromDate)
	}

	if toDate != nil {
		query += ` AND datetime <= ?`
		args = append(args, *toDate)
	}

	query += ` ORDER BY datetime DESC`

	rows, err := r.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, fmt.Errorf("failed to get transactions by user ID with date range: %v", err)
	}
	defer rows.Close()

	var transactions []models.UserTransaction
	for rows.Next() {
		var transaction models.UserTransaction
		if err := rows.Scan(&transaction.ID, &transaction.UserID, &transaction.Amount, &transaction.DateTime); err != nil {
			return nil, fmt.Errorf("failed to scan transaction: %v", err)
		}
		transactions = append(transactions, transaction)
	}

	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("error iterating rows: %v", err)
	}

	return transactions, nil
}

// GetAll obtiene todas las transacciones desde MySQL
func (r *MySQLTransactionRepository) GetAll(ctx context.Context) ([]models.UserTransaction, error) {
	query := `SELECT id, user_id, amount, datetime FROM user_transactions ORDER BY datetime DESC`
	rows, err := r.db.QueryContext(ctx, query)
	if err != nil {
		return nil, fmt.Errorf("failed to get all transactions: %v", err)
	}
	defer rows.Close()

	var transactions []models.UserTransaction
	for rows.Next() {
		var transaction models.UserTransaction
		if err := rows.Scan(&transaction.ID, &transaction.UserID, &transaction.Amount, &transaction.DateTime); err != nil {
			return nil, fmt.Errorf("failed to scan transaction: %v", err)
		}
		transactions = append(transactions, transaction)
	}

	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("error iterating rows: %v", err)
	}

	return transactions, nil
}

// Count retorna el número total de transacciones desde MySQL
func (r *MySQLTransactionRepository) Count(ctx context.Context) (int, error) {
	query := `SELECT COUNT(*) FROM user_transaction`
	var count int
	err := r.db.QueryRowContext(ctx, query).Scan(&count)
	if err != nil {
		return 0, fmt.Errorf("failed to count transactions: %v", err)
	}
	return count, nil
}

// Clear limpia todas las transacciones desde MySQL
func (r *MySQLTransactionRepository) Clear(ctx context.Context) error {
	query := `DELETE FROM user_transaction`
	_, err := r.db.ExecContext(ctx, query)
	if err != nil {
		return fmt.Errorf("failed to clear transactions: %v", err)
	}
	return nil
}

// Close cierra la conexión a la base de datos
func (r *MySQLTransactionRepository) Close() error {
	if r.db != nil {
		return r.db.Close()
	}
	return nil
}
