package models

// User representa un usuario en el sistema
type User struct {
	ID int `json:"id"`
	// En el futuro se pueden agregar más campos como:
	// Name     string    `json:"name"`
	// Email    string    `json:"email"`
	// CreatedAt time.Time `json:"created_at"`
}
