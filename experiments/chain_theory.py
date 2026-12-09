"""Constructive link-network experiments inspired by Chain Theory.

The paper's common-support pair and maximally entangled projection supply
the tensors. We additionally choose oriented paths, incoming dual spaces,
and coherent repetition of a closed path. These choices define a sandbox,
not a derivation of the paper's record readout, spacetime, or a QED propagator.

An edge matrix has target rows and source columns. Its vectorization is a
normalized pair ket. Joining adjacent edges with a normalized Bell bra gives
matrix multiplication divided by sqrt(the shared dimension). Incoming dual
spaces let a change of frame act as U_target C U_source^dagger.

The closed transfer leaves a cut index open and includes the Bell factor at
that cut. Its trace is the fully contracted loop. The resolvent sums coherent
repetitions, sum_n z^n T^n, within its convergence disk; z is a formal walk
parameter, not an identified momentum or coupling.
"""

from __future__ import annotations

import json
from collections.abc import Sequence

import numpy as np
from numpy.typing import ArrayLike, NDArray


ComplexMatrix = NDArray[np.complex128]


def _dimension(value: int) -> int:
    if isinstance(value, bool) or not isinstance(value, int) or value < 2:
        raise ValueError("qudit dimensions must be integers at least two")
    return value


def _frame(value: ArrayLike | None, dimension: int) -> ComplexMatrix:
    if value is None:
        return np.eye(dimension, dtype=np.complex128)
    result = np.asarray(value, dtype=np.complex128)
    if (
        result.shape != (dimension, dimension)
        or not np.isfinite(result).all()
        or not np.allclose(
            result.conj().T @ result, np.eye(dimension), atol=1e-12, rtol=1e-12
        )
    ):
        raise ValueError("a frame must be a finite unitary of the end dimension")
    return result


def link_amplitude(
    source: int,
    target: int,
    *,
    source_frame: ArrayLike | None = None,
    target_frame: ArrayLike | None = None,
) -> ComplexMatrix:
    """Return a normalized maximally entangled common-support pair tensor."""
    source, target = _dimension(source), _dimension(target)
    support = np.eye(target, source, dtype=np.complex128)
    return (
        _frame(target_frame, target)
        @ support
        @ _frame(source_frame, source).conj().T
        / np.sqrt(min(source, target))
    )


def path_amplitude(edges: Sequence[ArrayLike]) -> ComplexMatrix:
    """Contract a nonempty oriented path with normalized Bell joins."""
    if len(edges) == 0:
        raise ValueError("a path needs at least one edge")
    tensors = [np.asarray(edge, dtype=np.complex128) for edge in edges]
    for tensor in tensors:
        if (
            tensor.ndim != 2
            or min(tensor.shape) < 2
            or not np.isfinite(tensor).all()
        ):
            raise ValueError("edge tensors must be finite qudit matrices")
    result = tensors[0].copy()
    for tensor in tensors[1:]:
        shared = result.shape[0]
        if tensor.shape[1] != shared:
            raise ValueError("adjacent edge dimensions do not match")
        result = tensor @ result / np.sqrt(shared)
    return result


def closed_transfer(edges: Sequence[ArrayLike]) -> ComplexMatrix:
    """Leave a loop cut open, including its normalized closing Bell factor."""
    result = path_amplitude(edges)
    if result.shape[0] != result.shape[1]:
        raise ValueError("a closed path must return to its starting dimension")
    return result / np.sqrt(result.shape[0])


def walk_response(transfer: ArrayLike, z: complex) -> ComplexMatrix:
    """Compute (I-zT)^-1; singular points raise numpy.linalg.LinAlgError."""
    tensor = np.asarray(transfer, dtype=np.complex128)
    if (
        tensor.ndim != 2
        or tensor.shape[0] != tensor.shape[1]
        or tensor.shape[0] < 2
        or not np.isfinite(tensor).all()
        or not np.isscalar(z)
        or not np.isfinite(z)
    ):
        raise ValueError("response needs a finite square qudit matrix and scalar z")
    identity = np.eye(tensor.shape[0], dtype=np.complex128)
    return np.linalg.solve(identity - z * tensor, identity)


def bottleneck_loop(theta: float) -> ComplexMatrix:
    """A 3->2->3 loop with a relative rotation into the unused qutrit axis.

    With a=sqrt(24), T has eigenvalues (1, cos(theta), 0)/a.
    Thus repeated circuits retain one mode and tune a second geometrically.
    This is a result of this chosen network, not a new fundamental constant.
    """
    if not np.isfinite(theta):
        raise ValueError("the rotation angle must be finite")
    c, s = np.cos(theta), np.sin(theta)
    rotation = np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
    return closed_transfer(
        [
            link_amplitude(3, 2),
            link_amplitude(2, 3, target_frame=rotation),
        ]
    )


def main() -> None:
    """Print a reproducible first network experiment without fitted inputs."""
    for theta in (0.0, np.pi / 3, np.pi / 2, np.pi):
        transfer = bottleneck_loop(theta)
        # Remove only the known pair/join scalar to expose the support dynamics.
        transport = np.sqrt(24) * transfer
        print(
            json.dumps(
                {
                    "theta_over_pi": float(theta / np.pi),
                    "transport_eigenvalues": [
                        float(value.real) for value in np.linalg.eigvals(transport)
                    ],
                    "loop_amplitude": float(np.trace(transfer).real),
                    "four_circuit_trace": float(
                        np.trace(np.linalg.matrix_power(transport, 4)).real
                    ),
                    "response_trace_at_z_1": float(
                        np.trace(walk_response(transfer, 1)).real
                    ),
                },
                sort_keys=True,
            )
        )


if __name__ == "__main__":
    main()
