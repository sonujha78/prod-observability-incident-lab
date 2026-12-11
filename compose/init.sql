CREATE TABLE items (id SERIAL PRIMARY KEY, name TEXT NOT NULL);
INSERT INTO items (name) SELECT 'item-' || g FROM generate_series(1, 100) g;
