-- Create schemas
CREATE SCHEMA IF NOT EXISTS users;
CREATE SCHEMA IF NOT EXISTS documents;
CREATE SCHEMA IF NOT EXISTS query_logs;

-- Users schema tables
CREATE TABLE users.users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'USER',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_email ON users.users(email);
CREATE INDEX idx_users_username ON users.users(username);

-- Documents schema tables
CREATE TABLE documents.documents (
    id SERIAL PRIMARY KEY,
    document_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(255),
    user_id INTEGER NOT NULL REFERENCES users.users(id),
    document_type VARCHAR(50) DEFAULT 'PDF',
    file_size BIGINT,
    page_count INTEGER,
    upload_status VARCHAR(50) DEFAULT 'PENDING',
    processing_status VARCHAR(50) DEFAULT 'NOT_STARTED',
    total_chunks INTEGER DEFAULT 0,
    processed_chunks INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_documents_user_id ON documents.documents(user_id);
CREATE INDEX idx_documents_status ON documents.documents(processing_status);

CREATE TABLE documents.chunks (
    id SERIAL PRIMARY KEY,
    document_id INTEGER NOT NULL REFERENCES documents.documents(id) ON DELETE CASCADE,
    chunk_sequence INTEGER NOT NULL,
    content TEXT NOT NULL,
    embedding_status VARCHAR(50) DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_chunks_document_id ON documents.chunks(document_id);
CREATE INDEX idx_chunks_status ON documents.chunks(embedding_status);

-- Query logs schema tables
CREATE TABLE query_logs.queries (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users.users(id),
    query_text TEXT NOT NULL,
    response_text TEXT,
    retrieval_latency_ms BIGINT,
    embedding_latency_ms BIGINT,
    llm_latency_ms BIGINT,
    total_latency_ms BIGINT,
    tokens_used INTEGER,
    model_used VARCHAR(100) DEFAULT 'gpt-4',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_queries_user_id ON query_logs.queries(user_id);
CREATE INDEX idx_queries_created_at ON query_logs.queries(created_at);

CREATE TABLE query_logs.retrieved_documents (
    id SERIAL PRIMARY KEY,
    query_id INTEGER NOT NULL REFERENCES query_logs.queries(id) ON DELETE CASCADE,
    chunk_id INTEGER NOT NULL,
    relevance_score FLOAT,
    rank_position INTEGER
);

CREATE INDEX idx_retrieved_docs_query_id ON query_logs.retrieved_documents(query_id);

-- Analytics table
CREATE TABLE query_logs.analytics (
    id SERIAL PRIMARY KEY,
    metric_name VARCHAR(100) NOT NULL,
    metric_value FLOAT,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Seed admin user (password: admin123)
INSERT INTO users.users (username, email, password_hash, role, is_active)
VALUES (
    'admin',
    'admin@aicopilot.com',
    '$2a$10$Rk9bL6U5iQ8vU9Z1c7K1uO3G6H5i4J9k0L1M2n3O4P5Q6r7S8t9U',
    'ADMIN',
    true
);
