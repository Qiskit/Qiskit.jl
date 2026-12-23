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

module Qiskit

using Compat

include(joinpath(@__DIR__, "..", "lib", "LibQiskitUnchecked.jl"))

"""
    Qiskit.LibQiskit

The Qiskit C API, with exit codes checked.  Each `qk_*` function that returns a
`QkExitCode` in C throws an exception instead when the code is not
`QkExitCode_Success`, and returns `nothing` otherwise.  If the C function takes
an `error` out-parameter, the Julia function omits it and includes the message
in the exception.  Every other name is `Qiskit.LibQiskitUnchecked`'s, unchanged.

Arguments and indices follow the C API, so qubit indices are 0-based.  The
wrapper types (`QuantumCircuit`, `Target`, etc.) can be passed where the C API
expects a pointer.  The `qk_*_free` functions and `qk_target_add_instruction`
take ownership of such a pointer.  Their methods for the wrapper types clear
the wrapper's pointer too, so it is not freed a second time.
"""
module LibQiskit

import ..LibQiskitUnchecked

include(joinpath(@__DIR__, "..", "lib", "checked.jl"))

let checked = Set(names(@__MODULE__))
    for name in names(LibQiskitUnchecked)
        name in checked && continue
        any(p -> startswith(string(name), p), ("Qk", "qk_", "QISKIT_")) || continue
        @eval import ..LibQiskitUnchecked: $name
        @eval export $name
    end
end

include("exit_code.jl")

end # module LibQiskit

using .LibQiskit

include("pointers.jl")
include("parameter.jl")
include("circuit.jl")
include("target.jl")
include("transpile.jl")
include("observable.jl")
include("dag.jl")

end # module Qiskit
