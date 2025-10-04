package repositories

import (
	"api-stori/internal/config"
	"context"
	"fmt"
)

// RepositoryFactory crea instancias de repositorios basado en la configuración
type RepositoryFactory struct {
	config *config.DatabaseConfig
}

// NewRepositoryFactory crea una nueva instancia del factory
func NewRepositoryFactory(config *config.DatabaseConfig) *RepositoryFactory {
	return &RepositoryFactory{
		config: config,
	}
}

// CreateTransactionRepository crea un repositorio de transacciones basado en la configuración
func (f *RepositoryFactory) CreateTransactionRepository(ctx context.Context) (TransactionRepository, error) {
	switch f.config.Type {
	case "mock":
		return NewMockTransactionRepository(), nil
	case "mysql":
		return NewMySQLTransactionRepository(f.config.MySQL)
	default:
		// Default a mock si no se especifica tipo
		return NewMockTransactionRepository(), nil
	}
}

// CreateUserRepository crea un repositorio de usuarios basado en la configuración
func (f *RepositoryFactory) CreateUserRepository(ctx context.Context) (UserRepository, error) {
	switch f.config.Type {
	case "mock":
		return NewMockUserRepository(), nil
	case "mysql":
		return NewMySQLUserRepository(f.config.MySQL)
	default:
		// Default a mock si no se especifica tipo
		return NewMockUserRepository(), nil
	}
}

// GetSupportedTypes retorna los tipos de base de datos soportados
func GetSupportedTypes() []string {
	return []string{"mock", "mysql"}
}

// GetConfig retorna la configuración de base de datos
func (f *RepositoryFactory) GetConfig() *config.DatabaseConfig {
	return f.config
}

// ValidateConfig valida la configuración de base de datos
func ValidateConfig(config *config.DatabaseConfig) error {
	if config.Type == "" {
		return fmt.Errorf("database type is required")
	}

	supportedTypes := GetSupportedTypes()
	for _, supportedType := range supportedTypes {
		if config.Type == supportedType {
			return nil
		}
	}

	return fmt.Errorf("unsupported database type: %s. Supported types: %v", config.Type, supportedTypes)
}
