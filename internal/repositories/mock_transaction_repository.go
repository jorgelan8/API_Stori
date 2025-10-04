package repositories

import (
	"api-stori/internal/models"
	"context"
	"fmt"
	"sync"
	"time"
)

// MockTransactionRepository implementa TransactionRepository usando MockDatabase
type MockTransactionRepository struct {
	mockDB *MockDatabase
}

// NewMockTransactionRepository crea una nueva instancia del repositorio mock
func NewMockTransactionRepository() *MockTransactionRepository {
	return &MockTransactionRepository{
		mockDB: NewMockDatabase(),
	}
}

// Save guarda una transacción y retorna la transacción guardada con ID asignado
func (r *MockTransactionRepository) Save(ctx context.Context, transaction *models.UserTransaction) (*models.UserTransaction, error) {
	if transaction == nil {
		return nil, fmt.Errorf("transaction cannot be nil")
	}

	savedTransaction, err := r.mockDB.SaveTransaction(*transaction)
	if err != nil {
		return nil, err
	}

	return &savedTransaction, nil
}

// GetByID obtiene una transacción por su ID
func (r *MockTransactionRepository) GetByID(ctx context.Context, id int) (*models.UserTransaction, error) {
	transaction, exists := r.mockDB.GetTransaction(id)
	if !exists {
		return nil, fmt.Errorf("transaction with ID %d not found", id)
	}

	return &transaction, nil
}

// GetByUserID obtiene todas las transacciones de un usuario específico
func (r *MockTransactionRepository) GetByUserID(ctx context.Context, userID int) ([]models.UserTransaction, error) {
	transactions := r.mockDB.GetTransactionsByUserID(userID)
	return transactions, nil
}

// GetByUserIDWithDateRange obtiene transacciones de un usuario filtradas por rango de fechas
func (r *MockTransactionRepository) GetByUserIDWithDateRange(ctx context.Context, userID int, fromDate, toDate *time.Time) ([]models.UserTransaction, error) {
	transactions := r.mockDB.GetTransactionsByUserIDWithDateRange(userID, fromDate, toDate)
	return transactions, nil
}

// GetAll obtiene todas las transacciones
func (r *MockTransactionRepository) GetAll(ctx context.Context) ([]models.UserTransaction, error) {
	transactions := r.mockDB.GetAllTransactions()
	return transactions, nil
}

// Count retorna el número total de transacciones
func (r *MockTransactionRepository) Count(ctx context.Context) (int, error) {
	count := r.mockDB.GetTransactionCount()
	return count, nil
}

// Clear limpia todas las transacciones (útil para testing)
func (r *MockTransactionRepository) Clear(ctx context.Context) error {
	r.mockDB.ClearTransactions()
	return nil
}

// MockDatabase simula una base de datos en memoria (refactorizado desde services)
type MockDatabase struct {
	transactions map[int]models.UserTransaction
	nextID       int
	mutex        sync.RWMutex
}

// NewMockDatabase crea una nueva instancia de MockDatabase
func NewMockDatabase() *MockDatabase {
	return &MockDatabase{
		transactions: make(map[int]models.UserTransaction),
		nextID:       1,
	}
}

// SaveTransaction guarda una transacción en el mock de base de datos
func (db *MockDatabase) SaveTransaction(transaction models.UserTransaction) (models.UserTransaction, error) {
	db.mutex.Lock()
	defer db.mutex.Unlock()

	// Si no tiene ID, asignar uno nuevo
	if transaction.ID == 0 {
		transaction.ID = db.nextID
		db.nextID++
	}

	// Guardar la transacción
	db.transactions[transaction.ID] = transaction

	return transaction, nil
}

// GetTransaction obtiene una transacción por ID
func (db *MockDatabase) GetTransaction(id int) (models.UserTransaction, bool) {
	db.mutex.RLock()
	defer db.mutex.RUnlock()

	transaction, exists := db.transactions[id]
	return transaction, exists
}

// GetTransactionsByUserID obtiene todas las transacciones de un usuario
func (db *MockDatabase) GetTransactionsByUserID(userID int) []models.UserTransaction {
	db.mutex.RLock()
	defer db.mutex.RUnlock()

	var userTransactions []models.UserTransaction
	for _, transaction := range db.transactions {
		if transaction.UserID == userID {
			userTransactions = append(userTransactions, transaction)
		}
	}

	return userTransactions
}

// GetTransactionsByUserIDWithDateRange obtiene las transacciones de un usuario filtradas por rango de fechas
func (db *MockDatabase) GetTransactionsByUserIDWithDateRange(userID int, fromDate, toDate *time.Time) []models.UserTransaction {
	db.mutex.RLock()
	defer db.mutex.RUnlock()

	var userTransactions []models.UserTransaction
	for _, transaction := range db.transactions {
		if transaction.UserID != userID {
			continue
		}

		// Si no hay filtros de fecha, incluir la transacción
		if fromDate == nil && toDate == nil {
			userTransactions = append(userTransactions, transaction)
			continue
		}

		// Verificar si la transacción está en el rango de fechas
		include := true

		if fromDate != nil && transaction.DateTime.Before(*fromDate) {
			include = false
		}

		if toDate != nil && transaction.DateTime.After(*toDate) {
			include = false
		}

		if include {
			userTransactions = append(userTransactions, transaction)
		}
	}

	return userTransactions
}

// GetAllTransactions obtiene todas las transacciones
func (db *MockDatabase) GetAllTransactions() []models.UserTransaction {
	db.mutex.RLock()
	defer db.mutex.RUnlock()

	var allTransactions []models.UserTransaction
	for _, transaction := range db.transactions {
		allTransactions = append(allTransactions, transaction)
	}

	return allTransactions
}

// GetTransactionCount retorna el número total de transacciones
func (db *MockDatabase) GetTransactionCount() int {
	db.mutex.RLock()
	defer db.mutex.RUnlock()

	return len(db.transactions)
}

// ClearTransactions limpia todas las transacciones (útil para testing)
func (db *MockDatabase) ClearTransactions() {
	db.mutex.Lock()
	defer db.mutex.Unlock()

	db.transactions = make(map[int]models.UserTransaction)
	db.nextID = 1
}
