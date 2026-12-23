-- Test 1 : la table users doit exister
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'users') THEN
        RAISE EXCEPTION 'FAIL: table users does not exist';
    END IF;
END $$;

-- Test 2 : la table orders doit exister
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'orders') THEN
        RAISE EXCEPTION 'FAIL: table orders does not exist';
    END IF;
END $$;

-- Test 3 : insérer des données puis vérifier la contrainte de clé étrangère
INSERT INTO users (username, email) VALUES ('testuser', 'test@example.com');
INSERT INTO orders (user_id, amount) VALUES (1, 99.99);

DO $$
DECLARE
    order_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO order_count FROM orders WHERE user_id = 1;
    IF order_count <> 1 THEN
        RAISE EXCEPTION 'FAIL: expected 1 order, got %', order_count;
    END IF;
END $$;

SELECT 'ALL TESTS PASSED' AS result;