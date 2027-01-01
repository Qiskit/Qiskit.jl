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

# Append the C-provided description, when there is one, to our own summary of the
# exit code.  The C string belongs to the caller; we only read it.
function _throw_exit_code(error_string::Ptr{Cchar}, summary::AbstractString)
    if error_string != C_NULL
        detail = unsafe_string(error_string)
        if !isempty(detail)
            throw(ErrorException("$(rstrip(summary, '.')): $detail"))
        end
    end
    throw(ErrorException(summary))
end

# Throw an informative exception unless `code` is `QkExitCode_Success`.
#
# `error_string`, when non-NULL, is a C string that the failing function wrote a
# description of the problem into; it is appended to the message.  The pointer is
# only read here, so the caller remains responsible for freeing it (with
# `qk_str_free`) after this function returns or throws.
function check_exit_code(
    code::QkExitCode,
    error_string::Ptr{Cchar}=Ptr{Cchar}(C_NULL),
)::Nothing
    code == QkExitCode_Success && return
    # `_EXIT_CODE_MESSAGES` is generated into `lib/LibQiskit.jl`, which includes this file.
    summary = get(
        _EXIT_CODE_MESSAGES,
        code,
        "Unrecognized error code from Qiskit: $(Integer(code))",
    )
    _throw_exit_code(error_string, summary)
end

export check_exit_code
