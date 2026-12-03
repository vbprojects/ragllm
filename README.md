# ragllm

Ask questions about local plain-text documents. Julia splits each file into overlapping word windows, embeds the passages with llama.cpp, and writes the passage text and source filenames to Arrow. Each query searches the in-memory cosine index, reranks up to 30 matches with a cross-encoder, and passes the best three passages to a local chat model.

## Run the demo

From the repository root, use Julia 1.9.4 and a Python 3.11 virtual environment. The following commands use a POSIX shell.

```sh
python3.11 -m venv .venv
.venv/bin/pip install llama-cpp-python sentence-transformers pyyaml
export JULIA_CONDAPKG_BACKEND=Null
export JULIA_PYTHONCALL_EXE="$PWD/.venv/bin/python"
julia --project=ragllm -e 'using Pkg; Pkg.instantiate()'
```

Set the three model paths in `config.yaml` to a pooled sentence-embedding GGUF, a local Sentence Transformers cross-encoder directory, and an instruction-tuned GGUF with a supported chat template. The example config gives the expected model names. Place UTF-8 `.txt` files directly in `documents/` or change `documents_path`. Relative paths resolve from the config file.

```sh
julia --project=ragllm demo.jl "Who isolated oxygen?"
```

Each invocation rebuilds the index and replaces the configured Arrow file. Chunk size and overlap count whitespace-separated words. Reduce chunk size if your documents exceed a model's token budget.

Run the retrieval tests without model files or Python packages with `julia test/runtests.jl`.

<img src="./assets/process_graph.svg" alt="Document ingestion, retrieval, reranking and chat pipeline">
