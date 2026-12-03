function get_documents(path)
    isdir(path) || error("Document directory does not exist: $path")
    files = filter(p -> isfile(p) && endswith(lowercase(p), ".txt"), readdir(path; join=true))
    return [(source=basename(p), text=read(p, String)) for p in files]
end

function chunker(documents, chunk_size, overlap)
    0 <= overlap < chunk_size || throw(ArgumentError("require 0 <= overlap < chunk_size"))
    chunks = NamedTuple{(:source, :text),Tuple{String,String}}[]
    for doc in documents
        words = split(doc.text)
        for first in 1:(chunk_size-overlap):length(words)
            last = min(first+chunk_size-1, length(words))
            push!(chunks, (source=doc.source, text=join(words[first:last], " ")))
            last == length(words) && break
        end
    end
    isempty(chunks) && error("No text found in the document directory")
    return chunks
end

function set_arrow_store(path, chunks)
    directory = dirname(abspath(path))
    mkpath(directory)
    return mktemp(directory) do temporary, io
        Arrow.write(io, (source=getproperty.(chunks, :source), text=getproperty.(chunks, :text)))
        close(io)
        table = Arrow.Table(temporary)
        Base.Filesystem.rename(temporary, path)
        return table
    end
end
