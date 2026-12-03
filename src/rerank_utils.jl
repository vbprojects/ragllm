function rerank(query, candidates, score_pairs, k)
    scores = score_pairs([(query, text) for text in candidates])
    length(scores) == length(candidates) || error("Expected one score per passage")
    return candidates[partialsortperm(scores, 1:min(k, length(scores)); rev=true)]
end
