# Pgvector with books database

Project shows creating PostgreSQL database from a books dataset from Goodreads ([Hugging Face source](https://huggingface.co/datasets/adriannulls/goodreads_books)), installing pgvector extension, generating vector embeddings locally with `BAAI/bge-small-en-v1.5` model, creating vector indexes, and doing queries involving vectors.

## Set up the project

Copy `.env.example` to `.env`. Configure `DATABASE_URL` if needed. Run the
Postgres database in the docker.

```bash
docker compose up -d --wait
```

Run the `01_schema.sql` script to install pgvector extension and create database tables.

Install uv dependencies and activate the python virtual environment.

```bash
uv sync
source .venv/bin/activate
```

Run the importer (only once as it appends rows), which imports the dataset from
Hugging Face repository. The next script then creates embeddings for titles in
English that have no embedding yet in the database. It uses locally running `BAAI/bge-base-en-v1.5` embedding model. 

```bash
uv run scripts/load_dataset.py
uv run scripts/generate_embeddings.py
```

### Natural language search

Use the next command to save two example prompts or supply own English text. The
generated embeddings can be used to search the database using natural language.

```bash
uv run scripts/generate_queries.py
uv run scripts/generate_queries.py "An astronaut stranded on Mars"
```

## Run the examples

Open SQL scripts in `./sql` folder in a SQL client.

