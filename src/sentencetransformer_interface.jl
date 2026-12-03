function cross_encoder(path)
    model = pyimport("sentence_transformers").CrossEncoder(path)
    return pairs -> pyconvert(Vector{Float32}, model.predict(pylist(pairs)))
end
