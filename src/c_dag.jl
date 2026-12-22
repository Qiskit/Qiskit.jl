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

import .LibQiskit: QkDag

function check_not_null(ptr::Ptr{QkDag})::Nothing
    if ptr == C_NULL
        throw(ArgumentError("Ptr{QkDag} is NULL."))
    end
    nothing
end

function qk_dag_free(dag::Ptr{QkDag})::Nothing
    LibQiskit.qk_dag_free(dag)
end

function qk_circuit_to_dag(qc::Ptr{QkCircuit})::Ptr{QkDag}
    check_not_null(qc)
    dag = LibQiskit.qk_circuit_to_dag(qc)
    check_not_null(dag)
    dag
end

function qk_dag_to_circuit(dag::Ptr{QkDag})::Ptr{QkCircuit}
    check_not_null(dag)
    circuit = LibQiskit.qk_dag_to_circuit(dag)
    check_not_null(circuit)
    circuit
end

function qk_dag_num_qubits(dag::Ptr{QkDag})::Int
    check_not_null(dag)
    Int(LibQiskit.qk_dag_num_qubits(dag))
end

function qk_dag_num_clbits(dag::Ptr{QkDag})::Int
    check_not_null(dag)
    Int(LibQiskit.qk_dag_num_clbits(dag))
end

function qk_dag_num_op_nodes(dag::Ptr{QkDag})::Int
    check_not_null(dag)
    Int(LibQiskit.qk_dag_num_op_nodes(dag))
end

function qk_dag_topological_op_nodes(dag::Ptr{QkDag})::Vector{UInt32}
    check_not_null(dag)
    n = qk_dag_num_op_nodes(dag)
    if n == 0
        return UInt32[]
    end
    out = Vector{UInt32}(undef, n)
    LibQiskit.qk_dag_topological_op_nodes(dag, out)
    out
end

function qk_dag_get_instruction(dag::Ptr{QkDag}, node::Integer)::CircuitInstruction
    check_not_null(dag)
    _read_instruction(ref -> LibQiskit.qk_dag_get_instruction(dag, UInt32(node), ref))
end

export QkDag
export qk_dag_free, qk_circuit_to_dag, qk_dag_to_circuit
export qk_dag_num_qubits, qk_dag_num_clbits, qk_dag_num_op_nodes
export qk_dag_topological_op_nodes, qk_dag_get_instruction
