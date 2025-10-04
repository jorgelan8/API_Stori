package config

import (
	"os"
	"strconv"
)

// DatabaseConfig configuración de base de datos
type DatabaseConfig struct {
	Type  string      `json:"type"` // "mock" | "mysql"
	MySQL MySQLConfig `json:"mysql"`
}

// MySQLConfig configuración específica para MySQL
type MySQLConfig struct {
	Host     string `json:"host"`
	Port     int    `json:"port"`
	Database string `json:"database"`
	Username string `json:"username"`
	Password string `json:"password"`
	Charset  string `json:"charset"`
	MaxConns int    `json:"max_conns"`
	MaxIdle  int    `json:"max_idle"`
}

// loadDatabaseConfig carga la configuración de base de datos desde variables de entorno
func loadDatabaseConfig() DatabaseConfig {
	return DatabaseConfig{
		Type: getEnvOrDefault("DB_TYPE", "mock"),
		MySQL: MySQLConfig{
			Host:     getEnvOrDefault("DB_HOST", "localhost"),
			Port:     getEnvIntOrDefault("DB_PORT", 3306),
			Database: getEnvOrDefault("DB_NAME", "api_stori"),
			Username: getEnvOrDefault("DB_USER", "root"),
			Password: os.Getenv("DB_PASSWORD"),
			Charset:  getEnvOrDefault("DB_CHARSET", "utf8mb4"),
			MaxConns: getEnvIntOrDefault("DB_MAX_CONNS", 10),
			MaxIdle:  getEnvIntOrDefault("DB_MAX_IDLE", 5),
		},
	}
}

// getEnvIntOrDefault obtiene una variable de entorno como entero con valor por defecto
func getEnvIntOrDefault(key string, defaultValue int) int {
	if value := os.Getenv(key); value != "" {
		if intValue, err := strconv.Atoi(value); err == nil {
			return intValue
		}
	}
	return defaultValue
}
