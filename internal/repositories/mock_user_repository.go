package repositories

import (
	"api-stori/internal/models"
	"context"
	"fmt"
)

// MockUserRepository implementa UserRepository usando MockDatabase
type MockUserRepository struct {
	mockDB *MockDatabase
}

// NewMockUserRepository crea una nueva instancia del repositorio mock de usuarios
func NewMockUserRepository() *MockUserRepository {
	return &MockUserRepository{
		mockDB: NewMockDatabase(),
	}
}

// GetByID obtiene un usuario por su ID
// En el contexto actual, los usuarios se identifican por las transacciones que tienen
func (r *MockUserRepository) GetByID(ctx context.Context, id int) (*models.User, error) {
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

// Exists verifica si un usuario existe
// En el contexto actual, un usuario existe si tiene transacciones
func (r *MockUserRepository) Exists(ctx context.Context, id int) (bool, error) {
	transactions := r.mockDB.GetTransactionsByUserID(id)
	return len(transactions) > 0, nil
}
