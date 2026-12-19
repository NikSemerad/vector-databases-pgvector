import polars as pl
from huggingface_hub import hf_hub_download


# Enables loading dataset from Hugging Face repository
# Uses Apache Parquet format, which saves data in columns
def load_dataset() -> pl.DataFrame:
    path = hf_hub_download(
        repo_id="adriannulls/goodreads_books",
        repo_type="dataset",
        revision="refs/convert/parquet",
        filename="default/test/0000.parquet",
    )
    return pl.read_parquet(path)


if __name__ == "__main__":
    df = load_dataset()
    # Prints available columns and their data types
    print(df.columns)
    print(df.schema)
