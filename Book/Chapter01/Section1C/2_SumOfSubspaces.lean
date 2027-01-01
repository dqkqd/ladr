import VersoManual
import Book.VersoLean

import Mathlib.Data.Fin.VecNotation


import Book.Chapter01.Section1C.«1_DefSubspaces»

open Verso.Genre Manual
open Book

#doc (Manual) "Sums of subspaces" =>

```lean -show
namespace LADR
```

Suppose $`V_1,\cdots,V_m` are subspaces of $`V`. The sum of $`V_1,\cdots,V_m` is
the set of all possible sums of elements of $`V_1,\cdots,V_m`.

$$`V_1+\cdots+V_m = \{v_1+\cdots+v_m : v_i \in V_i\}`


```lean
variable (F V : Type*) [Field F]
  [Add V] [Zero V] [Neg V] [HMul F V V] [VectorSpace F V]

def sum_of_subspaces (m: ℕ) (U: Fin m → (Subspace F V)):
  Set V := {v | ∃ x : Fin m → V,
  (∀ i, (x i) ∈ (U i).carrier) ∧
   v = (List.ofFn x).foldr (· + ·) 0}
```

# Example: a sum of subspaces of $`F^{3}`

Suppose $`U` is the set of all elements of $`F^{3}` whose second and third
coordinates equal 0, and $`W` is the set of all elements of $`F^{3}` whose
first and third coordinates equal 0.

$$`U = \{(x,0,0) \in F^{3}: x \in F\} \text{ and }
   W = \{(0,y,0) \in F^{3}: y \in F\}
`
Then
$$`U + W = \{(x,y,0) \in F^{3}: x,y \in F\}`

: Proof

  Suppose $`S = \{(x,y,0) \in F^{3}: x,y \in F\}`.

  For all $`(x,y,0) \in S`, we have $`(x,y,0) = (x,0,0) + (0,y,0)` so they
  can be represented as sum of two elements in $`U` and $`W`, which means
  $`S \subseteq U + W`.

  For all $`(x,0,0) \in U` and $`(0,y,0) \in W`, their sum is
  $`(x,y,0) \in S`, so $`U + W \subseteq S`.

  Therefore $`U + W = S`.

: Lean Proof

  ```lean -keep
  abbrev F3 := Lists.Fn F 3

  def U : Subspace F (F3 F) := {
    carrier := {u | ∃ x : F, u = ![x, 0, 0]},
    zero_mem := by
      use 0
      ext i
      fin_cases i <;> simp
    add_mem := by
      rintro u w ⟨x1, rfl⟩ ⟨x2, rfl⟩
      use x1 + x2
      ext i
      fin_cases i <;> simp
    smul_mem := by
      rintro a u ⟨x, rfl⟩
      use a * x
      unfold Lists.instHMulFn
      ext i
      fin_cases i <;> simp
  }

  def W : Subspace F (F3 F) := {
    carrier := {u | ∃ y : F, u = ![0, y, 0]},
    zero_mem := by
      use 0
      ext i
      fin_cases i <;> simp
    add_mem := by
      rintro u w ⟨y1, rfl⟩ ⟨y2, rfl⟩
      use y1 + y2
      ext i
      fin_cases i <;> simp
    smul_mem := by
      rintro a u ⟨y, rfl⟩
      use a * y
      unfold Lists.instHMulFn
      ext i
      fin_cases i <;> simp
  }

  def Vs: Fin 2 → Subspace F (F3 F) :=
    fun m ↦ if m = 0 then (U F) else (W F)

  example: sum_of_subspaces F (F3 F) 2 (Vs F)
    = {v | ∃ x y : F, v = ![x, y, 0]} := by
      apply subset_antisymm_iff.mpr
      constructor
      . intro v ⟨vs, h1, h2⟩
        simp [Vs, U, W] at *
        obtain ⟨x, hx⟩ := h1.1
        obtain ⟨y, hy⟩ := h1.2
        use x, y
        rw [h2, hx, hy]
        ext i
        fin_cases i <;> simp
      intro s ⟨x, y, h⟩
      let vs : Fin 2 → (F3 F) := fun m ↦
        if m = 0 then ![x,0,0] else ![0,y,0]
      use vs
      constructor
      . simp [Vs, vs, W, U]
      simp [vs, h]
  ```
  $`\blacksquare`

```lean -show
end LADR
```
