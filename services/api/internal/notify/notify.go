// Package notify sends messages to users (SMS). Providers: "console" (writes the message to the log; local and
// staging) and "smsir" (sms.ir verify templates, smsir.go). Like the Keycloak OTP sender (ADR-0022).
package notify

import (
	"context"
	"errors"
	"log/slog"
)

// Param is one named value of a template.
type Param struct{ Name, Value string }

// Message is one SMS: Template and Params for template providers (sms.ir only sends approved templates, filling in
// the parameters), Body is the full text (the console provider and the notifications log).
type Message struct {
	Template string
	Params   []Param
	Body     string
}

// SMS sends one text message.
type SMS interface {
	Name() string
	// Send delivers m to an E.164 number and returns its cost in Rial (0 if unknown).
	Send(ctx context.Context, to string, m Message) (costRial int, err error)
}

// Console logs messages instead of sending them (local, staging). Refused in production.
type Console struct{ Log *slog.Logger }

// Name implements SMS.
func (Console) Name() string { return "console" }

// Send implements SMS.
func (c Console) Send(ctx context.Context, to string, m Message) (int, error) {
	c.Log.InfoContext(ctx, "SMS (console provider, not sent)", "to", to, "template", m.Template, "body", m.Body)
	return 0, nil
}

// Configured reports whether s can send template t: sms.ir only sends templates that have an approved id
// (SMSIR_TEMPLATES); other providers send anything. Jobs skip an unconfigured template instead of logging a failure,
// so a new SMS kind can ship before its sms.ir template is approved.
func Configured(s SMS, t string) bool {
	if c, ok := s.(interface{ Has(template string) bool }); ok {
		return c.Has(t)
	}
	return true
}

// TemporaryError marks a failed send that may work later: the provider couldn't be reached, answered with a server error
// or "too many requests", or the account is out of credit. A refusal of the message itself (a bad parameter, a template
// that isn't approved) is not temporary, and sending it again would be refused the same way.
type TemporaryError struct{ Err error }

// Error implements error.
func (e TemporaryError) Error() string { return e.Err.Error() }

// Unwrap returns the underlying error.
func (e TemporaryError) Unwrap() error { return e.Err }

// IsTemporary reports whether err (or an error it wraps) is a TemporaryError.
func IsTemporary(err error) bool {
	var t TemporaryError
	return errors.As(err, &t)
}
