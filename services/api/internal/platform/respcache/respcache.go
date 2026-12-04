// Package respcache is a small response cache in Redis for the public price endpoints (ARCHITECTURE §4.6).
//
// It stores what a handler already built (JSON bytes) under a key the handler chooses, so the handler's own access check
// has run before a lookup and the key says everything the body depends on (language, filters, and whether the caller may
// see the paid rows): a body is never shared between callers who may see different things.
//
// Every price write bumps a generation number (Bump); a key carries the generation it was stored under, so a bump makes
// all earlier entries unreachable at once (they expire by their own TTL). A Redis error is a cache miss, never an error
// for the caller: the endpoint is just slower.
package respcache

import (
	"context"
	"strconv"
	"sync"
	"time"

	"github.com/redis/go-redis/v9"
)

// GenKey is the Redis key of the generation number.
const GenKey = "rc:gen"

// Cache looks up and stores response bodies.
type Cache interface {
	// Lookup returns the body stored under key, and a token to pass to Store if it is a miss.
	Lookup(ctx context.Context, key string) (body []byte, token string, ok bool)
	// Store keeps body under key for ttl. The token comes from Lookup, so a body built before a Bump is stored under
	// the old generation and never served after it.
	Store(ctx context.Context, token, key string, body []byte, ttl time.Duration)
}

// Redis is a Cache on Redis.
type Redis struct{ rdb *redis.Client }

// New returns a Redis cache.
func New(rdb *redis.Client) *Redis { return &Redis{rdb: rdb} }

func (r *Redis) generation(ctx context.Context) string {
	g, err := r.rdb.Get(ctx, GenKey).Result()
	if err != nil {
		return "0" // no bump yet, or Redis unreachable (then the lookup below misses as well)
	}
	return g
}

func fullKey(gen, key string) string { return "rc:" + gen + ":" + key }

// Lookup implements Cache.
func (r *Redis) Lookup(ctx context.Context, key string) ([]byte, string, bool) {
	gen := r.generation(ctx)
	b, err := r.rdb.Get(ctx, fullKey(gen, key)).Bytes()
	if err != nil {
		return nil, gen, false
	}
	return b, gen, true
}

// Store implements Cache.
func (r *Redis) Store(ctx context.Context, token, key string, body []byte, ttl time.Duration) {
	_ = r.rdb.Set(ctx, fullKey(token, key), body, ttl).Err() // a failed store only means the next request builds it again
}

// Bump makes every stored body unreachable. Called after prices are written.
func Bump(ctx context.Context, rdb *redis.Client) {
	if rdb == nil {
		return
	}
	_ = rdb.Incr(ctx, GenKey).Err()
}

// Memory is an in-process Cache for tests: it counts hits and can be bumped by hand.
type Memory struct {
	mu   sync.Mutex
	m    map[string][]byte
	gen  int
	hits int
}

// NewMemory returns an empty in-process cache.
func NewMemory() *Memory { return &Memory{m: map[string][]byte{}} }

// Hits is how many lookups found a body.
func (c *Memory) Hits() int {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.hits
}

// Lookup implements Cache.
func (c *Memory) Lookup(_ context.Context, key string) ([]byte, string, bool) {
	c.mu.Lock()
	defer c.mu.Unlock()
	g := strconv.Itoa(c.gen)
	b, ok := c.m[fullKey(g, key)]
	if ok {
		c.hits++
	}
	return b, g, ok
}

// Store implements Cache.
func (c *Memory) Store(_ context.Context, token, key string, body []byte, _ time.Duration) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.m[fullKey(token, key)] = body
}

// Bump invalidates everything.
func (c *Memory) Bump() {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.gen++
}
