# This code is part of Qiskit.
#
# (C) Copyright IBM 2026.
#
# This code is licensed under the Apache License, Version 2.0. You may
# obtain a copy of this license in the LICENSE.txt file in the root directory
# of this source tree or at http://www.apache.org/licenses/LICENSE-2.0.
#
# Any modifications or derivative works of this code must retain this
# copyright notice, and modified files need to carry a notice indicating
# that they have been altered from the originals.


# Return `ptr`, or throw if it is NULL.  Each wrapper type's
# `Base.unsafe_convert` calls this, so a freed or consumed wrapper is caught
# before it reaches C.
function _check_not_null(ptr::Ptr{T})::Ptr{T} where {T}
    ptr == C_NULL && throw(ArgumentError("Ptr{$(nameof(T))} is NULL."))
    ptr
end
