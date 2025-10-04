package services

import (
	"api-stori/internal/config"
	"api-stori/internal/repositories"
	"context"
	"fmt"
	"log"
)

// ServiceFactory crea instancias de servicios basado en la configuración
type ServiceFactory struct {
	repoFactory     *repositories.RepositoryFactory
	transactionRepo repositories.TransactionRepository
	userRepo        repositories.UserRepository
}

// NewServiceFactory crea una nueva instancia del factory de servicios
func NewServiceFactory(config *config.DatabaseConfig) (*ServiceFactory, error) {
	// Validar configuración
	if err := repositories.ValidateConfig(config); err != nil {
		return nil, fmt.Errorf("invalid database configuration: %v", err)
	}

	repoFactory := repositories.NewRepositoryFactory(config)

	// Crear instancias compartidas de los repositorios
	ctx := context.Background()
	transactionRepo, err := repoFactory.CreateTransactionRepository(ctx)
	if err != nil {
		return nil, fmt.Errorf("failed to create transaction repository: %v", err)
	}

	userRepo, err := repoFactory.CreateUserRepository(ctx)
	if err != nil {
		return nil, fmt.Errorf("failed to create user repository: %v", err)
	}

	return &ServiceFactory{
		repoFactory:     repoFactory,
		transactionRepo: transactionRepo,
		userRepo:        userRepo,
	}, nil
}

// CreateMigrationService crea un servicio de migración con el repositorio apropiado
func (f *ServiceFactory) CreateMigrationService(ctx context.Context) (*MigrationService, error) {
	log.Printf("Creating MigrationService with %s database", f.repoFactory.GetConfig().Type)
	return NewMigrationService(f.transactionRepo), nil
}

// CreateUsersService crea un servicio de usuarios con el repositorio apropiado
func (f *ServiceFactory) CreateUsersService(ctx context.Context) (*UsersService, error) {
	log.Printf("Creating UsersService with %s database", f.repoFactory.GetConfig().Type)
	return NewUsersService(f.transactionRepo), nil
}

// GetDatabaseType retorna el tipo de base de datos configurado
func (f *ServiceFactory) GetDatabaseType() string {
	return f.repoFactory.GetConfig().Type
}
