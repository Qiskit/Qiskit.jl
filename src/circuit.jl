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

# `params` holds a `Float64` for each parameter with a value, a `Parameter` for
# each unbound one, and `missing` for one of unknown kind.
mutable struct CircuitInstruction
    name::String
    qubits::Vector{Int}
    clbits::Vector{Int}
    params::Vector{Union{Float64,Parameter,Missing}}
end

function Base.getproperty(obj::CircuitInstruction, sym::Symbol)
    if sym === :num_qubits
        return length(obj.qubits)
    elseif sym === :num_clbits
        return length(obj.clbits)
    elseif sym === :num_params
        return length(obj.params)
    else
        return getfield(obj, sym)
    end
end

# Read one instruction into a `CircuitInstruction`.  `get_instruction!(ref)` must
# write the instruction into `ref`, as the `qk_*_get_instruction` C functions do.
# `clear` exists so that the tests can observe that the instruction is cleared.
function _read_instruction(
    get_instruction!;
    clear=qk_circuit_instruction_clear,
)::CircuitInstruction
    inst_ref = Ref(QkCircuitInstruction(C_NULL, C_NULL, C_NULL, C_NULL, 0, 0, 0))
    get_instruction!(inst_ref)
    inst = inst_ref[]
    # The C instruction owns all the memory it points to, and `clear` frees it
    # before this function returns or throws.  So every read below must copy
    # eagerly: `map` over the parameter pointers (`_read_param` copies unbound
    # ones with `qk_param_copy`), the `Vector{Int}` constructors for qubits and
    # clbits, and `unsafe_string` for the name.  Replacing any of them with
    # something lazy (a view, a generator, a bare `unsafe_wrap`) would leave the
    # result pointing at freed memory.
    try
        param_ptrs = unsafe_wrap(Array, inst.params, inst.num_params)
        params = map(_read_param, param_ptrs)
        return CircuitInstruction(
            unsafe_string(inst.name),
            # Widening `UInt32`->`Int` and the 0-based to 1-based shift both happen here.
            Vector{Int}(unsafe_wrap(Array, inst.qubits, inst.num_qubits)) .+ 1,
            Vector{Int}(unsafe_wrap(Array, inst.clbits, inst.num_clbits)) .+ 1,
            params,
        )
    finally
        clear(inst_ref)
    end
end

"""
    QuantumCircuit

Quantum circuit representation.

Available read-only properties:

- `num_qubits`
- `num_clbits`
- `num_instructions`
- `data` - contains instruction list

The additional properties are methods:

- `count_ops()` - returns a `Dict` of operation counts
- `reset(qubit)`
- `measure(qubit, clbit)`
- `barrier(qubit1, qubit2, ...)`
- `unitary(matrix, [qubit1, qubit2, ...])`
- many [standard gates](https://quantum.cloud.ibm.com/docs/en/api/qiskit/qiskit.circuit.QuantumCircuit#methods-to-add-standard-instructions) corresponding to Qiskit's Python API
- `delay(qubit, duration::Unitful.Time)` - insert a time delay on `qubit` with specified `duration`

The instruction-appending accessors above (`reset`, `measure`, the gates, etc.)
return `nothing`. For an idiomatic-Julia interface whose `!`-suffixed functions
return the circuit, see [`Qiskit.Operations`](@ref).
"""
mutable struct QuantumCircuit
    ptr::Ptr{QkCircuit}
    function QuantumCircuit(num_qubits::Integer=0, num_clbits::Integer=0)
        num_qubits >= 0 || throw(ArgumentError("Number of qubits must be non-negative."))
        num_clbits >= 0 || throw(ArgumentError("Number of clbits must be non-negative."))
        qc = new(qk_circuit_new(num_qubits, num_clbits))
        # Take ownership; it's our job to free it eventually
        finalizer(qk_circuit_free, qc)
        qc
    end
    function QuantumCircuit(ptr::Ptr{QkCircuit})
        qc = new(_check_not_null(ptr))
        # Take ownership; it's our job to free it eventually
        finalizer(qk_circuit_free, qc)
        qc
    end
end

function LibQiskit.qk_circuit_free(qc::QuantumCircuit)::Nothing
    if qc.ptr != C_NULL
        qk_circuit_free(qc.ptr)
        qc.ptr = C_NULL
    end
    nothing
end

Base.unsafe_convert(::Type{Ptr{QkCircuit}}, qc::QuantumCircuit) = _check_not_null(qc.ptr)

Base.copy(qc::QuantumCircuit)::QuantumCircuit = QuantumCircuit(qk_circuit_copy(qc))

function _check_qubits(qc::QuantumCircuit, qubits)::Nothing
    checkindex(Bool, Base.OneTo(qc.num_qubits), qubits) ||
        throw(ArgumentError("Invalid qubit index"))
    nothing
end

function _check_clbits(qc::QuantumCircuit, clbits)::Nothing
    checkindex(Bool, Base.OneTo(qc.num_clbits), clbits) ||
        throw(ArgumentError("Invalid clbit index"))
    nothing
end

# Convert 1-based Julia qubit indices to the 0-based ones the C API takes.
_c_indices(indices)::Vector{UInt32} = Vector{UInt32}(indices .- 1)

struct GateClosure{GATE}
    qc::QuantumCircuit
    num_qubits::Int32
    num_params::Int32
end

function (gc::GateClosure{GATE})(args...) where {GATE}
    _apply_gate(gc.qc, GATE, Int(gc.num_qubits), Int(gc.num_params), args)
    # The property-style accessor mirrors Qiskit's Python `qc.h(...)`, which does
    # not return the circuit, so we return `nothing`. The idiomatic `h!(qc, ...)`
    # form returns `qc` instead (see the generated functions below).
    return nothing
end

# Canonical gate application, shared by the property-style closures and the
# `!`-suffixed functions in the `Operations` submodule. Arguments are ordered
# params-first, then qubits (matching Qiskit's Python signatures, e.g.
# `rz(theta, qubit)`).
function _apply_gate(qc::QuantumCircuit, gate, num_qubits::Int, num_params::Int, args)
    if length(args) != num_qubits + num_params
        throw(ArgumentError("Unexpected number of arguments for gate"))
    end
    param_args = args[1:num_params]
    qubits = collect(Int, args[(num_params+1):end])
    _check_qubits(qc, qubits)
    if all(p -> isa(p, Real), param_args)
        params = num_params == 0 ? C_NULL : collect(Float64, param_args)
        qk_circuit_gate(qc, gate, _c_indices(qubits), params)
    elseif all(p -> isa(p, Union{Real,Parameter}), param_args)
        # Mixed arguments, e.g. `qc.u(theta, 0.5, 0.25, 1)`: wrap the real values.
        params = Parameter[p isa Parameter ? p : Parameter(p) for p in param_args]
        GC.@preserve params begin
            param_ptrs = Ptr{QkParam}[Base.unsafe_convert(Ptr{QkParam}, p) for p in params]
            qk_circuit_parameterized_gate(qc, gate, _c_indices(qubits), param_ptrs)
        end
    else
        throw(ArgumentError("Gate parameters must be real numbers or Parameter objects"))
    end
    return nothing
end

# Single source of truth for the standard gates: maps the Julia method name to
# its C enum value, qubit count, and parameter count. Both the property-style
# accessors (`qc.h`) and the `Operations.h!` functions are generated from this.
#
# The arities are hardcoded here (the C API has no way to query them) but are
# validated against the C library by a test that builds one instruction per
# gate and checks the resulting `QkCircuitInstruction` (see test/test_circuit.jl).
const GATE_TABLE = (
    (:h, QkGate_H, 1, 0),
    (:id, QkGate_I, 1, 0),
    (:x, QkGate_X, 1, 0),
    (:y, QkGate_Y, 1, 0),
    (:z, QkGate_Z, 1, 0),
    (:p, QkGate_Phase, 1, 1),
    (:r, QkGate_R, 1, 2),
    (:rx, QkGate_RX, 1, 1),
    (:ry, QkGate_RY, 1, 1),
    (:rz, QkGate_RZ, 1, 1),
    (:s, QkGate_S, 1, 0),
    (:sdg, QkGate_Sdg, 1, 0),
    (:sx, QkGate_SX, 1, 0),
    (:sxdg, QkGate_SXdg, 1, 0),
    (:t, QkGate_T, 1, 0),
    (:tdg, QkGate_Tdg, 1, 0),
    (:u, QkGate_U, 1, 3),
    (:ch, QkGate_CH, 2, 0),
    (:cx, QkGate_CX, 2, 0),
    (:cy, QkGate_CY, 2, 0),
    (:cz, QkGate_CZ, 2, 0),
    (:dcx, QkGate_DCX, 2, 0),
    (:ecr, QkGate_ECR, 2, 0),
    (:swap, QkGate_Swap, 2, 0),
    (:iswap, QkGate_ISwap, 2, 0),
    (:cp, QkGate_CPhase, 2, 1),
    (:crx, QkGate_CRX, 2, 1),
    (:cry, QkGate_CRY, 2, 1),
    (:crz, QkGate_CRZ, 2, 1),
    (:cs, QkGate_CS, 2, 0),
    (:csdg, QkGate_CSdg, 2, 0),
    (:csx, QkGate_CSX, 2, 0),
    (:cu, QkGate_CU, 2, 4),
    (:rxx, QkGate_RXX, 2, 1),
    (:ryy, QkGate_RYY, 2, 1),
    (:rzz, QkGate_RZZ, 2, 1),
    (:rzx, QkGate_RZX, 2, 1),
    (:ccx, QkGate_CCX, 3, 0),
    (:ccz, QkGate_CCZ, 3, 0),
    (:cswap, QkGate_CSwap, 3, 0),
    (:rccx, QkGate_RCCX, 3, 0),
    (:rcccx, QkGate_RC3X, 4, 0),
)

# Compile-time dispatch from a gate symbol to its concrete `GateClosure`. When
# `sym` is a literal (the `qc.h` case), `Val(sym)` is a constant type and this
# resolves to a single concrete method, so the gate stays a type parameter and
# the lookup folds away at compile time — same optimization as a hardcoded
# `sym === :h` branch, but generated from `GATE_TABLE`.
for (name, gate, nq, np) in GATE_TABLE
    @eval _gate_closure(qc::QuantumCircuit, ::Val{$(QuoteNode(name))}) =
        GateClosure{$gate}(qc, $nq, $np)
end
_gate_closure(::QuantumCircuit, ::Val) = nothing  # not a gate symbol

# Generate the `!`-suffixed gate functions (e.g. `h!`, `cx!`, `rz!`) from the
# same table. These are the canonical idiomatic-Julia form; `qc.h(...)` builds a
# `GateClosure` that runs the identical `_apply_gate` path. Arguments are
# params-first, then qubits, matching the property-style call (`rz!(qc, θ, q)`).
# Following Julia convention for mutating functions, these return the mutated
# `qc` (the property-style `qc.h(...)` form returns `nothing`).
for (name, gate, nq, np) in GATE_TABLE
    fname = Symbol(name, "!")
    @eval function $fname(qc::QuantumCircuit, args...)::QuantumCircuit
        _apply_gate(qc, $gate, $nq, $np, args)
        return qc
    end
end

# The one-off (non-gate) operations are implemented as the canonical `!`
# functions below, with the mutated `QuantumCircuit` as the first argument.
# These are the same functions exported (opt-in) by the `Operations` submodule;
# the property-style closures (`qc.reset(...)`) forward into them, so there is
# exactly one implementation per operation. The Unitful extension adds a
# `delay!` method rather than touching the closure.
#
# Following Julia convention for mutating functions, each `!` function returns
# the mutated `qc`. The corresponding property-style accessor (`qc.reset(...)`)
# returns `nothing`.

"""
    reset!(qc::QuantumCircuit, qubit)

Append a reset of `qubit`. Mutates and returns `qc`. Same effect as
`qc.reset(qubit)`.
"""
function reset!(qc::QuantumCircuit, qubit::Integer)::QuantumCircuit
    _check_qubits(qc, qubit)
    qk_circuit_reset(qc, qubit - 1)
    return qc
end

"""
    measure!(qc::QuantumCircuit, qubit, clbit)

Append a measurement of `qubit` into `clbit`. Mutates and returns `qc`. Same
effect as `qc.measure(qubit, clbit)`.
"""
function measure!(qc::QuantumCircuit, qubit::Integer, clbit::Integer)::QuantumCircuit
    _check_qubits(qc, qubit)
    _check_clbits(qc, clbit)
    qk_circuit_measure(qc, qubit - 1, clbit - 1)
    return qc
end

"""
    barrier!(qc::QuantumCircuit, qubits...)

Append a barrier across `qubits` (or all qubits if none given). Mutates and
returns `qc`. Same effect as `qc.barrier(qubits...)`.
"""
function barrier!(qc::QuantumCircuit, qubits::Integer...)::QuantumCircuit
    qubits_vector = isempty(qubits) ? collect(1:qc.num_qubits) : collect(qubits)
    _check_qubits(qc, qubits_vector)
    qk_circuit_barrier(qc, _c_indices(qubits_vector), length(qubits_vector))
    return qc
end

"""
    unitary!(qc::QuantumCircuit, matrix, qubits; check_input=true)

Append a unitary `matrix` acting on `qubits`. Mutates and returns `qc`. Same
effect as `qc.unitary(matrix, qubits)`.
"""
function unitary!(
    qc::QuantumCircuit,
    matrix::AbstractMatrix{<:Number},
    qubits::AbstractVector{<:Integer};
    check_input::Bool=true,
)::QuantumCircuit
    _check_qubits(qc, qubits)
    num_qubits = length(qubits)
    if size(matrix) != (2^num_qubits, 2^num_qubits)
        throw(ArgumentError("Matrix must be square and have dimension 2^num_qubits."))
    end
    # The C API takes the matrix in row-major order.
    row_major_matrix = convert(Matrix{ComplexF64}, transpose(matrix))
    qk_circuit_unitary(qc, row_major_matrix, _c_indices(qubits), num_qubits, check_input)
    return qc
end

function unitary!(
    qc::QuantumCircuit,
    matrix::AbstractMatrix{<:Number},
    qubits::Int...;
    check_input::Bool=true,
)::QuantumCircuit
    unitary!(qc, matrix, collect(qubits); check_input)
end

"""
    delay!(qc::QuantumCircuit, qubit, duration, unit)

Append a `delay` of `duration` (in `unit`) on `qubit`. Mutates and returns `qc`.
Same effect as `qc.delay(qubit, duration, unit)`. With Unitful loaded,
`delay!(qc, qubit, duration::Unitful.Time)` is also available.
"""
function delay!(
    qc::QuantumCircuit,
    qubit::Integer,
    duration::Real,
    unit::QkDelayUnit,
)::QuantumCircuit
    duration >= 0 || throw(ArgumentError("Duration must be non-negative."))
    _check_qubits(qc, qubit)
    qk_circuit_delay(qc, qubit - 1, Float64(duration), unit)
    return qc
end

# The property-style closures forward to the canonical `!` functions but return
# `nothing` (the `!` functions return `qc`); see the comment above `reset!`.

struct ResetInstructionClosure
    qc::QuantumCircuit
end

function (cl::ResetInstructionClosure)(qubit::Integer)::Nothing
    reset!(cl.qc, qubit)
    return nothing
end

struct MeasureInstructionClosure
    qc::QuantumCircuit
end

function (cl::MeasureInstructionClosure)(qubit::Integer, clbit::Integer)::Nothing
    measure!(cl.qc, qubit, clbit)
    return nothing
end

struct BarrierInstructionClosure
    qc::QuantumCircuit
end

function (cl::BarrierInstructionClosure)(qubits::Integer...)::Nothing
    barrier!(cl.qc, qubits...)
    return nothing
end

struct UnitaryInstructionClosure
    qc::QuantumCircuit
end

function (cl::UnitaryInstructionClosure)(
    matrix::AbstractMatrix{<:Number},
    qubits::AbstractVector{<:Integer};
    check_input::Bool=true,
)::Nothing
    unitary!(cl.qc, matrix, qubits; check_input)
    return nothing
end

function (cl::UnitaryInstructionClosure)(
    matrix::AbstractMatrix{<:Number},
    qubits::Int...;
    check_input::Bool=true,
)::Nothing
    unitary!(cl.qc, matrix, qubits...; check_input)
    return nothing
end

struct DelayInstructionClosure
    qc::QuantumCircuit
end

function (cl::DelayInstructionClosure)(
    qubit::Integer,
    duration::Real,
    unit::QkDelayUnit,
)::Nothing
    delay!(cl.qc, qubit, duration, unit)
    return nothing
end

struct CountOpsClosure
    qc::QuantumCircuit
end

"""
    count_ops() -> Dict{String, Int}

Return operation counts for the circuit.

Each call to this function performs O(n) work to traverse the circuit.
If you need to access counts for multiple operations, store the result in a variable.
"""
function (cl::CountOpsClosure)()::Dict{String,Int}
    opcounts = Ref(qk_circuit_count_ops(cl.qc))
    retval = Dict{String,Int}()
    try
        for i in 1:opcounts[].len
            op_count = unsafe_load(opcounts[].data, i)
            retval[unsafe_string(op_count.name)] = op_count.count
        end
    finally
        qk_opcounts_clear(opcounts)
    end
    return retval
end

struct QuantumCircuitData <: AbstractVector{CircuitInstruction}
    circuit::QuantumCircuit
end

Base.IndexStyle(::Type{QuantumCircuitData}) = IndexLinear()
Base.size(qcdata::QuantumCircuitData) = (qcdata.circuit.num_instructions,)

function Base.getindex(qcdata::QuantumCircuitData, i::Integer)
    @boundscheck checkbounds(qcdata, i)
    qc = qcdata.circuit
    _read_instruction(ref -> qk_circuit_get_instruction(qc, i - 1, ref))
end

# Non-gate properties and pseudo-method accessors, kept as an explicit tuple so
# `propertynames` can advertise them. Gate names are appended from `GATE_TABLE`.
const _NONGATE_PROPERTIES = (
    :data,
    :num_qubits,
    :num_clbits,
    :num_instructions,
    :count_ops,
    :reset,
    :measure,
    :barrier,
    :delay,
    :unitary,
)

function Base.propertynames(obj::QuantumCircuit; private::Bool=false)
    union(fieldnames(typeof(obj)), _NONGATE_PROPERTIES, map(first, GATE_TABLE))
end

function Base.show(io::IO, qc::QuantumCircuit)
    if qc.ptr == C_NULL
        print(io, "QuantumCircuit(NULL)")
    else
        print(
            io,
            "QuantumCircuit($(qc.num_qubits), $(qc.num_clbits); $(qc.num_instructions) instructions)",
        )
    end
end

function Base.show(io::IO, ::MIME"text/plain", qc::QuantumCircuit)
    if qc.ptr == C_NULL
        print(io, "QuantumCircuit(NULL)")
    else
        print(
            io,
            "QuantumCircuit with $(qc.num_qubits) qubits, $(qc.num_clbits) clbits\n  instructions: $(qc.num_instructions)",
        )
    end
end

function Base.getproperty(qc::QuantumCircuit, sym::Symbol)
    if sym === :data
        return QuantumCircuitData(qc)
    elseif sym === :num_qubits
        return Int(qk_circuit_num_qubits(qc))
    elseif sym === :num_clbits
        return Int(qk_circuit_num_clbits(qc))
    elseif sym === :num_instructions
        return Int(qk_circuit_num_instructions(qc))
    elseif sym === :count_ops
        return CountOpsClosure(qc)
    elseif sym === :reset
        return ResetInstructionClosure(qc)
    elseif sym === :measure
        return MeasureInstructionClosure(qc)
    elseif sym === :barrier
        return BarrierInstructionClosure(qc)
    elseif sym === :delay
        return DelayInstructionClosure(qc)
    elseif sym === :unitary
        return UnitaryInstructionClosure(qc)
    else
        gate = _gate_closure(qc, Val(sym))
        return gate === nothing ? getfield(qc, sym) : gate
    end
end

export QuantumCircuit, CircuitInstruction
@compat public QuantumCircuitData

"""
    Qiskit.Operations

Idiomatic-Julia interface for building circuits. Every operation is a
`!`-suffixed function whose first argument is the `QuantumCircuit` it mutates:

```julia
using Qiskit
using Qiskit.Operations   # brings h!, cx!, measure!, reset!, ... into scope

qc = QuantumCircuit(2, 2)
h!(qc, 1)
cx!(qc, 1, 2)
measure!(qc, 1, 1)
measure!(qc, 2, 2)
```

These names are *not* re-exported from `Qiskit` itself — generic verbs like
`measure!` and `reset!` are kept behind this submodule so they only enter your
namespace if you ask for them. Each function is the same code path as the
corresponding property-style accessor (`qc.h(1)` ≡ `h!(qc, 1)`).
"""
module Operations

import ..Qiskit: reset!, measure!, barrier!, unitary!, delay!, GATE_TABLE

# Re-export the one-offs and every generated gate function from the parent.
export reset!, measure!, barrier!, unitary!, delay!
for (name, _, _, _) in GATE_TABLE
    fname = Symbol(name, "!")
    @eval import ..Qiskit: $fname
    @eval export $fname
end

end # module Operations
