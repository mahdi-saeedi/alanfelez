package api

import (
	"context"
	"encoding/json"
	"fmt"
	"sync"
	"time"

	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

// Admin tools that watch (owner, 2026-12-10): the audit log page and the sms.ir credit card on the dashboard.
// (The stale-price banner needs no endpoint: /v1/admin/sources already says which source is stale.)

// SmsCreditFunc reads the credit left at the SMS provider, in the provider's unit.
type SmsCreditFunc func(ctx context.Context) (float64, error)

// WithSmsCredit tells the admin dashboard how to read the SMS credit (default: not available).
func WithSmsCredit(f SmsCreditFunc) Option { return func(s *Server) { s.smsCredit = f } }

// creditCache keeps the last answer for a minute, so a busy dashboard doesn't ask sms.ir on every load.
type creditCache struct {
	mu     sync.Mutex
	at     time.Time
	credit float64
	err    string
}

var smsCreditCache creditCache

// AdminSmsCredit says how much credit the SMS provider has left (staff).
func (s *Server) AdminSmsCredit(ctx context.Context, _ AdminSmsCreditRequestObject) (AdminSmsCreditResponseObject, error) {
	if _, pr := requireRoles(ctx, rolesRead...); pr != nil {
		return fail[AdminSmsCreditdefaultApplicationProblemPlusJSONResponse](*pr), nil
	}
	if s.smsCredit == nil {
		return AdminSmsCredit200JSONResponse{Configured: false}, nil
	}
	c := &smsCreditCache
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.at.IsZero() || s.now().Sub(c.at) > time.Minute {
		v, err := s.smsCredit(ctx)
		c.at, c.credit, c.err = s.now(), v, ""
		if err != nil {
			c.err = "sms.ir did not give the credit"
			s.log.Warn("sms credit", "err", err)
		}
	}
	at := c.at.UTC()
	out := AdminSmsCredit200JSONResponse{Configured: true, CheckedAt: &at}
	if c.err != "" {
		out.Error = &c.err
	} else {
		v := c.credit
		out.Credit = &v
	}
	return out, nil
}

// AdminAuditLog is a page of the audit log (admin only).
func (s *Server) AdminAuditLog(ctx context.Context, req AdminAuditLogRequestObject) (AdminAuditLogResponseObject, error) {
	type bad = AdminAuditLogdefaultApplicationProblemPlusJSONResponse
	if _, pr := requireRoles(ctx, rolesGrantAccess...); pr != nil {
		return fail[bad](*pr), nil
	}
	from, to, ok := dayRange(req.Params.From, req.Params.To)
	if !ok {
		return fail[bad](badRequest(ctx, "from must not be after to")), nil
	}
	limit, offset := 100, 0
	if req.Params.Limit != nil {
		limit = min(max(*req.Params.Limit, 1), 500)
	}
	if req.Params.Offset != nil {
		offset = max(*req.Params.Offset, 0)
	}
	rows, err := s.q.AuditLogPage(ctx, dbq.AuditLogPageParams{
		FromDay: pgDate(from), ToDay: pgDate(to), Actor: str(req.Params.Actor), Action: str(req.Params.Action),
		Lim: int32(limit), Off: int32(offset), //nolint:gosec // bounded above
	})
	if err != nil {
		return nil, fmt.Errorf("audit log: %w", err)
	}
	out := AdminAuditLog200JSONResponse{Items: make([]AuditEntry, 0, len(rows))}
	for _, r := range rows {
		out.Total = r.Total
		data := map[string]any{}
		_ = json.Unmarshal(r.Data, &data)
		e := AuditEntry{Id: r.ID, At: r.At.Time.UTC(), ActorName: r.ActorName, Action: r.Action, Entity: r.Entity, Data: data}
		if r.EntityID != "" {
			e.EntityId = strp(r.EntityID)
		}
		out.Items = append(out.Items, e)
	}
	return out, nil
}
