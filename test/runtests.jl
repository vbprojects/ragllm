using Test
include("../src/document_utils.jl")
include("../src/query_utils.jl")
include("../src/rerank_utils.jl")
include("../src/chat_utils.jl")

@testset "local retrieval pipeline" begin
    mktempdir() do dir
        write(joinpath(dir, "oxygen.txt"), "first second third fourth")
        docs = get_documents(dir)
        chunks = chunker(docs, 3, 1)
        @test getproperty.(chunks, :text) == ["first second third", "third fourth"]
        @test_throws ArgumentError chunker(docs, 3, 3)
        store = (text=getproperty.(chunks, :text),)
        db = set_vector_db([[0., 2.], [3., 0.]])
        @test retrieve(store, db, [1., 0.], 1) == ["third fourth"]
        response = answer("question", store, db, _ -> [[1., 0.]], _ -> [0., 1.],
                          (_, passages) -> only(passages); passages=1)
        @test response == "first second third"
        @test size(set_vector_db([[1., 0.]])) == (2, 1)
    end
end
