function unit_embedding(values)
    magnitude = sqrt(sum(abs2, values))
    isfinite(magnitude) && magnitude > 0 || error("Expected a finite, nonzero embedding")
    return values ./ magnitude
end

set_vector_db(embeddings) = hcat(unit_embedding.(embeddings)...)

function retrieve(store, database, embedding, k)
    scores = vec(transpose(database) * unit_embedding(embedding))
    return [String(store.text[i]) for i in partialsortperm(scores, 1:min(k, length(scores)); rev=true)]
end
