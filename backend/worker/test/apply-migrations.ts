import { applyD1Migrations, env, type D1Migration } from "cloudflare:test";

const testEnv = env as unknown as {
  DB: D1Database;
  TEST_MIGRATIONS: D1Migration[];
};

// Applies migrations 0001 and 0002 to the isolated test database.
// Safe to repeat: already-applied migrations are skipped.
await applyD1Migrations(testEnv.DB, testEnv.TEST_MIGRATIONS);