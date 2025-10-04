package repositories

import (
	"api-stori/internal/models"
	"context"
	"time"
)

// TransactionRepository define las operaciones de base de datos para transacciones
type TransactionRepository interface {
	// Save guarda una transacción y retorna la transacción guardada con ID asignado
	Save(ctx context.Context, transaction *models.UserTransaction) (*models.UserTransaction, error)

	// GetByID obtiene una transacción por su ID
	GetByID(ctx context.Context, id int) (*models.UserTransaction, error)

	// GetByUserID obtiene todas las transacciones de un usuario específico
	GetByUserID(ctx context.Context, userID int) ([]models.UserTransaction, error)

	// GetByUserIDWithDateRange obtiene transacciones de un usuario filtradas por rango de fechas
	GetByUserIDWithDateRange(ctx context.Context, userID int, fromDate, toDate *time.Time) ([]models.UserTransaction, error)

	// GetAll obtiene todas las transacciones
	GetAll(ctx context.Context) ([]models.UserTransaction, error)

	// Count retorna el número total de transacciones
	Count(ctx context.Context) (int, error)

	// Clear limpia todas las transacciones (útil para testing)
	Clear(ctx context.Context) error
}

// UserRepository define las operaciones de base de datos para usuarios
type UserRepository interface {
	// GetByID obtiene un usuario por su ID
	GetByID(ctx context.Context, id int) (*models.User, error)

	// Exists verifica si un usuario existe
	Exists(ctx context.Context, id int) (bool, error)
}
