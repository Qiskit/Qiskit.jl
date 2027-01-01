# Generate the `LibQiskit` module in `lib/LibQiskit.jl` from
# `lib/LibQiskitUnchecked.jl`.
#
# `gen/generator.jl` runs this pass after Clang.jl.  It can also be run on its
# own, from the `gen` environment:
#
#     julia --project=gen gen/checked.jl
#
# The module holds one wrapper per C function that returns `QkExitCode`.  Each
# wrapper turns a failing exit code into an exception.  If the C function has an
# `error::Ptr{Ptr{Cchar}}` out-parameter, the wrapper drops it from its own
# signature and puts the message it receives into the exception.  Every other
# public name of `LibQiskitUnchecked` is re-exported unchanged, so these rules
# are the whole of the checked layer's contract.  The re-exports are listed
# explicitly, not produced by `@eval`, so that static tooling can see them.
#
# The exception messages come from the documentation of the `QkExitCode` values
# in `qiskit/types.h`.

const UNCHECKED_PATH = joinpath(@__DIR__, "..", "lib", "LibQiskitUnchecked.jl")
const CHECKED_PATH = joinpath(@__DIR__, "..", "lib", "LibQiskit.jl")

# `LibQiskitUnchecked` exports the names with these prefixes (see
# `export_symbol_prefixes` in `gen/generator.toml`).
const PUBLIC_PREFIXES = ("Qk", "qk_", "QISKIT_")

const ERROR_ARG_TYPE = :(Ptr{Ptr{Cchar}})

# Names the generated bodies use for their own locals.
const RESERVED_NAMES = (:exit_code, :error_ref)

struct CFunction
    name::Symbol
    args::Vector{Symbol}
    arg_types::Vector{Any}
    return_type::Any
end

# Find the `@ccall` expression in a generated function body.
function find_ccall(body::Expr)
    for ex in body.args
        if ex isa Expr && ex.head === :macrocall && ex.args[1] === Symbol("@ccall")
            return ex.args[end]
        end
    end
    error("no @ccall found in function body: $body")
end

# Turn `function f(a, b) @ccall libqiskit.f(a::A, b::B)::R end` into a `CFunction`.
function parse_cfunction(ex::Expr)::CFunction
    signature, body = ex.args
    name = signature.args[1]
    ccall_ex = find_ccall(body)
    ccall_ex.head === :(::) || error("unexpected @ccall form for $name")
    call, return_type = ccall_ex.args
    args = Symbol[]
    arg_types = Any[]
    for arg in call.args[2:end]
        (arg isa Expr && arg.head === :(::)) ||
            error("unexpected @ccall argument $arg for $name (variadic?)")
        push!(args, arg.args[1])
        push!(arg_types, arg.args[2])
    end
    args == signature.args[2:end] || error("argument mismatch in $name")
    CFunction(name, args, arg_types, return_type)
end

function module_body(path::AbstractString)::Vector{Any}
    toplevel = Meta.parseall(read(path, String))
    modules = filter(ex -> ex isa Expr && ex.head === :module, toplevel.args)
    length(modules) == 1 || error("expected exactly one module in $path")
    modules[1].args[3].args
end

function collect_cfunctions(body)::Vector{CFunction}
    functions = CFunction[]
    for ex in body
        ex isa Expr && ex.head === :function || continue
        name = ex.args[1].args[1]
        # Skip the `Base.getproperty` methods generated for C unions.
        name isa Symbol && startswith(string(name), "qk_") || continue
        push!(functions, parse_cfunction(ex))
    end
    functions
end

# The name a `struct` definition binds, given its `Name`, `Name <: Super` or
# `Name{T}` header.
function struct_name(header)::Symbol
    header isa Symbol && return header
    header isa Expr && header.head in (:<:, :curly) && return struct_name(header.args[1])
    error("unexpected struct header $header")
end

# Every public name `LibQiskitUnchecked` defines, in source order.  Stop on a
# top-level form not seen before, so that a name is never silently missed.
function collect_public_names(body)::Vector{Symbol}
    names = Symbol[]
    for ex in body
        ex isa Expr || continue
        if ex.head === :function
            name = ex.args[1].args[1]
            name isa Symbol && push!(names, name)
        elseif ex.head === :struct
            push!(names, struct_name(ex.args[2]))
        elseif ex.head === :const
            push!(names, ex.args[1].args[1])
        elseif ex.head === :macrocall && ex.args[1] === Symbol("@cenum")
            header = ex.args[3]
            push!(names, header isa Expr ? header.args[1] : header)
            for value in ex.args[4].args
                value isa LineNumberNode && continue
                push!(names, value isa Expr ? value.args[1] : value)
            end
        elseif !(ex.head in (:using, :export, :for))
            error("unexpected top-level form in LibQiskitUnchecked: $(ex.head)")
        end
    end
    filter(n -> any(p -> startswith(string(n), p), PUBLIC_PREFIXES), unique(names))
end

# The rules below rely on every `Ptr{Ptr{Cchar}}` argument being an `error`
# out-parameter of a function that returns `QkExitCode`.  Stop if a new header
# breaks that convention, so that the generator never guesses.
function validate(fn::CFunction)
    for (arg, type) in zip(fn.args, fn.arg_types)
        arg in RESERVED_NAMES && error("$(fn.name) has an argument named $arg")
        if type == ERROR_ARG_TYPE
            arg === :error ||
                error("$(fn.name) has a Ptr{Ptr{Cchar}} argument named $arg, not error")
            fn.return_type === :QkExitCode ||
                error("$(fn.name) has an error argument but does not return QkExitCode")
        end
    end
end

is_error_arg(fn::CFunction, i::Integer) =
    fn.args[i] === :error && fn.arg_types[i] == ERROR_ARG_TYPE

function emit_wrapper(io::IO, fn::CFunction)
    error_index = findfirst(i -> is_error_arg(fn, i), eachindex(fn.args))
    outer_args = [a for (i, a) in enumerate(fn.args) if i != error_index]
    inner_args = [i == error_index ? :error_ref : a for (i, a) in enumerate(fn.args)]
    println(io, "function $(fn.name)($(join(outer_args, ", ")))")
    if error_index === nothing
        println(
            io,
            "    check_exit_code(LibQiskitUnchecked.$(fn.name)($(join(inner_args, ", "))))",
        )
    else
        println(io, "    error_ref = Ref{Ptr{Cchar}}(C_NULL)")
        println(
            io,
            "    exit_code = LibQiskitUnchecked.$(fn.name)($(join(inner_args, ", ")))",
        )
        println(io, "    try")
        println(io, "        check_exit_code(exit_code, error_ref[])")
        println(io, "    finally")
        println(io, "        LibQiskitUnchecked.qk_str_free(error_ref[])")
        println(io, "    end")
    end
    println(io, "    return nothing")
    println(io, "end")
    println(io)
end

# The values of the `@cenum` named `name`, in source order.
function cenum_values(body, name::Symbol)::Vector{Symbol}
    for ex in body
        ex isa Expr && ex.head === :macrocall && ex.args[1] === Symbol("@cenum") ||
            continue
        header = ex.args[3]
        (header isa Expr ? header.args[1] : header) === name || continue
        return [
            value isa Expr ? value.args[1] : value for
            value in ex.args[4].args if !(value isa LineNumberNode)
        ]
    end
    error("no @cenum $name")
end

# Map each `QkExitCode` value other than success to the comment that documents it
# in `qiskit/types.h`.  RST double backticks become single, and a final period is
# added where the header omits it.  Stop if a value has no comment, so that a new
# exit code never goes undescribed, or if its comment uses markup that would reach
# users verbatim.
function collect_exit_code_messages(
    types_header::AbstractString,
)::Vector{Pair{Symbol,String}}
    source = read(types_header, String)
    # `[^{;]` keeps a forward declaration from matching the next enum's body.
    m = match(r"enum QkExitCode\b[^{;]*\{(.*?)\};"s, source)
    m === nothing && error("no enum QkExitCode in $types_header")
    messages = Pair{Symbol,String}[]
    comment = String[]
    for line in split(m.captures[1], '\n')
        line = strip(line)
        if (v = match(r"^(QkExitCode_\w+)\s*=", line)) !== nothing
            name = Symbol(v.captures[1])
            isempty(comment) && error(
                "$name has no comment in $types_header, " *
                "or its comment is not a multi-line /** ... */ block",
            )
            if name !== :QkExitCode_Success
                message = replace(join(comment, " "), "``" => "`")
                occursin(r":\w+:`", message) &&
                    error("the comment on $name uses an RST role: $message")
                endswith(message, r"[.!?]") || (message *= ".")
                push!(messages, name => message)
            end
            empty!(comment)
        elseif startswith(line, "*") && !startswith(line, "*/")
            text = strip(lstrip(line, '*'))
            isempty(text) || push!(comment, text)
        end
    end
    messages
end

function emit_exit_code_messages(io::IO, messages)
    println(io, "# The documentation of each exit code in `qiskit/types.h`.")
    println(io, "const _EXIT_CODE_MESSAGES = Dict{QkExitCode,String}(")
    for (name, message) in messages
        println(io, "    $name => $(repr(message)),")
    end
    println(io, ")")
end

function generate_checked(
    types_header::AbstractString;
    input::AbstractString=UNCHECKED_PATH,
    output::AbstractString=CHECKED_PATH,
)
    body = module_body(input)
    functions = collect_cfunctions(body)
    foreach(validate, functions)
    wrapped = filter(fn -> fn.return_type === :QkExitCode, functions)
    wrapped_names = Set(fn.name for fn in wrapped)
    public_names = collect_public_names(body)
    reexported = filter(n -> !(n in wrapped_names), public_names)
    messages = collect_exit_code_messages(types_header)
    # Clang.jl and this parser read the same enum.  A disagreement means one of
    # them misread the header.
    expected = filter(!=(:QkExitCode_Success), cenum_values(body, :QkExitCode))
    first.(messages) == expected || error(
        "the QkExitCode values in $types_header do not match LibQiskitUnchecked: " *
        "$(first.(messages)) vs $expected",
    )
    open(output, "w") do io
        println(
            io,
            "# This file is generated by gen/checked.jl from LibQiskitUnchecked.jl.  Do not edit.",
        )
        println(io)
        println(io, "module LibQiskit")
        println(io)
        println(io, "import ..LibQiskitUnchecked")
        println(io, "import ..LibQiskitUnchecked:")
        println(io, "    ", join(reexported, ",\n    "))
        println(io)
        emit_exit_code_messages(io, messages)
        println(io)
        println(io, "include(joinpath(@__DIR__, \"..\", \"src\", \"exit_code.jl\"))")
        println(io)
        for fn in wrapped
            emit_wrapper(io, fn)
        end
        println(io, "export ", join(public_names, ",\n    "))
        println(io)
        println(io, "end # module LibQiskit")
    end
    println(
        "Wrote $(length(wrapped)) checked wrappers and $(length(reexported)) re-exports " *
        "to $(normpath(output))",
    )
end

if abspath(PROGRAM_FILE) == @__FILE__
    using Qiskit_jll
    generate_checked(joinpath(Qiskit_jll.artifact_dir, "include", "qiskit", "types.h"))
end
