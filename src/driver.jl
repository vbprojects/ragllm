using Arrow
using PythonCall

include("document_utils.jl")
include("query_utils.jl")
include("rerank_utils.jl")
include("chat_utils.jl")
include("llamacpp_interface.jl")
include("sentencetransformer_interface.jl")

function run_query(question, config_path)
    config = pyconvert(Dict{String,Any}, pyimport("yaml").safe_load(read(config_path, String)))
    path(key) = normpath(joinpath(dirname(abspath(config_path)), config[key]))
    chunks = chunker(get_documents(path("documents_path")), config["chunk_size"], config["overlap"])
    llama = pyimport("llama_cpp").Llama
    model = llama(model_path=path("db_embedding_path"), embedding=true, n_ctx=2048)
    embed = texts -> db_embedder(texts, model)
    database = set_vector_db(embed(getproperty.(chunks, :text)))
    store = set_arrow_store(path("arrow_storage_path"), chunks)
    scorer = cross_encoder(path("cross_encoder_path"))
    generator = llama(model_path=path("chat_model_path"), n_ctx=4096)
    return answer(question, store, database, embed, scorer, (q, p) -> chat_answer(generator, q, p))
end
