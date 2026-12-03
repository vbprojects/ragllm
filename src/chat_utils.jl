function answer(question, store, database, embed, score_pairs, chat; candidates=30, passages=3)
    isempty(strip(question)) && throw(ArgumentError("Provide a question"))
    candidates > 0 && passages > 0 || throw(ArgumentError("Retrieval limits must be positive"))
    matches = retrieve(store, database, only(embed([question])), candidates)
    return chat(question, rerank(question, matches, score_pairs, passages))
end
