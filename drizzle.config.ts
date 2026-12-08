import 'dotenv/config';
import { defineConfig } from 'drizzle-kit';

const url = process.env.DATABASE_URL || process.env.POSTGRES_URL;
if (!url) throw new Error('Renseignez DATABASE_URL pour les opérations PostgreSQL.');
export default defineConfig({
  dialect: 'postgresql', schema: './src/db/schema.ts', out: './drizzle',
  dbCredentials: { url },
});
