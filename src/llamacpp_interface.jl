function db_embedder(texts, model)
    return [pyconvert(Vector{Float32}, model.create_embedding(text)["data"][0]["embedding"]) for text in texts]
end

function chat_answer(model, question, passages)
    context = join(passages, "\n\n")
    messages = [
        Dict("role"=>"system", "content"=>"Answer briefly using only the supplied passages. If they do not contain the answer, say so."),
        Dict("role"=>"user", "content"=>"Passages:\n$context\n\nQuestion: $question")
    ]
    result = model.create_chat_completion(messages=pylist(pydict.(messages)), max_tokens=200, temperature=0.0)
    return pyconvert(String, result["choices"][0]["message"]["content"])
end
