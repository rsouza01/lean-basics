# Lean 4 — a first hands-on overview

A short path from installing Lean to a small physics-flavoured proof.

> **Status of the code:** I could not run Lean while preparing this file, so none of the snippets below were executed by me. Sections 3–5 are plain Lean and I am confident in them. The Mathlib examples (sections 6–7) are the most likely to need small tweaks. Paste them in, read the error messages, and adjust. Reading Lean's errors is part of learning it.

## Contents

1. [What Lean is](#1-what-lean-is)
2. [Setup](#2-setup)
3. [First file: compute and check](#3-first-file-compute-and-check)
4. [Small use cases: definitions and functions](#4-small-use-cases-definitions-and-functions)
5. [Proofs by induction](#5-proofs-by-induction)
6. [A Mathlib project](#6-a-mathlib-project)
7. [A physics example: commutators and Ehrenfest](#7-a-physics-example-commutators-and-ehrenfest)
8. [A small matrix example: Pauli matrices](#8-a-small-matrix-example-pauli-matrices)
9. [Where to go next](#9-where-to-go-next)

## 1. What Lean is

- A programming language **and** a proof assistant.
- You state a theorem as a type, and you write a proof as a program of that type.
- The compiler (the "kernel") checks the proof. If it accepts, the proof is correct relative to the statement you wrote.
- **Mathlib** is the large community library of formalised mathematics (algebra, analysis, number theory, and so on).

Important caveat: Lean guarantees that the *proof* follows from the *statement*. It does not guarantee that the statement says what you meant. Checking that the formal statement matches the real problem is a human job.

## 2. Setup

### Linux / macOS

```bash
./install-lean.sh
```

- This installs `elan`, the Lean version manager, and the stable Lean toolchain.
- The script adds `~/.elan/bin` to `~/.profile`. Open a new shell or source the profile, then check:

```bash
lean --version
lake --version
```

`lake` is Lean's build tool and package manager.

### Windows

- Follow the official installer instructions at <https://lean-lang.org/install>.

### Editor (recommended)

- Install VS Code.
- Install the extension **Lean 4**.
- Open a `.lean` file and open the **Infoview** panel. It shows goals and errors as you type.

## 3. First file: compute and check

Create `hello.lean`:

```lean
-- Lean as a calculator
#eval 2 + 3

-- Ask Lean for the type of something
#check 2 + 3
#check (2 : Int) - 5

-- Lean checking a proof
theorem two_add_three : 2 + 3 = 5 := by rfl
```

Run it:

```bash
lean hello.lean
```

What to expect:

- `#eval` prints the result (`5`).
- `#check` prints types (for example `Nat` and `Int`).
- No error on the theorem means Lean accepted the proof.

**Make it fail on purpose.** Change `2 + 3 = 5` to `2 + 3 = 6`. Lean rejects the proof. A proof either checks or it does not.

Key vocabulary:

- `theorem name : statement := proof`
- `by ...` starts *tactic mode*: you give instructions and Lean builds the proof.
- `rfl` means both sides are equal by computation.

## 4. Small use cases: definitions and functions

```lean
-- A function
def square (n : Nat) : Nat := n * n

#eval square 7          -- 49

-- A function using a local variable
def kineticEnergy (m v : Nat) : Nat := (m * v * v) / 2

#eval kineticEnergy 4 3 -- 18

-- A recursive function
def factorial : Nat → Nat
  | 0     => 1
  | n + 1 => (n + 1) * factorial n

#eval factorial 5       -- 120

-- A theorem about a concrete value
theorem fact_five : factorial 5 = 120 := by rfl
```

Notes:

- `Nat` is the natural numbers. Division on `Nat` rounds down, so use it only when you understand that.
- `def` defines things. `theorem` proves things.
- `rfl` works on `fact_five` because Lean can simply evaluate both sides.

## 5. Proofs by induction

Statements with a variable (`n`) cannot be checked by computing. You need a real argument.

```lean
-- 0 + n = n  (not true by definition, because Nat.add recurses on the second argument)
theorem zero_add' (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, ih]
```

Reading it:

- `induction n with` splits into the base case `zero` and the step `succ k`.
- `ih` is the induction hypothesis: `0 + k = k`.
- `rw` rewrites the goal using an equation. The goal is closed automatically when both sides become identical.

Quick tactics to know:

| Tactic | Does |
| --- | --- |
| `rfl` | closes goals that are equal by computation |
| `rw [h]` | rewrites using the equation `h` |
| `simp` | simplifies using many known lemmas |
| `omega` | solves linear arithmetic on `Nat` and `Int` |
| `exact h` | closes the goal with exactly `h` |
| `intro x` | introduces a variable or hypothesis |

For goals like `a + b = b + a` on `Nat`, just try:

```lean
theorem my_comm (a b : Nat) : a + b = b + a := by omega
```

## 6. A Mathlib project

Everything from here needs Mathlib. Create a project with the Mathlib template:

```bash
lake new qm math
cd qm
lake exe cache get   # downloads prebuilt Mathlib, much faster than compiling it
```

- Put your files under `Qm/` or edit `Qm/Basic.lean`.
- Start every file with `import Mathlib`.
- Open the project folder in VS Code (not a single file), so the extension picks up the right version.

First Mathlib proof, the sum of the first `n` odd numbers is `n²`:

```lean
import Mathlib

def sumOdd : Nat → Nat
  | 0     => 0
  | n + 1 => sumOdd n + (2 * n + 1)

theorem sumOdd_eq (n : Nat) : sumOdd n = n * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [sumOdd, ih]
    ring
```

- After `simp only`, the goal is `k * k + (2 * k + 1) = (k + 1) * (k + 1)`.
- `ring` closes it. It proves identities in commutative rings. This is why we need Mathlib here.

## 7. A physics example: commutators and Ehrenfest

**Physics idea.** In quantum mechanics, position and momentum satisfy the canonical commutation relation

$$[x, p] = i\hbar$$

From this alone one can derive

$$[x, p^2] = 2 i\hbar\, p$$

and, for a free particle with $H = p^2 / 2m$,

$$[x, H] = \frac{i\hbar}{m}\, p,$$

which gives Ehrenfest's result $\frac{d\langle x\rangle}{dt} = \frac{\langle p\rangle}{m}$.

**What we formalise.** We do not need a Hilbert space for the algebra. It is enough to work in an abstract (noncommutative) ring `R`, where `x` and `p` are elements. We call the commutator value `c` (in physics, $c = i\hbar$ times the identity), and we assume `c` commutes with `p`.

```lean
import Mathlib

/-- If [x, p] = c and c commutes with p, then [x, p²] = 2 c p. -/
theorem comm_x_psq {R : Type*} [Ring R] (x p c : R)
    (h : x * p - p * x = c) (hc : c * p = p * c) :
    x * (p * p) - (p * p) * x = 2 * (c * p) := by
  -- Step 1: a pure ring identity (the Leibniz rule for commutators)
  have h1 : x * (p * p) - (p * p) * x
      = (x * p - p * x) * p + p * (x * p - p * x) := by
    noncomm_ring
  -- Step 2: insert the assumption [x, p] = c
  rw [h1, h]
  -- Goal is now: c * p + p * c = 2 * (c * p)
  rw [← hc, two_mul]
```

Reading it:

- `{R : Type*} [Ring R]` means: for any ring `R`, with no commutativity assumed.
- `noncomm_ring` proves identities that hold in rings where multiplication is not commutative.
- `rw [h1, h]` first replaces the goal's left side, then replaces both copies of the commutator with `c`.
- `rw [← hc, two_mul]` uses `c * p = p * c` backwards to make both terms look the same, then expands `2 * y = y + y`.

**Next step in physics terms** (try it yourself after the above compiles):

- Set `H = (1/2m) • (p * p)` using scalar multiplication in an algebra over a field.
- Show `x * H - H * x = (1/m) • (c * p)`.
- With `c = iħ` this is the commutator used in Ehrenfest's theorem.

This is a good moment to see what formalising physics really means: the algebra is easy to check, while the physical interpretation (what `x`, `p` and `c` *are*) stays outside Lean.

## 8. A small matrix example: Pauli matrices

**Physics idea.** The spin-1/2 operators are built from the Pauli matrices. Two basic facts are $\sigma_x^2 = 1$ and $\sigma_x \sigma_z = -\sigma_z \sigma_x$.

To keep the arithmetic simple, we use integer entries. (The $\sigma_y$ matrix needs complex entries, which we leave for later.)

```lean
import Mathlib

open Matrix

def σx : Matrix (Fin 2) (Fin 2) ℤ := !![0, 1; 1, 0]
def σz : Matrix (Fin 2) (Fin 2) ℤ := !![1, 0; 0, -1]

-- σx² = 1
theorem σx_sq : σx * σx = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [σx, Matrix.mul_apply, Fin.sum_univ_two]

-- σx σz = - σz σx  (anticommutation)
theorem σx_σz_anticomm : σx * σz = -(σz * σx) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [σx, σz, Matrix.mul_apply, Fin.sum_univ_two]
```

The proof pattern:

- `ext i j` reduces matrix equality to equality of each entry.
- `fin_cases i <;> fin_cases j` splits into the four entries.
- `simp [...]` computes each entry.

If `simp` leaves a goal, read it in the Infoview and add the missing lemma. The pattern is the useful part.

## 9. Where to go next

- **Natural Number Game**: a gentle, game-like first taste of tactics. <https://adam.math.hhu.de>
- **Theorem Proving in Lean 4**: the standard free introduction. <https://lean-lang.org/theorem_proving_in_lean4/>
- **Mathematics in Lean**: working with Mathlib on real mathematics. <https://leanprover-community.github.io/mathematics_in_lean/>
- **Lean community site** (Zulip chat, Mathlib docs, tools). <https://leanprover-community.github.io/>

Suggested order:

1. Do sections 3–5 of this file until the examples run.
2. Play the Natural Number Game for a few evenings.
3. Come back to sections 6–8 with a Mathlib project.
4. Then start *Mathematics in Lean*.

## Troubleshooting

- **"unknown package" or Mathlib not found:** you are not inside the Lake project. Open the project folder, not a loose file.
- **Very slow first build:** run `lake exe cache get` before building.
- **Weird version errors:** let `elan` choose the toolchain from the project's `lean-toolchain` file. Do not install a different version by hand.
- **A tactic fails:** read the goal shown in the Infoview. The goal after the last successful line is the best clue for what to try next.
