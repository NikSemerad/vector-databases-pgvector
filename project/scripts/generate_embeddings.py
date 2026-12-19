import os
import time

import psycopg
from dotenv import load_dotenv
from utils import get_device

from pgvector.psycopg import register_vector
from sentence_transformers import SentenceTransformer

load_dotenv()

model_name = os.environ["MODEL_NAME"]
database_url = os.environ["DATABASE_URL"]

FETCH_SIZE = 512
BATCH_SIZE = 16


def main():
    device = get_device()

    print(f"Model: {model_name}")
    print(f"Device: {device}")

    model = SentenceTransformer(
        model_name,
        device=device,
    )

    processed = 0
    started = time.monotonic()

    with psycopg.connect(database_url) as connection:
        register_vector(connection)
        connection.commit()

        while True:
            # Fetch portion of entries from the database, the embedding model supports only english
            books = connection.execute(
                """
                SELECT id, description
                FROM books
                WHERE embedding IS NULL
                  AND description IS NOT NULL
                  AND LENGTH(TRIM(description)) > 0
                  AND language = 'English'
                ORDER BY id
                LIMIT %s
                """,
                (FETCH_SIZE,),
            ).fetchall()

            connection.commit()

            if not books:
                break

            # Get only descriptions columns
            descriptions = [
                book[1] for book in books
            ]

            # Creates embeddings from descriptions
            embeddings = model.encode(
                descriptions,
                prompt="Represent this sentence for searching relevant passages: ",
                batch_size=BATCH_SIZE,
                normalize_embeddings=False,
                convert_to_numpy=True,
            )

            updates = [
                (embedding, book[0])
                for book, embedding
                in zip(books, embeddings)
            ]

            # Update embeddings in the database
            with connection.cursor() as cursor:
                cursor.executemany(
                    """
                    UPDATE books
                    SET embedding = %s
                    WHERE id = %s
                    """,
                    updates,
                )

            connection.commit()

            processed += len(books)
            elapsed = time.monotonic() - started

            print(
                f"Processed: {processed} | "
                f"Speed: {processed / elapsed:.1f} books/s",
                flush=True,
            )

        connection.execute("ANALYZE books")
        connection.commit()

    print(f"Finished. Processed {processed} books.")


if __name__ == "__main__":
    main()
