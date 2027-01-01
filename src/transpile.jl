# This code is part of Qiskit.
#
# (C) Copyright IBM 2025.
#
# This code is licensed under the Apache License, Version 2.0. You may
# obtain a copy of this license in the LICENSE.txt file in the root directory
# of this source tree or at http://www.apache.org/licenses/LICENSE-2.0.
#
# Any modifications or derivative works of this code must retain this
# copyright notice, and modified files need to carry a notice indicating
# that they have been altered from the originals.

"""
    TranspileOptions(; optimization_level, seed, approximation_degree)

Options for the Qiskit transpiler. Any property not passed as a keyword argument
takes the transpiler's default value. For example, `TranspileOptions(seed=42)`.

Available properties:

- `optimization_level`: the optimization level, an integer between `0` and `3`
- `seed`: the seed for the transpiler. If set to a negative number this means
  no seed will be set and the RNGs used in the transpiler will be seeded from
  system entropy.
- `approximation_degree`: a heuristic dial where `1.0` means no approximation
  (up to numerical tolerance) and `0.0` means the maximum approximation. A
  `NaN` value indicates that approximation is allowed up to the reported error
  rate for an operation in the target.
"""
mutable struct TranspileOptions
    options::QkTranspileOptions
    function TranspileOptions(;
        optimization_level::Union{Integer,Nothing}=nothing,
        seed::Union{Integer,Nothing}=nothing,
        approximation_degree::Union{Real,Nothing}=nothing,
    )
        obj = new(qk_transpiler_default_options())
        # Go through `setproperty!` so that every value is validated
        optimization_level === nothing || (obj.optimization_level = optimization_level)
        seed === nothing || (obj.seed = seed)
        approximation_degree === nothing ||
            (obj.approximation_degree = approximation_degree)
        obj
    end
end

# Deliberately omits the internal `options` field (unlike other wrappers, which
# union in `fieldnames`): it is readable but not settable, so it isn't advertised.
function Base.propertynames(::TranspileOptions; private::Bool=false)
    (:optimization_level, :seed, :approximation_degree)
end

function Base.getproperty(obj::TranspileOptions, sym::Symbol)
    if sym === :options
        getfield(obj, :options)
    elseif sym in (:optimization_level, :seed, :approximation_degree)
        getfield(getfield(obj, :options), sym)
    else
        getfield(obj, sym)
    end
end

function Base.setproperty!(obj::TranspileOptions, sym::Symbol, val)
    # There is intentionally no branch for `:options`: every mutation must go
    # through validation, because out-of-range values make the C API panic,
    # which aborts the process rather than raising a catchable exception.
    if sym === :optimization_level
        val isa Integer && !(val isa Bool) && 0 <= val <= 3 ||
            throw(ArgumentError("optimization_level must be an integer between 0 and 3."))
        setfield!(
            obj,
            :options,
            QkTranspileOptions(UInt8(val), obj.seed, obj.approximation_degree),
        )
    elseif sym === :seed
        val isa Integer && !(val isa Bool) ||
            throw(ArgumentError("seed must be an integer."))
        setfield!(
            obj,
            :options,
            QkTranspileOptions(
                obj.optimization_level,
                Int64(val),
                obj.approximation_degree,
            ),
        )
    elseif sym === :approximation_degree
        val isa Real && (isnan(val) || 0.0 <= val <= 1.0) || throw(
            ArgumentError(
                "approximation_degree must be a NaN or a value between 0.0 and 1.0.",
            ),
        )
        setfield!(
            obj,
            :options,
            QkTranspileOptions(obj.optimization_level, obj.seed, Float64(val)),
        )
    else
        throw(ArgumentError("Unknown TranspileOptions property: $sym"))
    end
    nothing
end

function Base.show(io::IO, obj::TranspileOptions)
    print(io, "TranspileOptions(optimization_level = ")
    show(io, Int(obj.optimization_level))
    print(io, ", seed = ")
    show(io, obj.seed)
    print(io, ", approximation_degree = ")
    show(io, obj.approximation_degree)
    print(io, ")")
end

function Base.show(io::IO, ::MIME"text/plain", obj::TranspileOptions)
    print(io, "TranspileOptions:\n  optimization_level: ")
    show(io, Int(obj.optimization_level))
    print(io, "\n  seed: ")
    show(io, obj.seed)
    print(io, "\n  approximation_degree: ")
    show(io, obj.approximation_degree)
end

"""
    TranspileLayout

This type stores the permutation introduced by the transpiler. In general
Qiskit’s transpiler is unitary-preserving up to the initial layout and output
permutations. The initial layout is the mapping from virtual circuit qubits to
physical qubits on the target and the output permutation is caused by swap gate
insertion or permutation elision prior to the initial layout being set in the
transpiler pipeline. This type tracks these details and provide an interface to
reason about these permutations.
"""
mutable struct TranspileLayout
    ptr::Ptr{QkTranspileLayout}
    function TranspileLayout(ptr::Ptr{QkTranspileLayout})
        layout = new(_check_not_null(ptr))
        # Take ownership; it's our job to free it eventually
        finalizer(qk_transpile_layout_free, layout)
        layout
    end
end

function LibQiskit.qk_transpile_layout_free(obj::TranspileLayout)::Nothing
    if obj.ptr != C_NULL
        qk_transpile_layout_free(obj.ptr)
        obj.ptr = C_NULL
    end
    nothing
end

Base.unsafe_convert(::Type{Ptr{QkTranspileLayout}}, obj::TranspileLayout) =
    _check_not_null(obj.ptr)

function LibQiskit.qk_transpile_state_layout_set(state, layout::TranspileLayout)::Nothing
    layout_ptr = _check_not_null(layout.ptr)
    # The state takes ownership of the layout.
    layout.ptr = C_NULL
    qk_transpile_state_layout_set(state, layout_ptr)
end

function Base.show(io::IO, obj::TranspileLayout)
    if obj.ptr == C_NULL
        print(io, "TranspileLayout(NULL)")
    else
        print(io, "TranspileLayout(...)")
    end
end

const TranspileResult = @NamedTuple begin
    circuit::QuantumCircuit
    layout::TranspileLayout
end

TranspileResult(circuit::QuantumCircuit, layout::TranspileLayout) =
# Call the NamedTuple constructor
    TranspileResult((circuit, layout))

function Base.show(io::IO, result::TranspileResult)
    print(io, "TranspileResult(circuit=")
    show(io, result.circuit)
    print(io, ", layout=")
    show(io, result.layout)
    print(io, ")")
end

function Base.show(io::IO, ::MIME"text/plain", result::TranspileResult)
    print(io, "TranspileResult:\n  circuit: ")
    show(io, result.circuit)
    print(io, "\n  layout:  ")
    show(io, result.layout)
end

"""
    transpile(circuit, target, [options])

Transpile a single circuit.

The Qiskit transpiler is a quantum circuit compiler that rewrites a given input
circuit to match the constraints of a QPU and optimizes the circuit for
execution. Pass a [`TranspileOptions`](@ref) object as the optional third
argument to control the transpiler.

This function wraps `qk_transpile`, which is multithreaded internally and will
launch a thread pool with threads equal to the number of CPUs reported by the
operating system by default. This will include logical cores on CPUs with
simultaneous multithreading. You can tune the number of threads with the
`RAYON_NUM_THREADS` environment variable. For example, setting
`RAYON_NUM_THREADS=4` would limit the thread pool to 4 threads.
"""
function transpile(
    qc::QuantumCircuit,
    target::Target,
    options::Union{TranspileOptions,Nothing}=nothing,
)::TranspileResult
    # A NULL `options` pointer tells the transpiler to use its own defaults.
    opts = options === nothing ? Ptr{QkTranspileOptions}(C_NULL) : Ref(options.options)
    result_ref = Ref(QkTranspileResult(C_NULL, C_NULL))
    qk_transpile(qc, target, opts, result_ref)
    return _adopt(result_ref[])
end

# Take ownership of both pointers in `result`.  If the circuit cannot be
# adopted, free the layout, which would otherwise have no owner.  `free_layout`
# exists so that the tests can observe that free.
function _adopt(
    result::QkTranspileResult;
    free_layout=qk_transpile_layout_free,
)::TranspileResult
    circuit = try
        QuantumCircuit(result.circuit)
    catch
        free_layout(result.layout)
        rethrow()
    end
    return TranspileResult(circuit, TranspileLayout(result.layout))
end

export TranspileLayout, TranspileOptions, TranspileResult, transpile
