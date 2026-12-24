-- name: CreateUser :one
INSERT INTO users (organization_id, name, email, pin_hash, is_owner)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;

-- name: GetUser :one
SELECT * FROM users
WHERE id = $1;

-- name: GetUserByEmail :one
SELECT * FROM users
WHERE lower(email) = lower(sqlc.arg(email))
LIMIT 1;

-- name: ListUsersByOrganization :many
SELECT * FROM users
WHERE organization_id = $1
ORDER BY is_owner DESC, name, id;

-- name: UpdateUser :one
UPDATE users
SET name = $2, email = $3, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: UpdateUserPIN :one
UPDATE users
SET pin_hash = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: SetUserActive :one
UPDATE users
SET active = $2, updated_at = now()
WHERE id = $1
RETURNING *;

-- name: DeleteStaffUser :exec
DELETE FROM users
WHERE id = $1 AND organization_id = $2 AND is_owner = FALSE;

-- name: CountUsersByOrganization :one
SELECT count(*)::bigint FROM users WHERE organization_id = $1;

-- name: CreateSession :exec
INSERT INTO sessions (token_hash, user_id, expires_at)
VALUES ($1, $2, $3);

-- name: GetSessionUser :one
SELECT sqlc.embed(users), sessions.expires_at
FROM sessions
JOIN users ON users.id = sessions.user_id
WHERE sessions.token_hash = $1 AND sessions.expires_at > now();

-- name: DeleteSession :exec
DELETE FROM sessions WHERE token_hash = $1;

-- name: DeleteExpiredSessions :exec
DELETE FROM sessions WHERE expires_at <= now();

-- name: CreateMembership :exec
INSERT INTO restaurant_memberships (user_id, restaurant_id, role)
VALUES ($1, $2, $3)
ON CONFLICT (user_id, restaurant_id) DO UPDATE SET role = EXCLUDED.role;

-- name: DeleteMembershipsForUser :exec
DELETE FROM restaurant_memberships WHERE user_id = $1;

-- name: DeleteMembership :exec
DELETE FROM restaurant_memberships WHERE user_id = $1 AND restaurant_id = $2;

-- name: GetMembershipRole :one
SELECT role FROM restaurant_memberships
WHERE user_id = $1 AND restaurant_id = $2;

-- name: ListMembershipsByUser :many
SELECT m.restaurant_id, m.role, r.name AS restaurant_name, r.archived_at
FROM restaurant_memberships m
JOIN restaurants r ON r.id = m.restaurant_id
WHERE m.user_id = $1
ORDER BY r.name;

-- name: ListMembershipsByRestaurant :many
SELECT m.user_id, m.role, u.name AS user_name, u.email, u.active, u.is_owner
FROM restaurant_memberships m
JOIN users u ON u.id = m.user_id
WHERE m.restaurant_id = $1
ORDER BY u.name;

-- name: ListMembershipsByOrganization :many
SELECT m.user_id, m.restaurant_id, m.role
FROM restaurant_memberships m
JOIN users u ON u.id = m.user_id
WHERE u.organization_id = $1
ORDER BY m.user_id, m.restaurant_id;
