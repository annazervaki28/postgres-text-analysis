# Full-Text Search and Text Analysis using PostgreSQL

## Description
This project focuses on managing and analyzing a large corpus of scientific documents (approximately 100,000 articles from PubMed Central) using PostgreSQL. It involves building a data pipeline to parse raw JSON data, implementing advanced Full-Text Search (FTS) using GIN indexes, and performing statistical text analysis.

Developed for the Search Engines and Text Analysis course at the University of Macedonia.

## Repository Structure
* `PP1_ics21122.pdf`: The technical report detailing the data ingestion process, query logic, and results.
* `import_data.sql`: The SQL script containing the complete pipeline: JSON validation, table schema creation, FTS vectorization, indexing, and querying.

## Project Requirements & Analyzed Queries
The project was divided into two main parts, focusing on data ingestion and text retrieval logic:

**Part A: Data Ingestion**
* Parse a raw JSON file containing ~100,000 medical articles.
* Load the data into a PostgreSQL table with the schema `docs(id, title, abstract)`.
* Implement error handling to filter out invalid/corrupted JSON objects during the insertion process.

**Part B: Full-Text Search & Analysis**
* Modify the table schema to include `tsvector` columns for the titles and abstracts.
* Create Generalized Inverted Indexes (GIN) to optimize query performance.
* **Queries 1-4:** Evaluate Boolean Search logic (OR operator) across specific fields (Title vs. Abstract vs. Both) for the terms 'rat' OR 'liver'.
* **Query 5:** Evaluate Boolean Search logic (AND operator) across the same fields for the terms 'rat' AND 'liver'.
* **Query 6:** Perform Relevance Ranking using the `ts_rank_cd` function to find and sort (in descending order) articles containing the terms 'cancer' AND 'liver' in their abstract.
* **Query 7:** Extract vocabulary statistics to find the Top 10 terms by document frequency (number of distinct documents a term appears in).
* **Query 8:** Extract vocabulary statistics to find the Top 10 terms by collection frequency (total occurrence count across the entire corpus).

## Technologies Used
* PostgreSQL
* PL/pgSQL
* JSON / JSONB Data Processing
* Full-Text Search (FTS) / GIN Indexes
