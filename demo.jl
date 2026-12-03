include("src/driver.jl")
question = isempty(ARGS) ? "Who isolated oxygen?" : join(ARGS, " ")
println(run_query(question, joinpath(@__DIR__, "config.yaml")))
