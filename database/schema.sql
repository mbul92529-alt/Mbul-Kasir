CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TABLE stores (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 name TEXT NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE users (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 store_id UUID REFERENCES stores(id),
 store_name TEXT NOT NULL,
 name TEXT NOT NULL,
 email TEXT UNIQUE NOT NULL,
 password_hash TEXT NOT NULL,
 role TEXT NOT NULL CHECK(role IN ('owner','admin','supervisor','cashier','warehouse')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
-- Provision a store for each registered owner in production before inserting the user.
CREATE TABLE products (
 id BIGSERIAL PRIMARY KEY,
 store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
 name TEXT NOT NULL, sku TEXT NOT NULL, category TEXT NOT NULL DEFAULT 'Umum',
 price NUMERIC(14,2) NOT NULL CHECK(price>=0),
 cost NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK(cost>=0),
 stock INTEGER NOT NULL DEFAULT 0 CHECK(stock>=0),
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
 UNIQUE(store_id,sku)
);
CREATE TABLE customers (
 id BIGSERIAL PRIMARY KEY, store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
 name TEXT NOT NULL, phone TEXT, email TEXT, points INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE suppliers (
 id BIGSERIAL PRIMARY KEY, store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
 name TEXT NOT NULL, phone TEXT, email TEXT, address TEXT
);
CREATE TABLE transactions (
 id BIGSERIAL PRIMARY KEY, store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
 invoice TEXT NOT NULL, customer_name TEXT NOT NULL DEFAULT 'Pelanggan Umum',
 payment_method TEXT NOT NULL, subtotal NUMERIC(14,2) NOT NULL,
 discount NUMERIC(14,2) NOT NULL DEFAULT 0, total NUMERIC(14,2) NOT NULL,
 estimated_profit NUMERIC(14,2) NOT NULL DEFAULT 0,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), UNIQUE(store_id,invoice)
);
CREATE TABLE transaction_items (
 id BIGSERIAL PRIMARY KEY, transaction_id BIGINT NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
 product_id BIGINT REFERENCES products(id) ON DELETE SET NULL, product_name TEXT NOT NULL,
 qty INTEGER NOT NULL CHECK(qty>0), unit_price NUMERIC(14,2) NOT NULL, unit_cost NUMERIC(14,2) NOT NULL
);
CREATE TABLE stock_movements (
 id BIGSERIAL PRIMARY KEY, store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
 product_id BIGINT NOT NULL REFERENCES products(id), movement_type TEXT NOT NULL CHECK(movement_type IN ('in','out','adjustment')),
 qty INTEGER NOT NULL, note TEXT, created_by UUID REFERENCES users(id), created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE audit_logs (
 id BIGSERIAL PRIMARY KEY, store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
 user_id UUID REFERENCES users(id), action TEXT NOT NULL, entity TEXT, entity_id TEXT,
 metadata JSONB, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_products_store ON products(store_id);
CREATE INDEX idx_transactions_store_date ON transactions(store_id,created_at DESC);
CREATE INDEX idx_stock_movements_store_date ON stock_movements(store_id,created_at DESC);
