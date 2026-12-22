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

import .LibQiskit: QkParam

"""
    Parameter

Represents a circuit parameter which may hold real, complex, or symbolic values.

The type lives in `Qiskit.C` (and is re-exported by `Qiskit`) because
`CircuitInstruction` holds `Parameter`s for unbound instruction parameters.
Arithmetic and the other methods are defined in `parameter.jl`.

# Constructors

- `Parameter(name::String)` — create a symbolic parameter with the given name.
- `Parameter(value::Real)` — create a parameter holding a real number.
- `Parameter(value::Complex)` — create a parameter holding a complex number.

# Examples

```julia
theta = Parameter("θ")
phi = Parameter("φ")
expr = 2 * theta + sin(phi)
qc.rz(theta, 1)
```
"""
mutable struct Parameter
    ptr::Ptr{QkParam}

    # Takes ownership of `ptr`: it is freed when the `Parameter` is collected.
    function Parameter(ptr::Ptr{QkParam})
        p = new(ptr)
        finalizer(qk_param_free, p)
        p
    end
end

function qk_param_free(param::Ptr{QkParam})::Nothing
    LibQiskit.qk_param_free(param)
    nothing
end

function qk_param_free(p::Parameter)::Nothing
    if p.ptr != C_NULL
        LibQiskit.qk_param_free(p.ptr)
        p.ptr = C_NULL
    end
    nothing
end

function qk_param_new_symbol(name::String)::Ptr{QkParam}
    ptr = LibQiskit.qk_param_new_symbol(name)
    if ptr == C_NULL
        throw(ErrorException("Failed to create parameter symbol."))
    end
    ptr
end

function qk_param_from_double(value::Float64)::Ptr{QkParam}
    ptr = LibQiskit.qk_param_from_double(value)
    if ptr == C_NULL
        throw(ErrorException("Failed to create parameter from double."))
    end
    ptr
end

function qk_param_from_complex(value::ComplexF64)::Ptr{QkParam}
    ptr = LibQiskit.qk_param_from_complex(LibQiskit.QkComplex64(real(value), imag(value)))
    if ptr == C_NULL
        throw(ErrorException("Failed to create parameter from complex."))
    end
    ptr
end

function qk_param_zero()::Ptr{QkParam}
    ptr = LibQiskit.qk_param_zero()
    if ptr == C_NULL
        throw(ErrorException("Failed to create zero parameter."))
    end
    ptr
end

function qk_param_copy(param::Ptr{QkParam})::Ptr{QkParam}
    ptr = LibQiskit.qk_param_copy(param)
    if ptr == C_NULL
        throw(ErrorException("Failed to copy parameter."))
    end
    ptr
end

Parameter(name::String) = Parameter(qk_param_new_symbol(name))
Parameter(value::Real) = Parameter(qk_param_from_double(Float64(value)))
Parameter(value::Complex) = Parameter(qk_param_from_complex(ComplexF64(value)))

# Turn a parameter into a `Float64`.  Unbound (symbolic) parameters have no
# numeric value, so report them as `missing` instead of a `NaN` that silently
# looks like a real result.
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

# Read an instruction parameter as returned by `qk_circuit_get_instruction`:
# a `Float64` when it has a value, a `Parameter` (an independent copy, since the
# instruction frees its own) when it is an unbound expression, and `missing`
# when its kind is unknown (so we cannot safely call `qk_param_*` on it).
function _read_param(p::Ptr{QkParam})::Union{Float64,Parameter,Missing}
    value = _param_as_float(p)
    if ismissing(value) &&
       LibQiskit.qk_param_kind(p) == LibQiskit.QkParamKind_ParameterExpression
        return Parameter(qk_param_copy(p))
    end
    return value
end

function qk_param_str(param::Ptr{QkParam})::String
    cstr = LibQiskit.qk_param_str(param)
    s = unsafe_string(cstr)
    LibQiskit.qk_str_free(cstr)
    s
end

function qk_param_equal(a::Ptr{QkParam}, b::Ptr{QkParam})::Bool
    LibQiskit.qk_param_equal(a, b)
end

function qk_param_as_real(param::Ptr{QkParam})::Float64
    LibQiskit.qk_param_as_real(param)
end

function qk_param_add(out::Ptr{QkParam}, a::Ptr{QkParam}, b::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_add(out, a, b))
    nothing
end

function qk_param_sub(out::Ptr{QkParam}, a::Ptr{QkParam}, b::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_sub(out, a, b))
    nothing
end

function qk_param_mul(out::Ptr{QkParam}, a::Ptr{QkParam}, b::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_mul(out, a, b))
    nothing
end

function qk_param_div(out::Ptr{QkParam}, num::Ptr{QkParam}, den::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_div(out, num, den))
    nothing
end

function qk_param_pow(out::Ptr{QkParam}, base::Ptr{QkParam}, pow::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_pow(out, base, pow))
    nothing
end

function qk_param_sin(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_sin(out, src))
    nothing
end

function qk_param_cos(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_cos(out, src))
    nothing
end

function qk_param_tan(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_tan(out, src))
    nothing
end

function qk_param_asin(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_asin(out, src))
    nothing
end

function qk_param_acos(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_acos(out, src))
    nothing
end

function qk_param_atan(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_atan(out, src))
    nothing
end

function qk_param_log(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_log(out, src))
    nothing
end

function qk_param_exp(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_exp(out, src))
    nothing
end

function qk_param_abs(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_abs(out, src))
    nothing
end

function qk_param_sign(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_sign(out, src))
    nothing
end

function qk_param_neg(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_neg(out, src))
    nothing
end

function qk_param_conjugate(out::Ptr{QkParam}, src::Ptr{QkParam})::Nothing
    check_exit_code(LibQiskit.qk_param_conjugate(out, src))
    nothing
end

export QkParam
export qk_param_free, qk_param_new_symbol, qk_param_from_double, qk_param_from_complex
export qk_param_zero, qk_param_copy, qk_param_str, qk_param_equal, qk_param_as_real
export qk_param_add, qk_param_sub, qk_param_mul, qk_param_div, qk_param_pow
export qk_param_sin, qk_param_cos, qk_param_tan, qk_param_asin, qk_param_acos, qk_param_atan
export qk_param_log,
    qk_param_exp, qk_param_abs, qk_param_sign, qk_param_neg, qk_param_conjugate
