import os

import polars as pl
import psycopg
from dotenv import load_dotenv

from inspect_dataset import load_dataset

load_dotenv()

database_url = os.environ["DATABASE_URL"]


def copy_books(connection: psycopg.Connection, dataset: pl.DataFrame) -> int:
    books = dataset.select(
        "title",
        "author",
        "description",
        "language",
        "rating",
        pl.col("numRatings").cast(pl.Int32).alias("rating_count"),
        pl.col("pages").str.strip_chars().str.strip_suffix(" page").cast(pl.Int32),
    )

    with (
        connection.cursor() as cursor,
        cursor.copy(
            "COPY books (title, author, description, language, rating, rating_count, pages) "
            "FROM STDIN"
        ) as copy,
    ):
        for book in books.iter_rows():
            copy.write_row(book)

    return books.height


def main() -> None:
    dataset = load_dataset()

    with psycopg.connect(database_url) as connection:
        count = copy_books(connection, dataset)

    print(f"Loaded {count:,} books into PostgreSQL.")


if __name__ == "__main__":
    main()
