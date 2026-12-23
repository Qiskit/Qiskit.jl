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
    Parameter

Represents a circuit parameter which may hold real, complex, or symbolic values.

# Constructors

- `Parameter(name::String)` — create a symbolic parameter with the given name.
- `Parameter(value::Real)` — create a parameter holding a real number.
- `Parameter(value::Complex)` — create a parameter holding a complex number.

# Examples

```julia
using Qiskit.Operations

theta = Parameter("θ")
phi = Parameter("φ")
expr = 2 * theta + sin(phi)
qc = QuantumCircuit(1)
rz!(qc, expr, 1)
```
"""
mutable struct Parameter
    ptr::Ptr{QkParam}

    # Takes ownership of `ptr`: it is freed when the `Parameter` is collected.
    function Parameter(ptr::Ptr{QkParam})
        p = new(_check_not_null(ptr))
        finalizer(qk_param_free, p)
        p
    end
end

function LibQiskit.qk_param_free(p::Parameter)::Nothing
    if p.ptr != C_NULL
        qk_param_free(p.ptr)
        p.ptr = C_NULL
    end
    nothing
end

Base.unsafe_convert(::Type{Ptr{QkParam}}, p::Parameter) = _check_not_null(p.ptr)

Parameter(name::String) = Parameter(qk_param_new_symbol(name))
Parameter(value::Real) = Parameter(qk_param_from_double(Float64(value)))
Parameter(value::Complex) =
    Parameter(qk_param_from_complex(QkComplex64(real(value), imag(value))))

# Turn a parameter into a `Float64`.  Unbound (symbolic) parameters have no
# numeric value, so report them as `missing` instead of a `NaN` that silently
# looks like a real result.  `p` is a `Parameter` or a `Ptr{QkParam}`.
function _param_as_float(p)::Union{Float64,Missing}
    kind = qk_param_kind(p)
    if kind == QkParamKind_Real
        return qk_param_as_real(p)
    elseif kind == QkParamKind_Int
        value = Ref{Int64}(0)
        qk_param_as_int(p, value)
        return Float64(value[])
    elseif kind == QkParamKind_ParameterExpression
        # An expression whose symbols are all bound still evaluates to a real
        # number, so only treat it as unbound when it comes back as NaN.
        value = qk_param_as_real(p)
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
    if ismissing(value) && qk_param_kind(p) == QkParamKind_ParameterExpression
        return Parameter(qk_param_copy(p))
    end
    return value
end

Base.copy(p::Parameter)::Parameter = Parameter(qk_param_copy(p))

function Base.string(p::Parameter)::String
    cstr = qk_param_str(p)
    s = unsafe_string(cstr)
    qk_str_free(cstr)
    s
end

function Base.show(io::IO, p::Parameter)
    if p.ptr == C_NULL
        print(io, "Parameter(NULL)")
    else
        print(io, "Parameter($(string(p)))")
    end
end

function Base.:(==)(a::Parameter, b::Parameter)::Bool
    qk_param_equal(a, b)
end

# Consistent with `==`: equal parameters have equal hashes, so `Parameter`s can
# be used in a `Dict` or a `Set`.  Parameters with a value hash that value
# (`+ 0.0` maps `-0.0` to `0.0`, which compare equal).  Unbound ones all share
# a hash: we have no way to ask for their symbols, and hashing their string
# would be wrong if two equal expressions can print differently.
function Base.hash(p::Parameter, h::UInt)
    value = as_real(p)
    ismissing(value) ? hash(:Parameter, h) : hash(value + 0.0, h)
end

# Binop helpers
_param_binop(a::Parameter, b::Parameter, op) =
    (out=Parameter(qk_param_zero()); op(out, a, b); out)
_param_binop(a::Parameter, b::Real, op) = _param_binop(a, Parameter(b), op)
_param_binop(a::Real, b::Parameter, op) = _param_binop(Parameter(a), b, op)

function Base.:+(a::Parameter, b::Parameter)
    _param_binop(a, b, qk_param_add)
end
Base.:+(a::Parameter, b::Real) = _param_binop(a, b, qk_param_add)
Base.:+(a::Real, b::Parameter) = _param_binop(a, b, qk_param_add)

function Base.:-(a::Parameter, b::Parameter)
    _param_binop(a, b, qk_param_sub)
end
Base.:-(a::Parameter, b::Real) = _param_binop(a, b, qk_param_sub)
Base.:-(a::Real, b::Parameter) = _param_binop(a, b, qk_param_sub)

function Base.:*(a::Parameter, b::Parameter)
    _param_binop(a, b, qk_param_mul)
end
Base.:*(a::Parameter, b::Real) = _param_binop(a, b, qk_param_mul)
Base.:*(a::Real, b::Parameter) = _param_binop(a, b, qk_param_mul)

function Base.:/(a::Parameter, b::Parameter)
    _param_binop(a, b, qk_param_div)
end
Base.:/(a::Parameter, b::Real) = _param_binop(a, b, qk_param_div)
Base.:/(a::Real, b::Parameter) = _param_binop(a, b, qk_param_div)

function Base.:^(a::Parameter, b::Parameter)
    _param_binop(a, b, qk_param_pow)
end
Base.:^(a::Parameter, b::Real) = _param_binop(a, b, qk_param_pow)
Base.:^(a::Real, b::Parameter) = _param_binop(a, b, qk_param_pow)

# Unary helpers
_param_unop(a::Parameter, op) = (out=Parameter(qk_param_zero()); op(out, a); out)

function Base.:-(a::Parameter)
    _param_unop(a, qk_param_neg)
end

function Base.conj(a::Parameter)
    _param_unop(a, qk_param_conjugate)
end

function Base.abs(a::Parameter)
    _param_unop(a, qk_param_abs)
end

function Base.sign(a::Parameter)
    _param_unop(a, qk_param_sign)
end

# Trig functions
Base.sin(a::Parameter) = _param_unop(a, qk_param_sin)
Base.cos(a::Parameter) = _param_unop(a, qk_param_cos)
Base.tan(a::Parameter) = _param_unop(a, qk_param_tan)
Base.asin(a::Parameter) = _param_unop(a, qk_param_asin)
Base.acos(a::Parameter) = _param_unop(a, qk_param_acos)
Base.atan(a::Parameter) = _param_unop(a, qk_param_atan)

# Transcendental functions
Base.log(a::Parameter) = _param_unop(a, qk_param_log)
Base.exp(a::Parameter) = _param_unop(a, qk_param_exp)

"""
    as_real(p::Parameter) -> Union{Float64,Missing}

Return the value of the parameter as a `Float64`, or `missing` if it contains
unbound symbolic variables (or is of a kind that has no numeric value). This
matches how `qk_circuit_get_instruction` reports unbound parameters.
"""
as_real(p::Parameter)::Union{Float64,Missing} = _param_as_float(p)

export Parameter, as_real
