-- +goose Up
ALTER TABLE restaurant_memberships DROP CONSTRAINT restaurant_memberships_role_check;
ALTER TABLE restaurant_memberships
    ADD CONSTRAINT restaurant_memberships_role_check
        CHECK (role IN ('owner', 'manager', 'waiter', 'cashier', 'kitchen', 'bar', 'kiosk'));

-- +goose Down
ALTER TABLE restaurant_memberships DROP CONSTRAINT restaurant_memberships_role_check;
ALTER TABLE restaurant_memberships
    ADD CONSTRAINT restaurant_memberships_role_check
        CHECK (role IN ('owner', 'manager', 'waiter', 'cashier', 'kitchen', 'bar'));
