package services

import (
	"api-stori/internal/models"
	"api-stori/internal/repositories"
	"context"
	"strings"
	"testing"
)

func TestMigrationService_ProcessCSV(t *testing.T) {
	mockRepo := repositories.NewMockTransactionRepository()
	service := NewMigrationService(mockRepo)
	rs := service.GetReportService()
	rs.SetForceMockMode(true)

	// Test CSV content
	csvContent := `id,user_id,amount,datetime
1,1001,150.50,2024-01-15 10:30:00
2,1001,-75.25,2024-01-15 14:45:00
3,1002,200.00,2024-01-16 09:15:00`

	reader := strings.NewReader(csvContent)

	stats, err := service.ProcessCSV(reader)
	if err != nil {
		t.Fatalf("Expected no error, got %v", err)
	}

	// Check stats
	if stats.TotalRecords != 3 {
		t.Errorf("Expected 3 total records, got %d", stats.TotalRecords)
	}

	if stats.SuccessRecords != 3 {
		t.Errorf("Expected 3 success records, got %d", stats.SuccessRecords)
	}

	if stats.ErrorRecords != 0 {
		t.Errorf("Expected 0 error records, got %d", stats.ErrorRecords)
	}

	// Verificar que no hay errores
	if len(stats.Errors) != 0 {
		t.Errorf("Expected 0 errors, got %d: %v", len(stats.Errors), stats.Errors)
	}

	// Verificar que las transacciones se guardaron en la base de datos
	allTransactions, _ := mockRepo.GetAll(context.Background())
	if len(allTransactions) != 3 {
		t.Errorf("Expected 3 transactions in database, got %d", len(allTransactions))
	}

	// Verificar primera transacción en la base de datos
	var firstTx *models.UserTransaction
	for _, tx := range allTransactions {
		if tx.ID == 1 {
			firstTx = &tx
			break
		}
	}
	if firstTx == nil {
		t.Fatal("Transaction with ID 1 not found in database")
	}
	if firstTx.UserID != 1001 {
		t.Errorf("Expected UserID 1001, got %d", firstTx.UserID)
	}
	if firstTx.Amount != 150.50 {
		t.Errorf("Expected Amount 150.50, got %.2f", firstTx.Amount)
	}
}

func TestMigrationService_ProcessCSVWithErrors(t *testing.T) {
	mockRepo := repositories.NewMockTransactionRepository()
	service := NewMigrationService(mockRepo)
	rs := service.GetReportService()
	rs.SetForceMockMode(true)

	// Test CSV with invalid data
	csvContent := `id,user_id,amount,datetime
1,1001,150.50,2024-01-15 10:30:00
2,invalid_user,invalid_amount,invalid_date
3,1002,200.00,2024-01-16 09:15:00`

	reader := strings.NewReader(csvContent)

	stats, err := service.ProcessCSV(reader)
	if err != nil {
		t.Fatalf("Expected no error, got %v", err)
	}

	// Should have 1 error record
	if stats.ErrorRecords != 1 {
		t.Errorf("Expected 1 error record, got %d", stats.ErrorRecords)
	}

	if stats.SuccessRecords != 2 {
		t.Errorf("Expected 2 success records, got %d", stats.SuccessRecords)
	}

	// Verificar que hay errores específicos
	if len(stats.Errors) != 1 {
		t.Errorf("Expected 1 error message, got %d", len(stats.Errors))
	}

	// Verificar que las transacciones exitosas se guardaron en la base de datos
	allTransactions, _ := mockRepo.GetAll(context.Background())
	if len(allTransactions) != 2 {
		t.Errorf("Expected 2 transactions in database, got %d", len(allTransactions))
	}
}

func TestMigrationService_ProcessCSVEmptyFile(t *testing.T) {
	mockRepo := repositories.NewMockTransactionRepository()
	service := NewMigrationService(mockRepo)
	rs := service.GetReportService()
	rs.SetForceMockMode(true)

	// Test empty CSV
	csvContent := ``
	reader := strings.NewReader(csvContent)

	_, err := service.ProcessCSV(reader)
	if err == nil {
		t.Error("Expected error for empty CSV file")
	}
}

func TestMigrationService_ProcessCSVInvalidHeader(t *testing.T) {
	mockRepo := repositories.NewMockTransactionRepository()
	service := NewMigrationService(mockRepo)
	rs := service.GetReportService()
	rs.SetForceMockMode(true)

	// Test CSV with wrong header
	csvContent := `wrong,header,format
1,1001,150.50`
	reader := strings.NewReader(csvContent)

	_, err := service.ProcessCSV(reader)
	if err == nil {
		t.Error("Expected error for invalid header")
	}
}

func TestMigrationService_ProcessCSVDifferentDateFormats(t *testing.T) {
	mockRepo := repositories.NewMockTransactionRepository()
	service := NewMigrationService(mockRepo)
	rs := service.GetReportService()
	rs.SetForceMockMode(true)

	// Test CSV with different date formats
	csvContent := `id,user_id,amount,datetime
1,1001,150.50,2024-01-15 10:30:00
2,1001,200.00,2024-01-16T09:15:00
3,1001,300.00,2024-01-17`

	reader := strings.NewReader(csvContent)

	result, err := service.ProcessCSV(reader)
	if err != nil {
		t.Fatalf("Expected no error, got %v", err)
	}

	if result.SuccessRecords != 3 {
		t.Errorf("Expected 3 success records, got %d", result.SuccessRecords)
	}
}
