-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Table to store document chunks with their embeddings
-- The vector dimension (1024) matches BAAI/bge-m3 output
CREATE TABLE IF NOT EXISTS chunks (
    id SERIAL PRIMARY KEY,
    content TEXT NOT NULL,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    embedding vector(1024),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index for fast similarity search using cosine distance
-- HNSW is generally better than IVFFlat for our scale
CREATE INDEX IF NOT EXISTS chunks_embedding_idx
    ON chunks
    USING hnsw (embedding vector_cosine_ops);

-- Index on metadata for filtering by article, chapter, etc.
CREATE INDEX IF NOT EXISTS chunks_metadata_idx
    ON chunks
    USING GIN (metadata);