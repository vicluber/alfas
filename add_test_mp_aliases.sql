-- Add test MercadoPago aliases to all people who don't have one
-- This generates unique aliases in the format: test.persona.{id}
-- These are for testing purposes only
-- PostgreSQL compatible syntax

UPDATE people
SET mp_alias = 'test.persona.' || id
WHERE mp_alias IS NULL OR mp_alias = '';

-- Verify the update
SELECT COUNT(*) as people_with_alias FROM people WHERE mp_alias IS NOT NULL AND mp_alias != '';
