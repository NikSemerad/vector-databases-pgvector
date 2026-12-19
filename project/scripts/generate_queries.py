import os
import sys

import psycopg
from dotenv import load_dotenv
from utils import get_device
from pgvector.psycopg import register_vector
from sentence_transformers import SentenceTransformer

load_dotenv()

model_name = os.environ["MODEL_NAME"]
database_url = os.environ["DATABASE_URL"]

EXAMPLES = [
    "A detective investigates a murder on a train.",
    "A young wizard beginning his journey in a school of witchcraft.",
    "Science fiction"
]


def main():
    prompts = sys.argv[1:] or EXAMPLES
    model = SentenceTransformer(
        model_name,
        device=get_device()
    )

    embeddings = model.encode(
        prompts,
        prompt="Represent this sentence for searching relevant passages: ",
        convert_to_numpy=True,
    )

    with psycopg.connect(database_url) as connection:
        register_vector(connection)
        with connection.cursor() as cursor:
            cursor.executemany(
                """
                INSERT INTO search_queries (prompt, embedding)
                VALUES (%s, %s)
                """,
                zip(prompts, embeddings),
            )
    print(f"Saved {len(prompts)} search prompts.")


if __name__ == "__main__":
    main()
