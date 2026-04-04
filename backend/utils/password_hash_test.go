package utils

import (
	"testing"

	"github.com/stretchr/testify/assert"
)

func TestHashPassword(t *testing.T) {
	hash, err := HashPassword("mysecretpassword")
	assert.NoError(t, err)
	assert.NotEmpty(t, hash)
	assert.NotEqual(t, "mysecretpassword", hash)
	assert.Contains(t, hash, "$2a$") // bcrypt prefix
}

func TestHashPasswordDifferentInputs(t *testing.T) {
	hash1, err1 := HashPassword("password1")
	hash2, err2 := HashPassword("password2")
	assert.NoError(t, err1)
	assert.NoError(t, err2)
	assert.NotEqual(t, hash1, hash2) // Different passwords produce different hashes
}

func TestVerifyPasswordCorrect(t *testing.T) {
	password := "testpassword123"
	hash, err := HashPassword(password)
	assert.NoError(t, err)

	err = VerifyPassword(hash, password)
	assert.NoError(t, err)
}

func TestVerifyPasswordIncorrect(t *testing.T) {
	hash, err := HashPassword("correctpassword")
	assert.NoError(t, err)

	err = VerifyPassword(hash, "wrongpassword")
	assert.Error(t, err)
}

func TestHashPasswordEmptyString(t *testing.T) {
	hash, err := HashPassword("")
	assert.NoError(t, err)
	assert.NotEmpty(t, hash)
}

func TestVerifyPasswordEmptyAgainstHash(t *testing.T) {
	hash, _ := HashPassword("something")
	err := VerifyPassword(hash, "")
	assert.Error(t, err)
}
