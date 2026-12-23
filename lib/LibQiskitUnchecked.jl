module LibQiskitUnchecked

using Qiskit_jll
export Qiskit_jll

using CEnum: CEnum, @cenum

struct QkComplex64
    re::Cdouble
    im::Cdouble
end

@cenum QkExitCode::UInt32 begin
    QkExitCode_Success = 0x0000000000000000
    QkExitCode_CInputError = 0x0000000000000064
    QkExitCode_NullPointerError = 0x0000000000000065
    QkExitCode_AlignmentError = 0x0000000000000066
    QkExitCode_IndexError = 0x0000000000000067
    QkExitCode_DuplicateIndexError = 0x0000000000000068
    QkExitCode_InvalidOperationKind = 0x0000000000000069
    QkExitCode_ArithmeticError = 0x00000000000000c8
    QkExitCode_MismatchedQubits = 0x00000000000000c9
    QkExitCode_ExpectedUnitary = 0x00000000000000ca
    QkExitCode_TargetError = 0x000000000000012c
    QkExitCode_TargetInstAlreadyExists = 0x000000000000012d
    QkExitCode_TargetQargMismatch = 0x000000000000012e
    QkExitCode_TargetInvalidQargsKey = 0x000000000000012f
    QkExitCode_TargetInvalidInstKey = 0x0000000000000130
    QkExitCode_TranspilerError = 0x0000000000000190
    QkExitCode_IncompatibleTypes = 0x0000000000000191
    QkExitCode_CastingError = 0x0000000000000192
    QkExitCode_DagError = 0x00000000000001f4
    QkExitCode_DagComposeMismatch = 0x00000000000001f5
    QkExitCode_DagComposeMissingBit = 0x00000000000001f6
    QkExitCode_ParameterError = 0x0000000000000258
    QkExitCode_ParameterNameConflict = 0x0000000000000259
    QkExitCode_QpyError = 0x00000000000002bc
    QkExitCode_CircuitError = 0x0000000000000320
    QkExitCode_IncorrectDelayUnit = 0x0000000000000321
    QkExitCode_CustomOperation = 0x0000000000000384
    QkExitCode_CustomOperationRepeatedSlot = 0x0000000000000385
end

@cenum QkGate::UInt8 begin
    QkGate_GlobalPhase = 0x0000000000000000
    QkGate_H = 0x0000000000000001
    QkGate_I = 0x0000000000000002
    QkGate_X = 0x0000000000000003
    QkGate_Y = 0x0000000000000004
    QkGate_Z = 0x0000000000000005
    QkGate_Phase = 0x0000000000000006
    QkGate_R = 0x0000000000000007
    QkGate_RX = 0x0000000000000008
    QkGate_RY = 0x0000000000000009
    QkGate_RZ = 0x000000000000000a
    QkGate_S = 0x000000000000000b
    QkGate_Sdg = 0x000000000000000c
    QkGate_SX = 0x000000000000000d
    QkGate_SXdg = 0x000000000000000e
    QkGate_T = 0x000000000000000f
    QkGate_Tdg = 0x0000000000000010
    QkGate_U = 0x0000000000000011
    QkGate_U1 = 0x0000000000000012
    QkGate_U2 = 0x0000000000000013
    QkGate_U3 = 0x0000000000000014
    QkGate_CH = 0x0000000000000015
    QkGate_CX = 0x0000000000000016
    QkGate_CY = 0x0000000000000017
    QkGate_CZ = 0x0000000000000018
    QkGate_DCX = 0x0000000000000019
    QkGate_ECR = 0x000000000000001a
    QkGate_Swap = 0x000000000000001b
    QkGate_ISwap = 0x000000000000001c
    QkGate_CPhase = 0x000000000000001d
    QkGate_CRX = 0x000000000000001e
    QkGate_CRY = 0x000000000000001f
    QkGate_CRZ = 0x0000000000000020
    QkGate_CS = 0x0000000000000021
    QkGate_CSdg = 0x0000000000000022
    QkGate_CSX = 0x0000000000000023
    QkGate_CU = 0x0000000000000024
    QkGate_CU1 = 0x0000000000000025
    QkGate_CU3 = 0x0000000000000026
    QkGate_RXX = 0x0000000000000027
    QkGate_RYY = 0x0000000000000028
    QkGate_RZZ = 0x0000000000000029
    QkGate_RZX = 0x000000000000002a
    QkGate_XXMinusYY = 0x000000000000002b
    QkGate_XXPlusYY = 0x000000000000002c
    QkGate_CCX = 0x000000000000002d
    QkGate_CCZ = 0x000000000000002e
    QkGate_CSwap = 0x000000000000002f
    QkGate_RCCX = 0x0000000000000030
    QkGate_C3X = 0x0000000000000031
    QkGate_C3SX = 0x0000000000000032
    QkGate_RC3X = 0x0000000000000033
end

@cenum QkOperationKind::UInt8 begin
    QkOperationKind_Gate = 0x0000000000000000
    QkOperationKind_Barrier = 0x0000000000000001
    QkOperationKind_Delay = 0x0000000000000002
    QkOperationKind_Measure = 0x0000000000000003
    QkOperationKind_Reset = 0x0000000000000004
    QkOperationKind_Unitary = 0x0000000000000005
    QkOperationKind_PauliProductMeasurement = 0x0000000000000006
    QkOperationKind_ControlFlow = 0x0000000000000007
    QkOperationKind_Unknown = 0x0000000000000008
    QkOperationKind_PauliProductRotation = 0x0000000000000009
end

@cenum QkDelayUnit::UInt8 begin
    QkDelayUnit_S = 0x0000000000000000
    QkDelayUnit_MS = 0x0000000000000001
    QkDelayUnit_US = 0x0000000000000002
    QkDelayUnit_NS = 0x0000000000000003
    QkDelayUnit_PS = 0x0000000000000004
    QkDelayUnit_DT = 0x0000000000000005
    QkDelayUnit_EXPR = 0x0000000000000006
    QkDelayUnit_Unknown = 0x0000000000000007
end

@cenum QkVarsMode::UInt8 begin
    QkVarsMode_Alike = 0x0000000000000000
    QkVarsMode_Captures = 0x0000000000000001
    QkVarsMode_Drop = 0x0000000000000002
end

@cenum QkBlocksMode::UInt8 begin
    QkBlocksMode_Drop = 0x0000000000000000
    QkBlocksMode_Keep = 0x0000000000000001
end

@cenum QkEntanglementStrategy::UInt8 begin
    QkEntanglementStrategy_Full = 0x0000000000000000
    QkEntanglementStrategy_Linear = 0x0000000000000001
    QkEntanglementStrategy_ReverseLinear = 0x0000000000000002
    QkEntanglementStrategy_Circular = 0x0000000000000003
    QkEntanglementStrategy_Pairwise = 0x0000000000000004
    QkEntanglementStrategy_Sca = 0x0000000000000005
end

@cenum QkExprNodeKind::UInt8 begin
    QkExprNodeKind_Unary = 0x0000000000000000
    QkExprNodeKind_Binary = 0x0000000000000001
    QkExprNodeKind_Cast = 0x0000000000000002
    QkExprNodeKind_Value = 0x0000000000000003
    QkExprNodeKind_Var = 0x0000000000000004
    QkExprNodeKind_Stretch = 0x0000000000000005
    QkExprNodeKind_Index = 0x0000000000000006
end

@cenum QkBinaryOpType::UInt8 begin
    QkBinaryOpType_BitAnd = 0x0000000000000001
    QkBinaryOpType_BitOr = 0x0000000000000002
    QkBinaryOpType_BitXor = 0x0000000000000003
    QkBinaryOpType_LogicAnd = 0x0000000000000004
    QkBinaryOpType_LogicOr = 0x0000000000000005
    QkBinaryOpType_Equal = 0x0000000000000006
    QkBinaryOpType_NotEqual = 0x0000000000000007
    QkBinaryOpType_Less = 0x0000000000000008
    QkBinaryOpType_LessEqual = 0x0000000000000009
    QkBinaryOpType_Greater = 0x000000000000000a
    QkBinaryOpType_GreaterEqual = 0x000000000000000b
    QkBinaryOpType_ShiftLeft = 0x000000000000000c
    QkBinaryOpType_ShiftRight = 0x000000000000000d
    QkBinaryOpType_Add = 0x000000000000000e
    QkBinaryOpType_Sub = 0x000000000000000f
    QkBinaryOpType_Mul = 0x0000000000000010
    QkBinaryOpType_Div = 0x0000000000000011
end

@cenum QkExprType::UInt8 begin
    QkExprType_Bool = 0x0000000000000000
    QkExprType_Duration = 0x0000000000000001
    QkExprType_Float = 0x0000000000000002
    QkExprType_Uint = 0x0000000000000003
end

@cenum QkUnaryOpType::UInt8 begin
    QkUnaryOpType_BitNot = 0x0000000000000001
    QkUnaryOpType_LogicNot = 0x0000000000000002
    QkUnaryOpType_Negate = 0x0000000000000003
end

@cenum QkDurationType::UInt8 begin
    QkDurationType_Dt = 0x0000000000000000
    QkDurationType_Ps = 0x0000000000000001
    QkDurationType_Ns = 0x0000000000000002
    QkDurationType_Us = 0x0000000000000003
    QkDurationType_Ms = 0x0000000000000004
    QkDurationType_S = 0x0000000000000005
end

@cenum QkControlFlowKind::UInt8 begin
    QkControlFlowKind_Box = 0x0000000000000000
    QkControlFlowKind_BreakLoop = 0x0000000000000001
    QkControlFlowKind_ContinueLoop = 0x0000000000000002
    QkControlFlowKind_ForLoop = 0x0000000000000003
    QkControlFlowKind_IfElse = 0x0000000000000004
    QkControlFlowKind_Switch = 0x0000000000000005
    QkControlFlowKind_While = 0x0000000000000006
end

@cenum QkConditionType::UInt8 begin
    QkConditionType_ClBit = 0x0000000000000000
    QkConditionType_ClReg = 0x0000000000000001
    QkConditionType_Expr = 0x0000000000000002
end

@cenum QkBoxDurationKind::UInt8 begin
    QkBoxDurationKind_NoDuration = 0x0000000000000000
    QkBoxDurationKind_Duration = 0x0000000000000001
    QkBoxDurationKind_Expr = 0x0000000000000002
end

@cenum QkLoopCollectionType::UInt8 begin
    QkLoopCollectionType_List = 0x0000000000000000
    QkLoopCollectionType_Range = 0x0000000000000001
end

@cenum QkLoopParamKind::UInt8 begin
    QkLoopParamKind_NoLoopParam = 0x0000000000000000
    QkLoopParamKind_Parameter = 0x0000000000000001
    QkLoopParamKind_Variable = 0x0000000000000002
end

@cenum QkSymbolType::UInt8 begin
    QkSymbolType_Standalone = 0x0000000000000000
    QkSymbolType_Element = 0x0000000000000001
end

@cenum QkDagNodeType::UInt8 begin
    QkDagNodeType_Operation = 0x0000000000000000
    QkDagNodeType_QubitIn = 0x0000000000000001
    QkDagNodeType_QubitOut = 0x0000000000000002
    QkDagNodeType_ClbitIn = 0x0000000000000003
    QkDagNodeType_ClbitOut = 0x0000000000000004
    QkDagNodeType_VarIn = 0x0000000000000005
    QkDagNodeType_VarOut = 0x0000000000000006
end

@cenum QkParamKind::UInt8 begin
    QkParamKind_Unknown = 0x0000000000000000
    QkParamKind_Real = 0x0000000000000001
    QkParamKind_ParameterExpression = 0x0000000000000002
    QkParamKind_Int = 0x0000000000000003
end

@cenum QkBitTerm::UInt8 begin
    QkBitTerm_X = 0x0000000000000002
    QkBitTerm_Plus = 0x000000000000000a
    QkBitTerm_Minus = 0x0000000000000006
    QkBitTerm_Y = 0x0000000000000003
    QkBitTerm_Right = 0x000000000000000b
    QkBitTerm_Left = 0x0000000000000007
    QkBitTerm_Z = 0x0000000000000001
    QkBitTerm_Zero = 0x0000000000000009
    QkBitTerm_One = 0x0000000000000005
end

@cenum QkCustomOpSlot::UInt32 begin
    QkCustomOpSlot_Name = 0x0000000000000000
    QkCustomOpSlot_NumQubits = 0x0000000000000001
    QkCustomOpSlot_NumClbits = 0x0000000000000002
    QkCustomOpSlot_NumParams = 0x0000000000000003
    QkCustomOpSlot_Directive = 0x0000000000000004
    QkCustomOpSlot_IsUnitary = 0x0000000000000005
    QkCustomOpSlot_NumCtrlQubits = 0x0000000000000006
    QkCustomOpSlot_Label = 0x0000000000000007
    QkCustomOpSlot_Definition = 0x0000000000000008
    QkCustomOpSlot_Eq = 0x0000000000000009
    QkCustomOpSlot_Clone = 0x000000000000000a
    QkCustomOpSlot_Delete = 0x000000000000000b
end

@cenum QkIrBuiltin::UInt32 begin
    QkIrBuiltin_Circuit = 0x0000000000000000
    QkIrBuiltin_Dag = 0x0000000000000001
end

@cenum QkIrSlot::UInt32 begin
    QkIrSlot_Delete = 0x0000000000000000
end

@cenum QkPassSlot::UInt32 begin
    QkPassSlot_RunOwned = 0x0000000000000000
    QkPassSlot_Delete = 0x0000000000000001
end

mutable struct QkCustomOp end

mutable struct QkControlFlowInstruction end

mutable struct QkPass end

mutable struct QkCircuit end

mutable struct QkClassicalRegister end

mutable struct QkCompilationError end

mutable struct QkCustomOpVtable end

mutable struct QkDag end

mutable struct QkExprNode end

mutable struct QkIrHandle end

mutable struct QkParam end

mutable struct QkPassContext end

mutable struct QkPassManager end

mutable struct QkPassVtable end

mutable struct QkQuantumRegister end

mutable struct QkObs end

mutable struct QkStretch end

mutable struct QkTarget end

mutable struct QkTargetEntry end

mutable struct QkTranspileLayout end

mutable struct QkTranspilerStageState end

mutable struct QkVF2LayoutConfiguration end

mutable struct QkVF2LayoutResult end

mutable struct QkValue end

mutable struct QkVar end

struct QkOpCount
    name::Ptr{Cchar}
    count::Csize_t
end

struct QkOpCounts
    data::Ptr{QkOpCount}
    len::Csize_t
end

struct QkCircuitInstruction
    name::Ptr{Cchar}
    qubits::Ptr{UInt32}
    clbits::Ptr{UInt32}
    params::Ptr{Ptr{QkParam}}
    num_qubits::UInt32
    num_clbits::UInt32
    num_params::UInt32
end

struct QkCircuitInstructionView
    name::Ptr{Cchar}
    qubits::Ptr{UInt32}
    clbits::Ptr{UInt32}
    params::Ptr{QkParam}
    name_len::Csize_t
    num_qubits::UInt32
    num_clbits::UInt32
    num_params::Csize_t
end

struct QkPauliProductRotation
    z::Ptr{Bool}
    x::Ptr{Bool}
    len::Csize_t
    angle::Ptr{QkParam}
end

struct QkPauliProductMeasurement
    z::Ptr{Bool}
    x::Ptr{Bool}
    len::Csize_t
    flip_outcome::Bool
end

struct QkCircuitDrawerConfig
    bundle_cregs::Bool
    merge_wires::Bool
    fold::Csize_t
    barrier_label_len::Csize_t
end

struct QkNLocalSettings
    entanglement_strategy::QkEntanglementStrategy
    reps::Csize_t
    parameter_prefix::Ptr{Cchar}
    insert_barriers::Bool
    skip_final_rotation_layer::Bool
end

struct QkExprTypeInfo
    ty::QkExprType
    width::UInt32
end

struct QkBinaryExprInfo
    op::QkBinaryOpType
    left::Ptr{QkExprNode}
    right::Ptr{QkExprNode}
    ty::QkExprTypeInfo
    constant::Bool
end

struct QkUnaryExprInfo
    op::QkUnaryOpType
    operand::Ptr{QkExprNode}
    ty::QkExprTypeInfo
    constant::Bool
end

struct QkCastExprInfo
    operand::Ptr{QkExprNode}
    ty::QkExprTypeInfo
    implicit::Bool
    constant::Bool
end

struct QkIndexExprInfo
    target::Ptr{QkExprNode}
    index::Ptr{QkExprNode}
    ty::QkExprTypeInfo
    constant::Bool
end

struct QkDurationValue
    data::NTuple{8, UInt8}
end

function Base.getproperty(x::Ptr{QkDurationValue}, f::Symbol)
    f === :dt && return Ptr{Int64}(x + 0)
    f === :time && return Ptr{Cdouble}(x + 0)
    return getfield(x, f)
end

function Base.getproperty(x::QkDurationValue, f::Symbol)
    r = Ref{QkDurationValue}(x)
    ptr = Base.unsafe_convert(Ptr{QkDurationValue}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{QkDurationValue}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::QkDurationValue, private::Bool = false)
    (:dt, :time, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

struct QkDurationInfo
    data::NTuple{16, UInt8}
end

function Base.getproperty(x::Ptr{QkDurationInfo}, f::Symbol)
    f === :ty && return Ptr{QkDurationType}(x + 0)
    f === :value && return Ptr{QkDurationValue}(x + 8)
    return getfield(x, f)
end

function Base.getproperty(x::QkDurationInfo, f::Symbol)
    r = Ref{QkDurationInfo}(x)
    ptr = Base.unsafe_convert(Ptr{QkDurationInfo}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{QkDurationInfo}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::QkDurationInfo, private::Bool = false)
    (:ty, :value, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

struct QkConditionBitInfo
    clbit::UInt32
    condition::Bool
end

struct QkLoopElements
    elements::Ptr{Cptrdiff_t}
    len::Csize_t
end

struct QkSymbolInfo
    ty::QkSymbolType
    name::Ptr{Cchar}
    index::Csize_t
end

struct QkSwitchCaseLabels
    labels::Ptr{UInt64}
    num_labels::Csize_t
end

struct QkDagNeighbors
    neighbors::Ptr{UInt32}
    num_neighbors::Csize_t
end

struct QkVtableEntry
    slot::UInt32
    flags::UInt32
    ptr::Ptr{Cvoid}
end

struct QkQpyLoadedCircuits
    data::Ptr{Ptr{QkCircuit}}
    len::Csize_t
end

struct QkObsTerm
    coeff::QkComplex64
    len::Csize_t
    bit_terms::Ptr{QkBitTerm}
    indices::Ptr{UInt32}
    num_qubits::UInt32
end

struct QkNeighbors
    neighbors::Ptr{UInt32}
    partition::Ptr{Csize_t}
    num_qubits::UInt32
end

struct QkSabreLayoutOptions
    max_iterations::Csize_t
    num_swap_trials::Csize_t
    num_random_trials::Csize_t
    seed::UInt64
end

struct QkInstructionProperties
    duration::Cdouble
    error::Cdouble
end

struct QkTargetOp
    op_type::QkOperationKind
    name::Ptr{Cchar}
    num_qubits::UInt32
    params::Ptr{Ptr{QkParam}}
    num_params::UInt32
end

struct QkTranspileOptions
    optimization_level::UInt8
    seed::Int64
    approximation_degree::Cdouble
end

struct QkTranspileResult
    circuit::Ptr{QkCircuit}
    layout::Ptr{QkTranspileLayout}
end

function qk_api_version()
    @ccall libqiskit.qk_api_version()::UInt32
end

function qk_circuit_new(num_qubits, num_clbits)
    @ccall libqiskit.qk_circuit_new(num_qubits::UInt32, num_clbits::UInt32)::Ptr{QkCircuit}
end

function qk_quantum_register_new(num_qubits, name)
    @ccall libqiskit.qk_quantum_register_new(num_qubits::UInt32, name::Ptr{Cchar})::Ptr{QkQuantumRegister}
end

function qk_quantum_register_free(reg)
    @ccall libqiskit.qk_quantum_register_free(reg::Ptr{QkQuantumRegister})::Cvoid
end

function qk_quantum_register_name(qreg)
    @ccall libqiskit.qk_quantum_register_name(qreg::Ptr{QkQuantumRegister})::Ptr{Cchar}
end

function qk_quantum_register_num_bits(qreg)
    @ccall libqiskit.qk_quantum_register_num_bits(qreg::Ptr{QkQuantumRegister})::Csize_t
end

function qk_quantum_register_circuit_bits(qreg, circuit, out_bits)
    @ccall libqiskit.qk_quantum_register_circuit_bits(qreg::Ptr{QkQuantumRegister}, circuit::Ptr{QkCircuit}, out_bits::Ptr{UInt32})::Cvoid
end

function qk_classical_register_new(num_clbits, name)
    @ccall libqiskit.qk_classical_register_new(num_clbits::UInt32, name::Ptr{Cchar})::Ptr{QkClassicalRegister}
end

function qk_classical_register_free(reg)
    @ccall libqiskit.qk_classical_register_free(reg::Ptr{QkClassicalRegister})::Cvoid
end

function qk_classical_register_name(creg)
    @ccall libqiskit.qk_classical_register_name(creg::Ptr{QkClassicalRegister})::Ptr{Cchar}
end

function qk_classical_register_num_bits(creg)
    @ccall libqiskit.qk_classical_register_num_bits(creg::Ptr{QkClassicalRegister})::Csize_t
end

function qk_classical_register_circuit_bits(creg, circuit, out_bits)
    @ccall libqiskit.qk_classical_register_circuit_bits(creg::Ptr{QkClassicalRegister}, circuit::Ptr{QkCircuit}, out_bits::Ptr{UInt32})::Cvoid
end

function qk_circuit_add_quantum_register(circuit, reg)
    @ccall libqiskit.qk_circuit_add_quantum_register(circuit::Ptr{QkCircuit}, reg::Ptr{QkQuantumRegister})::Cvoid
end

function qk_circuit_num_quantum_registers(circuit)
    @ccall libqiskit.qk_circuit_num_quantum_registers(circuit::Ptr{QkCircuit})::Csize_t
end

function qk_circuit_get_quantum_register(circuit, qreg_idx)
    @ccall libqiskit.qk_circuit_get_quantum_register(circuit::Ptr{QkCircuit}, qreg_idx::Csize_t)::Ptr{QkQuantumRegister}
end

function qk_circuit_add_classical_register(circuit, reg)
    @ccall libqiskit.qk_circuit_add_classical_register(circuit::Ptr{QkCircuit}, reg::Ptr{QkClassicalRegister})::Cvoid
end

function qk_circuit_num_classical_registers(circuit)
    @ccall libqiskit.qk_circuit_num_classical_registers(circuit::Ptr{QkCircuit})::Csize_t
end

function qk_circuit_get_classical_register(circuit, creg_idx)
    @ccall libqiskit.qk_circuit_get_classical_register(circuit::Ptr{QkCircuit}, creg_idx::Csize_t)::Ptr{QkClassicalRegister}
end

function qk_circuit_copy(circuit)
    @ccall libqiskit.qk_circuit_copy(circuit::Ptr{QkCircuit})::Ptr{QkCircuit}
end

function qk_circuit_num_qubits(circuit)
    @ccall libqiskit.qk_circuit_num_qubits(circuit::Ptr{QkCircuit})::UInt32
end

function qk_circuit_num_clbits(circuit)
    @ccall libqiskit.qk_circuit_num_clbits(circuit::Ptr{QkCircuit})::UInt32
end

function qk_circuit_num_param_symbols(circuit)
    @ccall libqiskit.qk_circuit_num_param_symbols(circuit::Ptr{QkCircuit})::Csize_t
end

function qk_circuit_global_phase(circuit)
    @ccall libqiskit.qk_circuit_global_phase(circuit::Ptr{QkCircuit})::Ptr{QkParam}
end

function qk_circuit_set_global_phase(circuit, phase)
    @ccall libqiskit.qk_circuit_set_global_phase(circuit::Ptr{QkCircuit}, phase::Ptr{QkParam})::QkExitCode
end

function qk_circuit_free(circuit)
    @ccall libqiskit.qk_circuit_free(circuit::Ptr{QkCircuit})::Cvoid
end

function qk_circuit_gate(circuit, gate, qubits, params)
    @ccall libqiskit.qk_circuit_gate(circuit::Ptr{QkCircuit}, gate::QkGate, qubits::Ptr{UInt32}, params::Ptr{Cdouble})::QkExitCode
end

function qk_circuit_parameterized_gate(circuit, gate, qubits, params)
    @ccall libqiskit.qk_circuit_parameterized_gate(circuit::Ptr{QkCircuit}, gate::QkGate, qubits::Ptr{UInt32}, params::Ptr{Ptr{QkParam}})::QkExitCode
end

function qk_gate_num_qubits(gate)
    @ccall libqiskit.qk_gate_num_qubits(gate::QkGate)::UInt32
end

function qk_gate_num_params(gate)
    @ccall libqiskit.qk_gate_num_params(gate::QkGate)::UInt32
end

function qk_circuit_measure(circuit, qubit, clbit)
    @ccall libqiskit.qk_circuit_measure(circuit::Ptr{QkCircuit}, qubit::UInt32, clbit::UInt32)::QkExitCode
end

function qk_circuit_reset(circuit, qubit)
    @ccall libqiskit.qk_circuit_reset(circuit::Ptr{QkCircuit}, qubit::UInt32)::QkExitCode
end

function qk_circuit_barrier(circuit, qubits, num_qubits)
    @ccall libqiskit.qk_circuit_barrier(circuit::Ptr{QkCircuit}, qubits::Ptr{UInt32}, num_qubits::UInt32)::QkExitCode
end

function qk_circuit_unitary(circuit, matrix, qubits, num_qubits, check_input)
    @ccall libqiskit.qk_circuit_unitary(circuit::Ptr{QkCircuit}, matrix::Ptr{QkComplex64}, qubits::Ptr{UInt32}, num_qubits::UInt32, check_input::Bool)::QkExitCode
end

function qk_circuit_inst_unitary(circuit, index, out)
    @ccall libqiskit.qk_circuit_inst_unitary(circuit::Ptr{QkCircuit}, index::Csize_t, out::Ptr{QkComplex64})::Cvoid
end

function qk_circuit_instruction_kind(circuit, index)
    @ccall libqiskit.qk_circuit_instruction_kind(circuit::Ptr{QkCircuit}, index::Csize_t)::QkOperationKind
end

function qk_circuit_count_ops(circuit)
    @ccall libqiskit.qk_circuit_count_ops(circuit::Ptr{QkCircuit})::QkOpCounts
end

function qk_circuit_num_instructions(circuit)
    @ccall libqiskit.qk_circuit_num_instructions(circuit::Ptr{QkCircuit})::Csize_t
end

function qk_circuit_get_instruction(circuit, index, instruction)
    @ccall libqiskit.qk_circuit_get_instruction(circuit::Ptr{QkCircuit}, index::Csize_t, instruction::Ptr{QkCircuitInstruction})::Cvoid
end

function qk_circuit_view_instruction(circuit, index, out)
    @ccall libqiskit.qk_circuit_view_instruction(circuit::Ptr{QkCircuit}, index::Csize_t, out::Ptr{QkCircuitInstructionView})::Cvoid
end

function qk_circuit_pauli_product_rotation(circuit, rotation, qubits)
    @ccall libqiskit.qk_circuit_pauli_product_rotation(circuit::Ptr{QkCircuit}, rotation::Ptr{QkPauliProductRotation}, qubits::Ptr{UInt32})::Cvoid
end

function qk_circuit_inst_pauli_product_rotation(circuit, index, instruction)
    @ccall libqiskit.qk_circuit_inst_pauli_product_rotation(circuit::Ptr{QkCircuit}, index::Csize_t, instruction::Ptr{QkPauliProductRotation})::QkExitCode
end

function qk_circuit_pauli_product_measurement(circuit, measurement, qubits, clbit)
    @ccall libqiskit.qk_circuit_pauli_product_measurement(circuit::Ptr{QkCircuit}, measurement::Ptr{QkPauliProductMeasurement}, qubits::Ptr{UInt32}, clbit::UInt32)::Cvoid
end

function qk_circuit_inst_pauli_product_measurement(circuit, index, instruction)
    @ccall libqiskit.qk_circuit_inst_pauli_product_measurement(circuit::Ptr{QkCircuit}, index::Csize_t, instruction::Ptr{QkPauliProductMeasurement})::QkExitCode
end

function qk_circuit_instruction_clear(inst)
    @ccall libqiskit.qk_circuit_instruction_clear(inst::Ptr{QkCircuitInstruction})::Cvoid
end

function qk_opcounts_clear(op_counts)
    @ccall libqiskit.qk_opcounts_clear(op_counts::Ptr{QkOpCounts})::Cvoid
end

function qk_circuit_delay(circuit, qubit, duration, unit)
    @ccall libqiskit.qk_circuit_delay(circuit::Ptr{QkCircuit}, qubit::UInt32, duration::Cdouble, unit::QkDelayUnit)::QkExitCode
end

function qk_circuit_delay_dt(circuit, qubit, duration)
    @ccall libqiskit.qk_circuit_delay_dt(circuit::Ptr{QkCircuit}, qubit::UInt32, duration::Int64)::QkExitCode
end

function qk_circuit_delay_unit(circuit, index)
    @ccall libqiskit.qk_circuit_delay_unit(circuit::Ptr{QkCircuit}, index::Csize_t)::QkDelayUnit
end

function qk_circuit_draw(circuit, config)
    @ccall libqiskit.qk_circuit_draw(circuit::Ptr{QkCircuit}, config::Ptr{QkCircuitDrawerConfig})::Ptr{Cchar}
end

function qk_circuit_to_dag(circuit)
    @ccall libqiskit.qk_circuit_to_dag(circuit::Ptr{QkCircuit})::Ptr{QkDag}
end

function qk_circuit_copy_empty_like(circuit, vars_mode, blocks_mode)
    @ccall libqiskit.qk_circuit_copy_empty_like(circuit::Ptr{QkCircuit}, vars_mode::QkVarsMode, blocks_mode::QkBlocksMode)::Ptr{QkCircuit}
end

function qk_circuit_estimate_fidelity(circuit, target)
    @ccall libqiskit.qk_circuit_estimate_fidelity(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget})::Cdouble
end

function qk_circuit_get_control_flow_instruction(circuit, inst_idx, parent_cf)
    @ccall libqiskit.qk_circuit_get_control_flow_instruction(circuit::Ptr{QkCircuit}, inst_idx::Csize_t, parent_cf::Ptr{QkControlFlowInstruction})::Ptr{QkControlFlowInstruction}
end

function qk_control_flow_instruction_free(cf_inst)
    @ccall libqiskit.qk_control_flow_instruction_free(cf_inst::Ptr{QkControlFlowInstruction})::Cvoid
end

function qk_circuit_custom_operation(circuit, operation, qubits, clbits, params)
    @ccall libqiskit.qk_circuit_custom_operation(circuit::Ptr{QkCircuit}, operation::Ptr{QkCustomOp}, qubits::Ptr{UInt32}, clbits::Ptr{UInt32}, params::Ptr{Ptr{QkParam}})::QkExitCode
end

function qk_circuit_library_iqp(num_qubits, interactions, check_input)
    @ccall libqiskit.qk_circuit_library_iqp(num_qubits::UInt32, interactions::Ptr{Int64}, check_input::Bool)::Ptr{QkCircuit}
end

function qk_circuit_library_random_iqp(num_qubits, seed)
    @ccall libqiskit.qk_circuit_library_random_iqp(num_qubits::UInt32, seed::Int64)::Ptr{QkCircuit}
end

function qk_circuit_library_n_local(num_qubits, rotation_blocks, rotation_blocks_size, entanglement_blocks, entanglement_blocks_size, settings)
    @ccall libqiskit.qk_circuit_library_n_local(num_qubits::UInt32, rotation_blocks::Ptr{QkGate}, rotation_blocks_size::Csize_t, entanglement_blocks::Ptr{QkGate}, entanglement_blocks_size::Csize_t, settings::Ptr{QkNLocalSettings})::Ptr{QkCircuit}
end

function qk_circuit_library_n_local_settings_default()
    @ccall libqiskit.qk_circuit_library_n_local_settings_default()::QkNLocalSettings
end

function qk_pauli_product_rotation_clear(inst)
    @ccall libqiskit.qk_pauli_product_rotation_clear(inst::Ptr{QkPauliProductRotation})::Cvoid
end

function qk_pauli_product_measurement_clear(inst)
    @ccall libqiskit.qk_pauli_product_measurement_clear(inst::Ptr{QkPauliProductMeasurement})::Cvoid
end

function qk_circuit_library_quantum_volume(num_qubits, depth, seed)
    @ccall libqiskit.qk_circuit_library_quantum_volume(num_qubits::UInt32, depth::Csize_t, seed::Int64)::Ptr{QkCircuit}
end

function qk_circuit_library_suzuki_trotter(op, order, reps, time, preserve_order, insert_barriers)
    @ccall libqiskit.qk_circuit_library_suzuki_trotter(op::Ptr{QkObs}, order::UInt32, reps::UInt32, time::Cdouble, preserve_order::Bool, insert_barriers::Bool)::Ptr{QkCircuit}
end

function qk_expr_kind(expr)
    @ccall libqiskit.qk_expr_kind(expr::Ptr{QkExprNode})::QkExprNodeKind
end

function qk_expr_binary_info(expr)
    @ccall libqiskit.qk_expr_binary_info(expr::Ptr{QkExprNode})::QkBinaryExprInfo
end

function qk_expr_unary_info(expr)
    @ccall libqiskit.qk_expr_unary_info(expr::Ptr{QkExprNode})::QkUnaryExprInfo
end

function qk_expr_cast_info(expr)
    @ccall libqiskit.qk_expr_cast_info(expr::Ptr{QkExprNode})::QkCastExprInfo
end

function qk_expr_index_info(expr)
    @ccall libqiskit.qk_expr_index_info(expr::Ptr{QkExprNode})::QkIndexExprInfo
end

function qk_expr_as_value(expr)
    @ccall libqiskit.qk_expr_as_value(expr::Ptr{QkExprNode})::Ptr{QkValue}
end

function qk_expr_as_var(expr)
    @ccall libqiskit.qk_expr_as_var(expr::Ptr{QkExprNode})::Ptr{QkVar}
end

function qk_expr_as_stretch(expr)
    @ccall libqiskit.qk_expr_as_stretch(expr::Ptr{QkExprNode})::Ptr{QkStretch}
end

function qk_value_type_info(value)
    @ccall libqiskit.qk_value_type_info(value::Ptr{QkValue})::QkExprTypeInfo
end

function qk_value_duration_info(value)
    @ccall libqiskit.qk_value_duration_info(value::Ptr{QkValue})::QkDurationInfo
end

function qk_value_float(value)
    @ccall libqiskit.qk_value_float(value::Ptr{QkValue})::Cdouble
end

function qk_value_uint(value)
    @ccall libqiskit.qk_value_uint(value::Ptr{QkValue})::UInt64
end

function qk_value_bool(value)
    @ccall libqiskit.qk_value_bool(value::Ptr{QkValue})::Bool
end

function qk_var_name(var)
    @ccall libqiskit.qk_var_name(var::Ptr{QkVar})::Ptr{Cchar}
end

function qk_var_type_info(var)
    @ccall libqiskit.qk_var_type_info(var::Ptr{QkVar})::QkExprTypeInfo
end

function qk_stretch_name(stretch)
    @ccall libqiskit.qk_stretch_name(stretch::Ptr{QkStretch})::Ptr{Cchar}
end

function qk_control_flow_kind(cf_inst)
    @ccall libqiskit.qk_control_flow_kind(cf_inst::Ptr{QkControlFlowInstruction})::QkControlFlowKind
end

function qk_control_flow_num_blocks(cf_inst)
    @ccall libqiskit.qk_control_flow_num_blocks(cf_inst::Ptr{QkControlFlowInstruction})::Csize_t
end

function qk_control_flow_block_circuit(cf_inst, block_idx)
    @ccall libqiskit.qk_control_flow_block_circuit(cf_inst::Ptr{QkControlFlowInstruction}, block_idx::Csize_t)::Ptr{QkCircuit}
end

function qk_control_flow_qubit_map(cf_inst)
    @ccall libqiskit.qk_control_flow_qubit_map(cf_inst::Ptr{QkControlFlowInstruction})::Ptr{UInt32}
end

function qk_control_flow_clbit_map(cf_inst)
    @ccall libqiskit.qk_control_flow_clbit_map(cf_inst::Ptr{QkControlFlowInstruction})::Ptr{UInt32}
end

function qk_control_flow_condition_type(cf_inst)
    @ccall libqiskit.qk_control_flow_condition_type(cf_inst::Ptr{QkControlFlowInstruction})::QkConditionType
end

function qk_control_flow_condition_bit_info(cf_inst)
    @ccall libqiskit.qk_control_flow_condition_bit_info(cf_inst::Ptr{QkControlFlowInstruction})::QkConditionBitInfo
end

function qk_control_flow_condition_reg_cond_bit_width(cf_inst)
    @ccall libqiskit.qk_control_flow_condition_reg_cond_bit_width(cf_inst::Ptr{QkControlFlowInstruction})::UInt64
end

function qk_control_flow_condition_reg(cf_inst)
    @ccall libqiskit.qk_control_flow_condition_reg(cf_inst::Ptr{QkControlFlowInstruction})::Ptr{QkClassicalRegister}
end

function qk_control_flow_condition_reg_cond_uint(cf_inst)
    @ccall libqiskit.qk_control_flow_condition_reg_cond_uint(cf_inst::Ptr{QkControlFlowInstruction})::UInt64
end

function qk_control_flow_condition_expr(cf_inst)
    @ccall libqiskit.qk_control_flow_condition_expr(cf_inst::Ptr{QkControlFlowInstruction})::Ptr{QkExprNode}
end

function qk_control_flow_box_duration_kind(cf_inst)
    @ccall libqiskit.qk_control_flow_box_duration_kind(cf_inst::Ptr{QkControlFlowInstruction})::QkBoxDurationKind
end

function qk_control_flow_box_duration_val_info(cf_inst)
    @ccall libqiskit.qk_control_flow_box_duration_val_info(cf_inst::Ptr{QkControlFlowInstruction})::QkDurationInfo
end

function qk_control_flow_box_duration_expr(cf_inst)
    @ccall libqiskit.qk_control_flow_box_duration_expr(cf_inst::Ptr{QkControlFlowInstruction})::Ptr{QkExprNode}
end

function qk_control_flow_loop_collection_type(cf_inst)
    @ccall libqiskit.qk_control_flow_loop_collection_type(cf_inst::Ptr{QkControlFlowInstruction})::QkLoopCollectionType
end

function qk_control_flow_loop_elements(cf_inst)
    @ccall libqiskit.qk_control_flow_loop_elements(cf_inst::Ptr{QkControlFlowInstruction})::QkLoopElements
end

function qk_control_flow_loop_range(cf_inst, out_start, out_stop, out_step)
    @ccall libqiskit.qk_control_flow_loop_range(cf_inst::Ptr{QkControlFlowInstruction}, out_start::Ptr{Int64}, out_stop::Ptr{Int64}, out_step::Ptr{Int64})::Cvoid
end

function qk_control_flow_loop_param_kind(cf_inst)
    @ccall libqiskit.qk_control_flow_loop_param_kind(cf_inst::Ptr{QkControlFlowInstruction})::QkLoopParamKind
end

function qk_control_flow_loop_symbol_info(cf_inst)
    @ccall libqiskit.qk_control_flow_loop_symbol_info(cf_inst::Ptr{QkControlFlowInstruction})::QkSymbolInfo
end

function qk_control_flow_loop_variable(cf_inst)
    @ccall libqiskit.qk_control_flow_loop_variable(cf_inst::Ptr{QkControlFlowInstruction})::Ptr{QkVar}
end

function qk_control_flow_switch_target_type(cf_inst)
    @ccall libqiskit.qk_control_flow_switch_target_type(cf_inst::Ptr{QkControlFlowInstruction})::QkConditionType
end

function qk_control_flow_switch_target_bit(cf_inst)
    @ccall libqiskit.qk_control_flow_switch_target_bit(cf_inst::Ptr{QkControlFlowInstruction})::UInt32
end

function qk_control_flow_switch_target_register(cf_inst)
    @ccall libqiskit.qk_control_flow_switch_target_register(cf_inst::Ptr{QkControlFlowInstruction})::Ptr{QkClassicalRegister}
end

function qk_control_flow_switch_target_expr(cf_inst)
    @ccall libqiskit.qk_control_flow_switch_target_expr(cf_inst::Ptr{QkControlFlowInstruction})::Ptr{QkExprNode}
end

function qk_control_flow_switch_num_cases(cf_inst)
    @ccall libqiskit.qk_control_flow_switch_num_cases(cf_inst::Ptr{QkControlFlowInstruction})::Csize_t
end

function qk_control_flow_switch_is_case_default(cf_inst, case_idx)
    @ccall libqiskit.qk_control_flow_switch_is_case_default(cf_inst::Ptr{QkControlFlowInstruction}, case_idx::Csize_t)::Bool
end

function qk_control_flow_switch_case_labels_bit_width(cf_inst, case_idx)
    @ccall libqiskit.qk_control_flow_switch_case_labels_bit_width(cf_inst::Ptr{QkControlFlowInstruction}, case_idx::Csize_t)::UInt64
end

function qk_control_flow_switch_case_labels_uint(cf_inst, case_idx)
    @ccall libqiskit.qk_control_flow_switch_case_labels_uint(cf_inst::Ptr{QkControlFlowInstruction}, case_idx::Csize_t)::QkSwitchCaseLabels
end

function qk_control_flow_switch_case_labels_clear(labels)
    @ccall libqiskit.qk_control_flow_switch_case_labels_clear(labels::Ptr{QkSwitchCaseLabels})::Cvoid
end

function qk_dag_new()
    @ccall libqiskit.qk_dag_new()::Ptr{QkDag}
end

function qk_dag_add_quantum_register(dag, reg)
    @ccall libqiskit.qk_dag_add_quantum_register(dag::Ptr{QkDag}, reg::Ptr{QkQuantumRegister})::Cvoid
end

function qk_dag_add_classical_register(dag, reg)
    @ccall libqiskit.qk_dag_add_classical_register(dag::Ptr{QkDag}, reg::Ptr{QkClassicalRegister})::Cvoid
end

function qk_dag_num_qubits(dag)
    @ccall libqiskit.qk_dag_num_qubits(dag::Ptr{QkDag})::UInt32
end

function qk_dag_num_clbits(dag)
    @ccall libqiskit.qk_dag_num_clbits(dag::Ptr{QkDag})::UInt32
end

function qk_dag_num_op_nodes(dag)
    @ccall libqiskit.qk_dag_num_op_nodes(dag::Ptr{QkDag})::Csize_t
end

function qk_dag_global_phase(dag)
    @ccall libqiskit.qk_dag_global_phase(dag::Ptr{QkDag})::Ptr{QkParam}
end

function qk_dag_set_global_phase(dag, phase)
    @ccall libqiskit.qk_dag_set_global_phase(dag::Ptr{QkDag}, phase::Ptr{QkParam})::QkExitCode
end

function qk_dag_node_type(dag, node)
    @ccall libqiskit.qk_dag_node_type(dag::Ptr{QkDag}, node::UInt32)::QkDagNodeType
end

function qk_dag_qubit_in_node(dag, qubit)
    @ccall libqiskit.qk_dag_qubit_in_node(dag::Ptr{QkDag}, qubit::UInt32)::UInt32
end

function qk_dag_qubit_out_node(dag, qubit)
    @ccall libqiskit.qk_dag_qubit_out_node(dag::Ptr{QkDag}, qubit::UInt32)::UInt32
end

function qk_dag_clbit_in_node(dag, clbit)
    @ccall libqiskit.qk_dag_clbit_in_node(dag::Ptr{QkDag}, clbit::UInt32)::UInt32
end

function qk_dag_clbit_out_node(dag, clbit)
    @ccall libqiskit.qk_dag_clbit_out_node(dag::Ptr{QkDag}, clbit::UInt32)::UInt32
end

function qk_dag_wire_node_value(dag, node)
    @ccall libqiskit.qk_dag_wire_node_value(dag::Ptr{QkDag}, node::UInt32)::UInt32
end

function qk_dag_op_node_num_qubits(dag, node)
    @ccall libqiskit.qk_dag_op_node_num_qubits(dag::Ptr{QkDag}, node::UInt32)::UInt32
end

function qk_dag_op_node_num_clbits(dag, node)
    @ccall libqiskit.qk_dag_op_node_num_clbits(dag::Ptr{QkDag}, node::UInt32)::UInt32
end

function qk_dag_op_node_num_params(dag, node)
    @ccall libqiskit.qk_dag_op_node_num_params(dag::Ptr{QkDag}, node::UInt32)::UInt32
end

function qk_dag_op_node_qubits(dag, node)
    @ccall libqiskit.qk_dag_op_node_qubits(dag::Ptr{QkDag}, node::UInt32)::Ptr{UInt32}
end

function qk_dag_op_node_clbits(dag, node)
    @ccall libqiskit.qk_dag_op_node_clbits(dag::Ptr{QkDag}, node::UInt32)::Ptr{UInt32}
end

function qk_dag_apply_gate(dag, gate, qubits, params, front)
    @ccall libqiskit.qk_dag_apply_gate(dag::Ptr{QkDag}, gate::QkGate, qubits::Ptr{UInt32}, params::Ptr{Cdouble}, front::Bool)::UInt32
end

function qk_dag_apply_measure(dag, qubit, clbit, front)
    @ccall libqiskit.qk_dag_apply_measure(dag::Ptr{QkDag}, qubit::UInt32, clbit::UInt32, front::Bool)::UInt32
end

function qk_dag_apply_reset(dag, qubit, front)
    @ccall libqiskit.qk_dag_apply_reset(dag::Ptr{QkDag}, qubit::UInt32, front::Bool)::UInt32
end

function qk_dag_apply_barrier(dag, qubits, num_qubits, front)
    @ccall libqiskit.qk_dag_apply_barrier(dag::Ptr{QkDag}, qubits::Ptr{UInt32}, num_qubits::UInt32, front::Bool)::UInt32
end

function qk_dag_apply_unitary(dag, matrix, qubits, num_qubits, front)
    @ccall libqiskit.qk_dag_apply_unitary(dag::Ptr{QkDag}, matrix::Ptr{QkComplex64}, qubits::Ptr{UInt32}, num_qubits::UInt32, front::Bool)::UInt32
end

function qk_dag_op_node_gate_op(dag, node, out_params)
    @ccall libqiskit.qk_dag_op_node_gate_op(dag::Ptr{QkDag}, node::UInt32, out_params::Ptr{Cdouble})::QkGate
end

function qk_dag_op_node_unitary(dag, node, out)
    @ccall libqiskit.qk_dag_op_node_unitary(dag::Ptr{QkDag}, node::UInt32, out::Ptr{QkComplex64})::Cvoid
end

function qk_dag_op_node_kind(dag, node)
    @ccall libqiskit.qk_dag_op_node_kind(dag::Ptr{QkDag}, node::UInt32)::QkOperationKind
end

function qk_dag_successors(dag, node)
    @ccall libqiskit.qk_dag_successors(dag::Ptr{QkDag}, node::UInt32)::QkDagNeighbors
end

function qk_dag_predecessors(dag, node)
    @ccall libqiskit.qk_dag_predecessors(dag::Ptr{QkDag}, node::UInt32)::QkDagNeighbors
end

function qk_dag_neighbors_clear(neighbors)
    @ccall libqiskit.qk_dag_neighbors_clear(neighbors::Ptr{QkDagNeighbors})::Cvoid
end

function qk_dag_get_instruction(dag, index, instruction)
    @ccall libqiskit.qk_dag_get_instruction(dag::Ptr{QkDag}, index::UInt32, instruction::Ptr{QkCircuitInstruction})::Cvoid
end

function qk_dag_view_instruction(dag, index, out)
    @ccall libqiskit.qk_dag_view_instruction(dag::Ptr{QkDag}, index::UInt32, out::Ptr{QkCircuitInstructionView})::Cvoid
end

function qk_dag_compose(dag, other, qubits, clbits)
    @ccall libqiskit.qk_dag_compose(dag::Ptr{QkDag}, other::Ptr{QkDag}, qubits::Ptr{UInt32}, clbits::Ptr{UInt32})::QkExitCode
end

function qk_dag_free(dag)
    @ccall libqiskit.qk_dag_free(dag::Ptr{QkDag})::Cvoid
end

function qk_dag_to_circuit(dag)
    @ccall libqiskit.qk_dag_to_circuit(dag::Ptr{QkDag})::Ptr{QkCircuit}
end

function qk_dag_topological_op_nodes(dag, out_order)
    @ccall libqiskit.qk_dag_topological_op_nodes(dag::Ptr{QkDag}, out_order::Ptr{UInt32})::Cvoid
end

function qk_dag_substitute_node_with_dag(dag, node, replacement)
    @ccall libqiskit.qk_dag_substitute_node_with_dag(dag::Ptr{QkDag}, node::UInt32, replacement::Ptr{QkDag})::Cvoid
end

function qk_dag_copy_empty_like(dag, vars_mode, blocks_mode)
    @ccall libqiskit.qk_dag_copy_empty_like(dag::Ptr{QkDag}, vars_mode::QkVarsMode, blocks_mode::QkBlocksMode)::Ptr{QkDag}
end

function qk_dag_replace_block_with_unitary(dag, num_block_ids, block_ids, matrix, num_qubits, qubits, cycle_check)
    @ccall libqiskit.qk_dag_replace_block_with_unitary(dag::Ptr{QkDag}, num_block_ids::UInt32, block_ids::Ptr{UInt32}, matrix::Ptr{QkComplex64}, num_qubits::UInt32, qubits::Ptr{UInt32}, cycle_check::Bool)::UInt32
end

function qk_dag_substitute_node_with_unitary(dag, node, matrix, num_qubits)
    @ccall libqiskit.qk_dag_substitute_node_with_unitary(dag::Ptr{QkDag}, node::UInt32, matrix::Ptr{QkComplex64}, num_qubits::UInt32)::Cvoid
end

function qk_dag_apply_custom_operation(dag, operation, qubits, clbits, params, node, front)
    @ccall libqiskit.qk_dag_apply_custom_operation(dag::Ptr{QkDag}, operation::Ptr{QkCustomOp}, qubits::Ptr{UInt32}, clbits::Ptr{UInt32}, params::Ptr{Ptr{QkParam}}, node::Ptr{UInt32}, front::Bool)::QkExitCode
end

function qk_custom_operation_new(operation, v_table)
    @ccall libqiskit.qk_custom_operation_new(operation::Ptr{Cvoid}, v_table::Ptr{QkCustomOpVtable})::Ptr{QkCustomOp}
end

function qk_custom_operation_free(data)
    @ccall libqiskit.qk_custom_operation_free(data::Ptr{QkCustomOp})::Cvoid
end

function qk_custom_operation_vtable_new(slots)
    @ccall libqiskit.qk_custom_operation_vtable_new(slots::Ptr{QkVtableEntry})::Ptr{QkCustomOpVtable}
end

function qk_custom_operation_vtable_free(v_table)
    @ccall libqiskit.qk_custom_operation_vtable_free(v_table::Ptr{QkCustomOpVtable})::Cvoid
end

function qk_param_new_symbol(name)
    @ccall libqiskit.qk_param_new_symbol(name::Ptr{Cchar})::Ptr{QkParam}
end

function qk_param_zero()
    @ccall libqiskit.qk_param_zero()::Ptr{QkParam}
end

function qk_param_free(param)
    @ccall libqiskit.qk_param_free(param::Ptr{QkParam})::Cvoid
end

function qk_param_from_double(value)
    @ccall libqiskit.qk_param_from_double(value::Cdouble)::Ptr{QkParam}
end

function qk_param_from_complex(value)
    @ccall libqiskit.qk_param_from_complex(value::QkComplex64)::Ptr{QkParam}
end

function qk_param_copy(param)
    @ccall libqiskit.qk_param_copy(param::Ptr{QkParam})::Ptr{QkParam}
end

function qk_param_str(param)
    @ccall libqiskit.qk_param_str(param::Ptr{QkParam})::Ptr{Cchar}
end

function qk_param_add(out, lhs, rhs)
    @ccall libqiskit.qk_param_add(out::Ptr{QkParam}, lhs::Ptr{QkParam}, rhs::Ptr{QkParam})::QkExitCode
end

function qk_param_sub(out, lhs, rhs)
    @ccall libqiskit.qk_param_sub(out::Ptr{QkParam}, lhs::Ptr{QkParam}, rhs::Ptr{QkParam})::QkExitCode
end

function qk_param_mul(out, lhs, rhs)
    @ccall libqiskit.qk_param_mul(out::Ptr{QkParam}, lhs::Ptr{QkParam}, rhs::Ptr{QkParam})::QkExitCode
end

function qk_param_div(out, num, den)
    @ccall libqiskit.qk_param_div(out::Ptr{QkParam}, num::Ptr{QkParam}, den::Ptr{QkParam})::QkExitCode
end

function qk_param_pow(out, base, pow)
    @ccall libqiskit.qk_param_pow(out::Ptr{QkParam}, base::Ptr{QkParam}, pow::Ptr{QkParam})::QkExitCode
end

function qk_param_sin(out, src)
    @ccall libqiskit.qk_param_sin(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_cos(out, src)
    @ccall libqiskit.qk_param_cos(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_tan(out, src)
    @ccall libqiskit.qk_param_tan(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_asin(out, src)
    @ccall libqiskit.qk_param_asin(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_acos(out, src)
    @ccall libqiskit.qk_param_acos(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_atan(out, src)
    @ccall libqiskit.qk_param_atan(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_log(out, src)
    @ccall libqiskit.qk_param_log(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_exp(out, src)
    @ccall libqiskit.qk_param_exp(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_abs(out, src)
    @ccall libqiskit.qk_param_abs(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_sign(out, src)
    @ccall libqiskit.qk_param_sign(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_neg(out, src)
    @ccall libqiskit.qk_param_neg(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_conjugate(out, src)
    @ccall libqiskit.qk_param_conjugate(out::Ptr{QkParam}, src::Ptr{QkParam})::QkExitCode
end

function qk_param_equal(lhs, rhs)
    @ccall libqiskit.qk_param_equal(lhs::Ptr{QkParam}, rhs::Ptr{QkParam})::Bool
end

function qk_param_as_real(param)
    @ccall libqiskit.qk_param_as_real(param::Ptr{QkParam})::Cdouble
end

function qk_param_stride()
    @ccall libqiskit.qk_param_stride()::Csize_t
end

function qk_param_as_int(param, value)
    @ccall libqiskit.qk_param_as_int(param::Ptr{QkParam}, value::Ptr{Int64})::Bool
end

function qk_param_kind(param)
    @ccall libqiskit.qk_param_kind(param::Ptr{QkParam})::QkParamKind
end

function qk_compilation_error_new(msg)
    @ccall libqiskit.qk_compilation_error_new(msg::Ptr{Cchar})::Ptr{QkCompilationError}
end

function qk_compilation_error_str(error)
    @ccall libqiskit.qk_compilation_error_str(error::Ptr{QkCompilationError})::Ptr{Cchar}
end

function qk_compilation_error_free(error)
    @ccall libqiskit.qk_compilation_error_free(error::Ptr{QkCompilationError})::Cvoid
end

function qk_ir_handle_new(name, table)
    @ccall libqiskit.qk_ir_handle_new(name::Ptr{Cchar}, table::Ptr{QkVtableEntry})::Ptr{QkIrHandle}
end

function qk_ir_handle_builtin(ty)
    @ccall libqiskit.qk_ir_handle_builtin(ty::UInt32)::Ptr{QkIrHandle}
end

function qk_ir_handle_free(handle)
    @ccall libqiskit.qk_ir_handle_free(handle::Ptr{QkIrHandle})::Cvoid
end

function qk_pass_vtable_new(name, ir_in, ir_out, table)
    @ccall libqiskit.qk_pass_vtable_new(name::Ptr{Cchar}, ir_in::Ptr{QkIrHandle}, ir_out::Ptr{QkIrHandle}, table::Ptr{QkVtableEntry})::Ptr{QkPassVtable}
end

function qk_pass_vtable_free(vtable)
    @ccall libqiskit.qk_pass_vtable_free(vtable::Ptr{QkPassVtable})::Cvoid
end

function qk_pass_new(data, vtable)
    @ccall libqiskit.qk_pass_new(data::Ptr{Cvoid}, vtable::Ptr{QkPassVtable})::Ptr{QkPass}
end

function qk_pass_free(pass)
    @ccall libqiskit.qk_pass_free(pass::Ptr{QkPass})::Cvoid
end

function qk_passmanager_new()
    @ccall libqiskit.qk_passmanager_new()::Ptr{QkPassManager}
end

function qk_passmanager_free(pm)
    @ccall libqiskit.qk_passmanager_free(pm::Ptr{QkPassManager})::Cvoid
end

function qk_passmanager_push_pass(pm, pass)
    @ccall libqiskit.qk_passmanager_push_pass(pm::Ptr{QkPassManager}, pass::Ptr{QkPass})::QkExitCode
end

function qk_passmanager_run_simple(pm, ir, ir_in_handle, ir_out_handle, error)
    @ccall libqiskit.qk_passmanager_run_simple(pm::Ptr{QkPassManager}, ir::Ptr{Cvoid}, ir_in_handle::Ptr{QkIrHandle}, ir_out_handle::Ptr{QkIrHandle}, error::Ptr{Ptr{QkCompilationError}})::Ptr{Cvoid}
end

function qk_qpy_read_min_version()
    @ccall libqiskit.qk_qpy_read_min_version()::UInt8
end

function qk_qpy_write_min_version()
    @ccall libqiskit.qk_qpy_write_min_version()::UInt8
end

function qk_qpy_dump_file(circuits, num_circuits, filename, error)
    @ccall libqiskit.qk_qpy_dump_file(circuits::Ptr{Ptr{QkCircuit}}, num_circuits::Csize_t, filename::Ptr{Cchar}, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_qpy_dump_file_with_version(circuits, num_circuits, filename, version, error)
    @ccall libqiskit.qk_qpy_dump_file_with_version(circuits::Ptr{Ptr{QkCircuit}}, num_circuits::Csize_t, filename::Ptr{Cchar}, version::UInt8, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_qpy_load_file(circuits, filename, error)
    @ccall libqiskit.qk_qpy_load_file(circuits::Ptr{QkQpyLoadedCircuits}, filename::Ptr{Cchar}, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_qpy_dump_buffer(circuits, num_circuits, buffer, size, error)
    @ccall libqiskit.qk_qpy_dump_buffer(circuits::Ptr{Ptr{QkCircuit}}, num_circuits::Csize_t, buffer::Ptr{Ptr{UInt8}}, size::Ptr{Csize_t}, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_qpy_dump_buffer_with_version(circuits, num_circuits, buffer, size, version, error)
    @ccall libqiskit.qk_qpy_dump_buffer_with_version(circuits::Ptr{Ptr{QkCircuit}}, num_circuits::Csize_t, buffer::Ptr{Ptr{UInt8}}, size::Ptr{Csize_t}, version::UInt8, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_qpy_load_buffer(circuits, buffer, size, error)
    @ccall libqiskit.qk_qpy_load_buffer(circuits::Ptr{QkQpyLoadedCircuits}, buffer::Ptr{UInt8}, size::Csize_t, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_qpy_loaded_circuits_clear(circuits)
    @ccall libqiskit.qk_qpy_loaded_circuits_clear(circuits::Ptr{QkQpyLoadedCircuits})::Cvoid
end

function qk_qpy_free_buffer(buffer, size)
    @ccall libqiskit.qk_qpy_free_buffer(buffer::Ptr{UInt8}, size::Csize_t)::Cvoid
end

function qk_obs_zero(num_qubits)
    @ccall libqiskit.qk_obs_zero(num_qubits::UInt32)::Ptr{QkObs}
end

function qk_obs_identity(num_qubits)
    @ccall libqiskit.qk_obs_identity(num_qubits::UInt32)::Ptr{QkObs}
end

function qk_obs_with_capacity(num_qubits, num_terms, num_bit_terms)
    @ccall libqiskit.qk_obs_with_capacity(num_qubits::UInt32, num_terms::Csize_t, num_bit_terms::Csize_t)::Ptr{QkObs}
end

function qk_obs_new(num_qubits, num_terms, num_bits, coeffs, bit_terms, indices, boundaries)
    @ccall libqiskit.qk_obs_new(num_qubits::UInt32, num_terms::UInt64, num_bits::UInt64, coeffs::Ptr{QkComplex64}, bit_terms::Ptr{QkBitTerm}, indices::Ptr{UInt32}, boundaries::Ptr{Csize_t})::Ptr{QkObs}
end

function qk_obs_free(obs)
    @ccall libqiskit.qk_obs_free(obs::Ptr{QkObs})::Cvoid
end

function qk_obs_add_term(obs, cterm)
    @ccall libqiskit.qk_obs_add_term(obs::Ptr{QkObs}, cterm::Ptr{QkObsTerm})::QkExitCode
end

function qk_obs_term(obs, index, out)
    @ccall libqiskit.qk_obs_term(obs::Ptr{QkObs}, index::UInt64, out::Ptr{QkObsTerm})::QkExitCode
end

function qk_obs_num_terms(obs)
    @ccall libqiskit.qk_obs_num_terms(obs::Ptr{QkObs})::Csize_t
end

function qk_obs_num_qubits(obs)
    @ccall libqiskit.qk_obs_num_qubits(obs::Ptr{QkObs})::UInt32
end

function qk_obs_len(obs)
    @ccall libqiskit.qk_obs_len(obs::Ptr{QkObs})::Csize_t
end

function qk_obs_coeffs(obs)
    @ccall libqiskit.qk_obs_coeffs(obs::Ptr{QkObs})::Ptr{QkComplex64}
end

function qk_obs_indices(obs)
    @ccall libqiskit.qk_obs_indices(obs::Ptr{QkObs})::Ptr{UInt32}
end

function qk_obs_boundaries(obs)
    @ccall libqiskit.qk_obs_boundaries(obs::Ptr{QkObs})::Ptr{Csize_t}
end

function qk_obs_bit_terms(obs)
    @ccall libqiskit.qk_obs_bit_terms(obs::Ptr{QkObs})::Ptr{QkBitTerm}
end

function qk_obs_multiply(obs, coeff)
    @ccall libqiskit.qk_obs_multiply(obs::Ptr{QkObs}, coeff::Ptr{QkComplex64})::Ptr{QkObs}
end

function qk_obs_multiply_inplace(obs, coeff)
    @ccall libqiskit.qk_obs_multiply_inplace(obs::Ptr{QkObs}, coeff::Ptr{QkComplex64})::Cvoid
end

function qk_obs_add(left, right)
    @ccall libqiskit.qk_obs_add(left::Ptr{QkObs}, right::Ptr{QkObs})::Ptr{QkObs}
end

function qk_obs_add_inplace(left, right)
    @ccall libqiskit.qk_obs_add_inplace(left::Ptr{QkObs}, right::Ptr{QkObs})::Cvoid
end

function qk_obs_scaled_add(left, right, factor)
    @ccall libqiskit.qk_obs_scaled_add(left::Ptr{QkObs}, right::Ptr{QkObs}, factor::Ptr{QkComplex64})::Ptr{QkObs}
end

function qk_obs_scaled_add_inplace(left, right, factor)
    @ccall libqiskit.qk_obs_scaled_add_inplace(left::Ptr{QkObs}, right::Ptr{QkObs}, factor::Ptr{QkComplex64})::Cvoid
end

function qk_obs_compose(first, second)
    @ccall libqiskit.qk_obs_compose(first::Ptr{QkObs}, second::Ptr{QkObs})::Ptr{QkObs}
end

function qk_obs_compose_map(first, second, qargs)
    @ccall libqiskit.qk_obs_compose_map(first::Ptr{QkObs}, second::Ptr{QkObs}, qargs::Ptr{UInt32})::Ptr{QkObs}
end

function qk_obs_apply_layout(obs, layout, num_qubits)
    @ccall libqiskit.qk_obs_apply_layout(obs::Ptr{QkObs}, layout::Ptr{UInt32}, num_qubits::UInt32)::QkExitCode
end

function qk_obs_canonicalize(obs, tol)
    @ccall libqiskit.qk_obs_canonicalize(obs::Ptr{QkObs}, tol::Cdouble)::Ptr{QkObs}
end

function qk_obs_copy(obs)
    @ccall libqiskit.qk_obs_copy(obs::Ptr{QkObs})::Ptr{QkObs}
end

function qk_obs_equal(obs, other)
    @ccall libqiskit.qk_obs_equal(obs::Ptr{QkObs}, other::Ptr{QkObs})::Bool
end

function qk_obs_str(obs)
    @ccall libqiskit.qk_obs_str(obs::Ptr{QkObs})::Ptr{Cchar}
end

function qk_str_free(string)
    @ccall libqiskit.qk_str_free(string::Ptr{Cchar})::Cvoid
end

function qk_obsterm_str(term)
    @ccall libqiskit.qk_obsterm_str(term::Ptr{QkObsTerm})::Ptr{Cchar}
end

function qk_bitterm_label(bit_term)
    @ccall libqiskit.qk_bitterm_label(bit_term::QkBitTerm)::UInt8
end

function qk_neighbors_is_all_to_all(neighbors)
    @ccall libqiskit.qk_neighbors_is_all_to_all(neighbors::Ptr{QkNeighbors})::Bool
end

function qk_neighbors_from_target(target, neighbors)
    @ccall libqiskit.qk_neighbors_from_target(target::Ptr{QkTarget}, neighbors::Ptr{QkNeighbors})::Bool
end

function qk_neighbors_clear(neighbors)
    @ccall libqiskit.qk_neighbors_clear(neighbors::Ptr{QkNeighbors})::Cvoid
end

function qk_transpiler_pass_standalone_basis_translator(circuit, target, min_qubits)
    @ccall libqiskit.qk_transpiler_pass_standalone_basis_translator(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, min_qubits::Csize_t)::Cvoid
end

function qk_transpiler_pass_standalone_commutative_cancellation(circuit, target, approximation_degree)
    @ccall libqiskit.qk_transpiler_pass_standalone_commutative_cancellation(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, approximation_degree::Cdouble)::QkExitCode
end

function qk_transpiler_pass_standalone_consolidate_blocks(circuit, target, approximation_degree, force_consolidate)
    @ccall libqiskit.qk_transpiler_pass_standalone_consolidate_blocks(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, approximation_degree::Cdouble, force_consolidate::Bool)::Cvoid
end

function qk_transpiler_pass_standalone_convert_to_pauli_rotations(circuit)
    @ccall libqiskit.qk_transpiler_pass_standalone_convert_to_pauli_rotations(circuit::Ptr{QkCircuit})::Cvoid
end

function qk_transpiler_pass_standalone_elide_permutations(circuit)
    @ccall libqiskit.qk_transpiler_pass_standalone_elide_permutations(circuit::Ptr{QkCircuit})::Ptr{QkTranspileLayout}
end

function qk_transpiler_pass_elide_permutations(dag)
    @ccall libqiskit.qk_transpiler_pass_elide_permutations(dag::Ptr{QkDag})::Ptr{QkTranspileLayout}
end

function qk_transpiler_pass_standalone_check_gate_direction(circuit, target)
    @ccall libqiskit.qk_transpiler_pass_standalone_check_gate_direction(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget})::Bool
end

function qk_transpiler_pass_standalone_gate_direction(circuit, target)
    @ccall libqiskit.qk_transpiler_pass_standalone_gate_direction(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget})::Cvoid
end

function qk_transpiler_pass_check_gate_direction(dag, target)
    @ccall libqiskit.qk_transpiler_pass_check_gate_direction(dag::Ptr{QkDag}, target::Ptr{QkTarget})::Bool
end

function qk_transpiler_pass_gate_direction(dag, target)
    @ccall libqiskit.qk_transpiler_pass_gate_direction(dag::Ptr{QkDag}, target::Ptr{QkTarget})::Cvoid
end

function qk_transpiler_pass_standalone_inverse_cancellation(circuit)
    @ccall libqiskit.qk_transpiler_pass_standalone_inverse_cancellation(circuit::Ptr{QkCircuit})::Cvoid
end

function qk_transpiler_pass_standalone_litinski_transformation(circuit, fix_clifford)
    @ccall libqiskit.qk_transpiler_pass_standalone_litinski_transformation(circuit::Ptr{QkCircuit}, fix_clifford::Bool)::Cvoid
end

function qk_transpiler_standalone_optimize_1q_sequences(circuit, target)
    @ccall libqiskit.qk_transpiler_standalone_optimize_1q_sequences(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget})::Cvoid
end

function qk_transpiler_pass_standalone_optimize_1q_sequences(circuit, target)
    @ccall libqiskit.qk_transpiler_pass_standalone_optimize_1q_sequences(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget})::Cvoid
end

function qk_transpiler_pass_optimize_1q_sequences(dag, target)
    @ccall libqiskit.qk_transpiler_pass_optimize_1q_sequences(dag::Ptr{QkDag}, target::Ptr{QkTarget})::Cvoid
end

function qk_transpiler_pass_standalone_remove_diagonal_gates_before_measure(circuit)
    @ccall libqiskit.qk_transpiler_pass_standalone_remove_diagonal_gates_before_measure(circuit::Ptr{QkCircuit})::Cvoid
end

function qk_transpiler_pass_remove_diagonal_gates_before_measure(dag)
    @ccall libqiskit.qk_transpiler_pass_remove_diagonal_gates_before_measure(dag::Ptr{QkDag})::Cvoid
end

function qk_transpiler_pass_standalone_remove_identity_equivalent(circuit, target, approximation_degree)
    @ccall libqiskit.qk_transpiler_pass_standalone_remove_identity_equivalent(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, approximation_degree::Cdouble)::Cvoid
end

function qk_transpiler_pass_remove_identity_equivalent(dag, target, approximation_degree)
    @ccall libqiskit.qk_transpiler_pass_remove_identity_equivalent(dag::Ptr{QkDag}, target::Ptr{QkTarget}, approximation_degree::Cdouble)::Cvoid
end

function qk_sabre_layout_options_default()
    @ccall libqiskit.qk_sabre_layout_options_default()::QkSabreLayoutOptions
end

function qk_transpiler_pass_standalone_sabre_layout(circuit, target, options)
    @ccall libqiskit.qk_transpiler_pass_standalone_sabre_layout(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, options::Ptr{QkSabreLayoutOptions})::Ptr{QkTranspileLayout}
end

function qk_transpiler_pass_standalone_split_2q_unitaries(circuit, requested_fidelity, split_swaps)
    @ccall libqiskit.qk_transpiler_pass_standalone_split_2q_unitaries(circuit::Ptr{QkCircuit}, requested_fidelity::Cdouble, split_swaps::Bool)::Ptr{QkTranspileLayout}
end

function qk_transpiler_pass_split_2q_unitaries(dag, requested_fidelity, split_swaps)
    @ccall libqiskit.qk_transpiler_pass_split_2q_unitaries(dag::Ptr{QkDag}, requested_fidelity::Cdouble, split_swaps::Bool)::Ptr{QkTranspileLayout}
end

function qk_transpiler_pass_standalone_2q_peephole_optimization(circuit, target, approximation_degree)
    @ccall libqiskit.qk_transpiler_pass_standalone_2q_peephole_optimization(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, approximation_degree::Cdouble)::Cvoid
end

function qk_transpiler_pass_2q_peephole_optimization(dag, target, approximation_degree)
    @ccall libqiskit.qk_transpiler_pass_2q_peephole_optimization(dag::Ptr{QkDag}, target::Ptr{QkTarget}, approximation_degree::Cdouble)::Cvoid
end

function qk_transpiler_pass_standalone_unitary_synthesis(circuit, target, min_qubits, approximation_degree)
    @ccall libqiskit.qk_transpiler_pass_standalone_unitary_synthesis(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, min_qubits::Csize_t, approximation_degree::Cdouble)::Cvoid
end

function qk_vf2_layout_result_has_match(layout)
    @ccall libqiskit.qk_vf2_layout_result_has_match(layout::Ptr{QkVF2LayoutResult})::Bool
end

function qk_vf2_layout_result_has_improvement(layout)
    @ccall libqiskit.qk_vf2_layout_result_has_improvement(layout::Ptr{QkVF2LayoutResult})::Bool
end

function qk_vf2_layout_result_map_virtual_qubit(layout, qubit)
    @ccall libqiskit.qk_vf2_layout_result_map_virtual_qubit(layout::Ptr{QkVF2LayoutResult}, qubit::UInt32)::UInt32
end

function qk_vf2_layout_result_free(layout)
    @ccall libqiskit.qk_vf2_layout_result_free(layout::Ptr{QkVF2LayoutResult})::Cvoid
end

function qk_vf2_layout_configuration_new()
    @ccall libqiskit.qk_vf2_layout_configuration_new()::Ptr{QkVF2LayoutConfiguration}
end

function qk_vf2_layout_configuration_free(config)
    @ccall libqiskit.qk_vf2_layout_configuration_free(config::Ptr{QkVF2LayoutConfiguration})::Cvoid
end

function qk_vf2_layout_configuration_set_call_limit(config, before, after)
    @ccall libqiskit.qk_vf2_layout_configuration_set_call_limit(config::Ptr{QkVF2LayoutConfiguration}, before::Int64, after::Int64)::Cvoid
end

function qk_vf2_layout_configuration_set_time_limit(config, limit)
    @ccall libqiskit.qk_vf2_layout_configuration_set_time_limit(config::Ptr{QkVF2LayoutConfiguration}, limit::Cdouble)::Cvoid
end

function qk_vf2_layout_configuration_set_max_trials(config, limit)
    @ccall libqiskit.qk_vf2_layout_configuration_set_max_trials(config::Ptr{QkVF2LayoutConfiguration}, limit::UInt64)::Cvoid
end

function qk_vf2_layout_configuration_set_shuffle_seed(config, seed)
    @ccall libqiskit.qk_vf2_layout_configuration_set_shuffle_seed(config::Ptr{QkVF2LayoutConfiguration}, seed::UInt64)::Cvoid
end

function qk_vf2_layout_configuration_set_score_initial(config, score_initial)
    @ccall libqiskit.qk_vf2_layout_configuration_set_score_initial(config::Ptr{QkVF2LayoutConfiguration}, score_initial::Bool)::Cvoid
end

function qk_transpiler_pass_standalone_vf2_layout_average(circuit, target, config, strict_direction)
    @ccall libqiskit.qk_transpiler_pass_standalone_vf2_layout_average(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, config::Ptr{QkVF2LayoutConfiguration}, strict_direction::Bool)::Ptr{QkVF2LayoutResult}
end

function qk_transpiler_pass_standalone_vf2_layout_exact(circuit, target, config)
    @ccall libqiskit.qk_transpiler_pass_standalone_vf2_layout_exact(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, config::Ptr{QkVF2LayoutConfiguration})::Ptr{QkVF2LayoutResult}
end

function qk_transpiler_pass_standalone_vf2_layout(circuit, target, strict_direction, call_limit, time_limit, max_trials)
    @ccall libqiskit.qk_transpiler_pass_standalone_vf2_layout(circuit::Ptr{QkCircuit}, target::Ptr{QkTarget}, strict_direction::Bool, call_limit::Int64, time_limit::Cdouble, max_trials::Int64)::Ptr{QkVF2LayoutResult}
end

function qk_target_new(num_qubits)
    @ccall libqiskit.qk_target_new(num_qubits::UInt32)::Ptr{QkTarget}
end

function qk_target_num_qubits(target)
    @ccall libqiskit.qk_target_num_qubits(target::Ptr{QkTarget})::UInt32
end

function qk_target_dt(target)
    @ccall libqiskit.qk_target_dt(target::Ptr{QkTarget})::Cdouble
end

function qk_target_granularity(target)
    @ccall libqiskit.qk_target_granularity(target::Ptr{QkTarget})::UInt32
end

function qk_target_min_length(target)
    @ccall libqiskit.qk_target_min_length(target::Ptr{QkTarget})::UInt32
end

function qk_target_pulse_alignment(target)
    @ccall libqiskit.qk_target_pulse_alignment(target::Ptr{QkTarget})::UInt32
end

function qk_target_acquire_alignment(target)
    @ccall libqiskit.qk_target_acquire_alignment(target::Ptr{QkTarget})::UInt32
end

function qk_target_set_dt(target, dt)
    @ccall libqiskit.qk_target_set_dt(target::Ptr{QkTarget}, dt::Cdouble)::QkExitCode
end

function qk_target_set_granularity(target, granularity)
    @ccall libqiskit.qk_target_set_granularity(target::Ptr{QkTarget}, granularity::UInt32)::QkExitCode
end

function qk_target_set_min_length(target, min_length)
    @ccall libqiskit.qk_target_set_min_length(target::Ptr{QkTarget}, min_length::UInt32)::QkExitCode
end

function qk_target_set_pulse_alignment(target, pulse_alignment)
    @ccall libqiskit.qk_target_set_pulse_alignment(target::Ptr{QkTarget}, pulse_alignment::UInt32)::QkExitCode
end

function qk_target_set_acquire_alignment(target, acquire_alignment)
    @ccall libqiskit.qk_target_set_acquire_alignment(target::Ptr{QkTarget}, acquire_alignment::UInt32)::QkExitCode
end

function qk_target_copy(target)
    @ccall libqiskit.qk_target_copy(target::Ptr{QkTarget})::Ptr{QkTarget}
end

function qk_target_free(target)
    @ccall libqiskit.qk_target_free(target::Ptr{QkTarget})::Cvoid
end

function qk_target_entry_new(operation)
    @ccall libqiskit.qk_target_entry_new(operation::QkGate)::Ptr{QkTargetEntry}
end

function qk_target_entry_new_measure()
    @ccall libqiskit.qk_target_entry_new_measure()::Ptr{QkTargetEntry}
end

function qk_target_entry_new_reset()
    @ccall libqiskit.qk_target_entry_new_reset()::Ptr{QkTargetEntry}
end

function qk_target_entry_new_fixed(operation, params, name)
    @ccall libqiskit.qk_target_entry_new_fixed(operation::QkGate, params::Ptr{Cdouble}, name::Ptr{Cchar})::Ptr{QkTargetEntry}
end

function qk_target_entry_num_properties(entry)
    @ccall libqiskit.qk_target_entry_num_properties(entry::Ptr{QkTargetEntry})::Csize_t
end

function qk_target_entry_free(entry)
    @ccall libqiskit.qk_target_entry_free(entry::Ptr{QkTargetEntry})::Cvoid
end

function qk_target_entry_add_property(entry, qargs, num_qubits, duration, error)
    @ccall libqiskit.qk_target_entry_add_property(entry::Ptr{QkTargetEntry}, qargs::Ptr{UInt32}, num_qubits::UInt32, duration::Cdouble, error::Cdouble)::QkExitCode
end

function qk_target_entry_set_name(entry, name)
    @ccall libqiskit.qk_target_entry_set_name(entry::Ptr{QkTargetEntry}, name::Ptr{Cchar})::QkExitCode
end

function qk_target_add_instruction(target, target_entry)
    @ccall libqiskit.qk_target_add_instruction(target::Ptr{QkTarget}, target_entry::Ptr{QkTargetEntry})::QkExitCode
end

function qk_target_update_property(target, instruction, qargs, num_qubits, duration, error)
    @ccall libqiskit.qk_target_update_property(target::Ptr{QkTarget}, instruction::QkGate, qargs::Ptr{UInt32}, num_qubits::UInt32, duration::Cdouble, error::Cdouble)::QkExitCode
end

function qk_target_num_instructions(target)
    @ccall libqiskit.qk_target_num_instructions(target::Ptr{QkTarget})::Csize_t
end

function qk_target_instruction_supported(target, operation_name, qargs, params)
    @ccall libqiskit.qk_target_instruction_supported(target::Ptr{QkTarget}, operation_name::Ptr{Cchar}, qargs::Ptr{UInt32}, params::Ptr{Ptr{QkParam}})::Bool
end

function qk_target_op_index(target, name)
    @ccall libqiskit.qk_target_op_index(target::Ptr{QkTarget}, name::Ptr{Cchar})::Csize_t
end

function qk_target_op_name(target, index)
    @ccall libqiskit.qk_target_op_name(target::Ptr{QkTarget}, index::Csize_t)::Ptr{Cchar}
end

function qk_target_op_num_properties(target, index)
    @ccall libqiskit.qk_target_op_num_properties(target::Ptr{QkTarget}, index::Csize_t)::Csize_t
end

function qk_target_op_qargs_index(target, op_idx, qargs)
    @ccall libqiskit.qk_target_op_qargs_index(target::Ptr{QkTarget}, op_idx::Csize_t, qargs::Ptr{UInt32})::Csize_t
end

function qk_target_op_qargs(target, op_idx, qarg_idx, qargs_out, qargs_len)
    @ccall libqiskit.qk_target_op_qargs(target::Ptr{QkTarget}, op_idx::Csize_t, qarg_idx::Csize_t, qargs_out::Ptr{Ptr{UInt32}}, qargs_len::Ptr{UInt32})::Cvoid
end

function qk_target_op_props(target, op_idx, qarg_idx, inst_props)
    @ccall libqiskit.qk_target_op_props(target::Ptr{QkTarget}, op_idx::Csize_t, qarg_idx::Csize_t, inst_props::Ptr{QkInstructionProperties})::Cvoid
end

function qk_target_op_get(target, index, out_op)
    @ccall libqiskit.qk_target_op_get(target::Ptr{QkTarget}, index::Csize_t, out_op::Ptr{QkTargetOp})::Cvoid
end

function qk_target_op_gate(target, index)
    @ccall libqiskit.qk_target_op_gate(target::Ptr{QkTarget}, index::Csize_t)::QkGate
end

function qk_target_op_clear(op)
    @ccall libqiskit.qk_target_op_clear(op::Ptr{QkTargetOp})::Cvoid
end

function qk_transpile_state_new(state)
    @ccall libqiskit.qk_transpile_state_new(state::Ptr{Ptr{QkTranspilerStageState}})::Cvoid
end

function qk_transpile_state_free(state)
    @ccall libqiskit.qk_transpile_state_free(state::Ptr{QkTranspilerStageState})::Cvoid
end

function qk_transpile_state_layout(state)
    @ccall libqiskit.qk_transpile_state_layout(state::Ptr{QkTranspilerStageState})::Ptr{QkTranspileLayout}
end

function qk_transpile_state_layout_set(state, layout)
    @ccall libqiskit.qk_transpile_state_layout_set(state::Ptr{QkTranspilerStageState}, layout::Ptr{QkTranspileLayout})::Cvoid
end

function qk_transpiler_default_options()
    @ccall libqiskit.qk_transpiler_default_options()::QkTranspileOptions
end

function qk_transpile_stage_init(dag, target, options, state, error)
    @ccall libqiskit.qk_transpile_stage_init(dag::Ptr{QkDag}, target::Ptr{QkTarget}, options::Ptr{QkTranspileOptions}, state::Ptr{Ptr{QkTranspilerStageState}}, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_transpile_stage_routing(dag, target, options, state, error)
    @ccall libqiskit.qk_transpile_stage_routing(dag::Ptr{QkDag}, target::Ptr{QkTarget}, options::Ptr{QkTranspileOptions}, state::Ptr{QkTranspilerStageState}, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_transpile_stage_optimization(dag, target, options, error, state)
    @ccall libqiskit.qk_transpile_stage_optimization(dag::Ptr{QkDag}, target::Ptr{QkTarget}, options::Ptr{QkTranspileOptions}, error::Ptr{Ptr{Cchar}}, state::Ptr{QkTranspilerStageState})::QkExitCode
end

function qk_transpile_stage_translation(dag, target, options, error)
    @ccall libqiskit.qk_transpile_stage_translation(dag::Ptr{QkDag}, target::Ptr{QkTarget}, options::Ptr{QkTranspileOptions}, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_transpile_stage_layout(dag, target, options, state, error)
    @ccall libqiskit.qk_transpile_stage_layout(dag::Ptr{QkDag}, target::Ptr{QkTarget}, options::Ptr{QkTranspileOptions}, state::Ptr{Ptr{QkTranspilerStageState}}, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_transpile(qc, target, options, result, error)
    @ccall libqiskit.qk_transpile(qc::Ptr{QkCircuit}, target::Ptr{QkTarget}, options::Ptr{QkTranspileOptions}, result::Ptr{QkTranspileResult}, error::Ptr{Ptr{Cchar}})::QkExitCode
end

function qk_transpile_layout_num_input_qubits(layout)
    @ccall libqiskit.qk_transpile_layout_num_input_qubits(layout::Ptr{QkTranspileLayout})::UInt32
end

function qk_transpile_layout_num_output_qubits(layout)
    @ccall libqiskit.qk_transpile_layout_num_output_qubits(layout::Ptr{QkTranspileLayout})::UInt32
end

function qk_transpile_layout_initial_layout(layout, filter_ancillas, initial_layout)
    @ccall libqiskit.qk_transpile_layout_initial_layout(layout::Ptr{QkTranspileLayout}, filter_ancillas::Bool, initial_layout::Ptr{UInt32})::Bool
end

function qk_transpile_layout_output_permutation(layout, output_permutation)
    @ccall libqiskit.qk_transpile_layout_output_permutation(layout::Ptr{QkTranspileLayout}, output_permutation::Ptr{UInt32})::Bool
end

function qk_transpile_layout_final_layout(layout, filter_ancillas, final_layout)
    @ccall libqiskit.qk_transpile_layout_final_layout(layout::Ptr{QkTranspileLayout}, filter_ancillas::Bool, final_layout::Ptr{UInt32})::Cvoid
end

function qk_transpile_layout_generate_from_mapping(original_dag, target, qubit_mapping)
    @ccall libqiskit.qk_transpile_layout_generate_from_mapping(original_dag::Ptr{QkDag}, target::Ptr{QkTarget}, qubit_mapping::Ptr{UInt32})::Ptr{QkTranspileLayout}
end

function qk_transpile_layout_free(layout)
    @ccall libqiskit.qk_transpile_layout_free(layout::Ptr{QkTranspileLayout})::Cvoid
end

# Skipping MacroDefinition: Qk_DEPRECATED_FN __attribute__ ( ( deprecated ) )

const QISKIT_RELEASE_LEVEL_DEV = 0x0a

const QISKIT_RELEASE_LEVEL_BETA = 0x0b

const QISKIT_RELEASE_LEVEL_RC = 0x0c

const QISKIT_RELEASE_LEVEL_FINAL = 0x0f

const QISKIT_VERSION_MAJOR = 2

const QISKIT_VERSION_MINOR = 6

const QISKIT_VERSION_PATCH = 0

const QISKIT_RELEASE_LEVEL = QISKIT_RELEASE_LEVEL_FINAL

const QISKIT_RELEASE_SERIAL = 0

const QISKIT_VERSION = "2.6.0"

# exports
const PREFIXES = ["Qk", "qk_", "QISKIT_"]
for name in names(@__MODULE__; all=true), prefix in PREFIXES
    if startswith(string(name), prefix)
        @eval export $name
    end
end

end # module
