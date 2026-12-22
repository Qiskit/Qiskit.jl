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

import .LibQiskit:
    QkGate, QkCircuit, QkDelayUnit, QkOpCount, QkOpCounts, QkParam, QkCircuitInstruction

mutable struct CircuitInstruction
    name::String
    qubits::Vector{Int}
    clbits::Vector{Int}
    params::Vector{Union{Float64,Missing}}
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

function check_not_null(qc::Ptr{QkCircuit})::Nothing
    if qc == C_NULL
        throw(ArgumentError("Ptr{QkCircuit} is NULL."))
    end
    nothing
end

function qk_circuit_free(qc::Ptr{QkCircuit})
    LibQiskit.qk_circuit_free(qc)
end

function qk_circuit_num_qubits(qc::Ref{QkCircuit})::Int
    check_not_null(qc)
    Int(LibQiskit.qk_circuit_num_qubits(qc))
end

function qk_circuit_num_clbits(qc::Ref{QkCircuit})::Int
    check_not_null(qc)
    Int(LibQiskit.qk_circuit_num_clbits(qc))
end

function qk_circuit_num_instructions(qc::Ref{QkCircuit})::Int
    check_not_null(qc)
    Int(LibQiskit.qk_circuit_num_instructions(qc))
end

# Turn an instruction parameter into a `Float64`.  Unbound (symbolic) parameters
# have no numeric value, so report them as `missing` instead of a `NaN` that
# silently looks like a real result.
function _param_as_float(p::Ptr{QkParam})::Union{Float64,Missing}
    kind = LibQiskit.qk_param_kind(p)
    if kind == LibQiskit.QkParamKind_Real
        return LibQiskit.qk_param_as_real(p)
    elseif kind == LibQiskit.QkParamKind_Int
        value = Ref{Int64}(0)
        LibQiskit.qk_param_as_int(p, value)
        return Float64(value[])
    elseif kind == LibQiskit.QkParamKind_ParameterExpression
        # An expression whose symbols are all bound still evaluates to a real
        # number, so only treat it as unbound when it comes back as NaN.
        value = LibQiskit.qk_param_as_real(p)
        return isnan(value) ? missing : value
    else
        # Unknown: `qk_param_as_real` can panic on e.g. parameters defined on
        # the Python side, so do not try to evaluate them.
        return missing
    end
end

# Read one instruction into a `CircuitInstruction`.  `get_instruction!(ref)` must
# write the instruction into `ref`, as the `qk_*_get_instruction` C functions do.
function _read_instruction(get_instruction!)::CircuitInstruction
    inst_ref = Ref(LibQiskit.QkCircuitInstruction(C_NULL, C_NULL, C_NULL, C_NULL, 0, 0, 0))
    get_instruction!(inst_ref)
    inst = inst_ref[]
    # The C instruction owns all the memory it points to, and
    # `qk_circuit_instruction_clear` frees it at the end of this function.  So
    # every read below must copy eagerly: `map` over the parameter pointers,
    # the `Vector{Int}` constructors for qubits and clbits, and `unsafe_string`
    # for the name.  Replacing any of them with something lazy (a view, a
    # generator, a bare `unsafe_wrap`) would leave `retval` pointing at freed
    # memory.
    param_ptrs = unsafe_wrap(Array, inst.params, inst.num_params)
    params = map(_param_as_float, param_ptrs)
    retval = CircuitInstruction(
        unsafe_string(inst.name),
        # Widening `UInt32`->`Int` and the 0-based to 1-based shift both happen here.
        Vector{Int}(unsafe_wrap(Array, inst.qubits, inst.num_qubits)) .+ 1,
        Vector{Int}(unsafe_wrap(Array, inst.clbits, inst.num_clbits)) .+ 1,
        params,
    )
    LibQiskit.qk_circuit_instruction_clear(inst_ref)
    return retval
end

function qk_circuit_get_instruction(qc::Ref{QkCircuit}, index::Integer)::CircuitInstruction
    check_not_null(qc)
    if !checkindex(Bool, Base.OneTo(qk_circuit_num_instructions(qc)), index)
        throw(ArgumentError("Invalid instruction index"))
    end
    _read_instruction(ref -> LibQiskit.qk_circuit_get_instruction(qc, index - 1, ref))
end

function qk_gate_num_qubits(gate::QkGate)::Int
    Int(LibQiskit.qk_gate_num_qubits(gate))
end

function qk_gate_num_params(gate::QkGate)::Int
    Int(LibQiskit.qk_gate_num_params(gate))
end

function qk_circuit_gate(
    qc::Ref{QkCircuit},
    gate::QkGate,
    qubits::AbstractVector{<:Integer},
    params::Union{Nothing,AbstractVector{<:Real}}=nothing,
)::Nothing
    check_not_null(qc)
    if length(qubits) != qk_gate_num_qubits(gate)
        throw(ArgumentError("Unexpected number of qubits for gate."))
    end
    if params !== nothing && length(params) != qk_gate_num_params(gate)
        throw(ArgumentError("Unexpected number of parameters for gate."))
    end
    if !checkindex(Bool, Base.OneTo(qk_circuit_num_qubits(qc)), qubits)
        throw(ArgumentError("Invalid qubit index"))
    end
    qubits0 = Vector{UInt32}(qubits .- 1)
    if params === nothing || length(params) == 0
        check_exit_code(LibQiskit.qk_circuit_gate(qc, gate, qubits0, C_NULL))
    else
        check_exit_code(LibQiskit.qk_circuit_gate(qc, gate, qubits0, params))
    end
    nothing
end

function qk_circuit_parameterized_gate(
    qc::Ref{QkCircuit},
    gate::QkGate,
    qubits::AbstractVector{<:Integer},
    params::AbstractVector{Ptr{QkParam}};
    offset::Int=1,
)::Nothing
    check_not_null(qc)
    if length(qubits) != qk_gate_num_qubits(gate)
        throw(ArgumentError("Unexpected number of qubits for gate."))
    end
    if length(params) != qk_gate_num_params(gate)
        throw(ArgumentError("Unexpected number of parameters for gate."))
    end
    if !checkindex(Bool, range(offset, length=qk_circuit_num_qubits(qc)), qubits)
        throw(ArgumentError("Invalid qubit index"))
    end
    qubits0 = Vector{UInt32}(qubits .- offset)
    check_exit_code(LibQiskit.qk_circuit_parameterized_gate(qc, gate, qubits0, params))
    nothing
end

function qk_circuit_measure(qc::Ref{QkCircuit}, qubit::Integer, clbit::Integer)::Nothing
    check_not_null(qc)
    if !checkindex(Bool, Base.OneTo(qk_circuit_num_qubits(qc)), qubit)
        throw(ArgumentError("Invalid qubit index"))
    end
    if !checkindex(Bool, Base.OneTo(qk_circuit_num_clbits(qc)), clbit)
        throw(ArgumentError("Invalid clbit index"))
    end
    qubit0 = qubit - 1
    clbit0 = clbit - 1
    check_exit_code(LibQiskit.qk_circuit_measure(qc, qubit0, clbit0))
    nothing
end

function qk_circuit_reset(qc::Ref{QkCircuit}, qubit::Integer)::Nothing
    check_not_null(qc)
    if !checkindex(Bool, Base.OneTo(qk_circuit_num_qubits(qc)), qubit)
        throw(ArgumentError("Invalid qubit index"))
    end
    qubit0 = qubit - 1
    check_exit_code(LibQiskit.qk_circuit_reset(qc, qubit0))
    nothing
end

function qk_circuit_barrier(qc::Ref{QkCircuit}, qubits::AbstractVector{<:Integer})::Nothing
    check_not_null(qc)
    if !checkindex(Bool, Base.OneTo(qk_circuit_num_qubits(qc)), qubits)
        throw(ArgumentError("Invalid qubit index"))
    end
    qubits0 = Vector{UInt32}(qubits .- 1)
    check_exit_code(LibQiskit.qk_circuit_barrier(qc, qubits0, length(qubits)))
    nothing
end

function qk_circuit_unitary(
    qc::Ref{QkCircuit},
    matrix::AbstractMatrix{<:Number},
    qubits::AbstractVector{<:Integer};
    check_input::Bool=true,
)::Nothing
    check_not_null(qc)
    if !checkindex(Bool, Base.OneTo(qk_circuit_num_qubits(qc)), qubits)
        throw(ArgumentError("Invalid qubit index"))
    end
    qubits0 = Vector{UInt32}(qubits .- 1)
    num_qubits = length(qubits)
    if size(matrix) != (2 ^ num_qubits, 2 ^ num_qubits)
        throw(ArgumentError("Matrix must be square and have dimension 2^num_qubits."))
    end
    row_major_matrix = convert(Matrix{ComplexF64}, transpose(matrix))
    check_exit_code(
        LibQiskit.qk_circuit_unitary(
            qc,
            row_major_matrix,
            qubits0,
            length(qubits),
            check_input,
        ),
    )
end

function qk_circuit_delay(
    qc::Ref{QkCircuit},
    qubit::Integer,
    duration::Real,
    unit::QkDelayUnit,
)::Nothing
    check_not_null(qc)
    if !(duration >= 0)
        throw(ArgumentError("Duration must be non-negative."))
    end
    if !checkindex(Bool, Base.OneTo(qk_circuit_num_qubits(qc)), qubit)
        throw(ArgumentError("Invalid qubit index"))
    end
    qubit0 = qubit - 1
    check_exit_code(LibQiskit.qk_circuit_delay(qc, qubit0, Float64(duration), unit))
    nothing
end

function qk_circuit_count_ops(qc::Ref{QkCircuit})
    check_not_null(qc)
    opcounts = Ref(LibQiskit.qk_circuit_count_ops(qc))
    retval = Tuple{String,Int}[]
    try
        sizehint!(retval, opcounts[].len)
        for i in 1:opcounts[].len
            op_count = unsafe_load(opcounts[].data, i)
            push!(retval, (unsafe_string(op_count.name), op_count.count))
        end
    finally
        LibQiskit.qk_opcounts_clear(opcounts)
    end
    return retval
end

export QkGate, QkCircuit, QkDelayUnit, QkParam
export qk_circuit_free,
    qk_circuit_num_qubits,
    qk_circuit_num_clbits,
    qk_circuit_num_instructions,
    qk_circuit_get_instruction,
    qk_circuit_count_ops
export qk_circuit_gate,
    qk_circuit_parameterized_gate,
    qk_circuit_measure,
    qk_circuit_reset,
    qk_circuit_barrier,
    qk_circuit_unitary,
    qk_circuit_delay

# Export enum instances
for e in (QkGate, QkDelayUnit)
    for s in instances(e)
        @eval import .LibQiskit: $(Symbol(s))
        @eval export $(Symbol(s))
    end
end
