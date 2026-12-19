CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS books
(
    id           SERIAL PRIMARY KEY,
    title        TEXT,
    author       TEXT,
    description  TEXT,
    language     TEXT,
    rating       REAL,
    rating_count INTEGER,
    pages        INTEGER,
    embedding    VECTOR(384)
);

CREATE TABLE IF NOT EXISTS search_queries
(
    id        SERIAL PRIMARY KEY,
    prompt    TEXT UNIQUE,
    embedding VECTOR(384)
);
