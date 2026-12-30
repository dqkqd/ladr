import VersoManual
import Mathlib.Algebra.Field.MinimalAxioms
import Mathlib.Data.Fin.VecNotation

import Book.Chapter01.Section1A.«1_ComplexNumbers»

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean

#doc (Manual) "Lists" =>

```lean -show
namespace LADR
```

# Definition

## List

A list of n elements ($`n \ge 0`) is a ordered collection of $`n` elements.

```lean
-- we use the core `List` in lean
#check List

-- Two lists are equal iff they have the same length
example : [1,2,3] = [1,2,3] := -- equal
  by trivial
example : [1,2,3] ≠ [1,3,2] := -- different elements
  by trivial
example : [1,2,3,4] ≠ [1,2,3] := -- different length
  by trivial

-- The empty list
#eval (List.nil : List ℝ)
```

## $`F^{n}`

### Field

{ref "complex-numbers"}[Complex Number] can be declared as Field.

```lean -show
section
open Complex
```

```lean
-- by convention mathlib set 0 inv is 0
axiom inv_zero': (0 : ℂ)⁻¹ = 0

theorem exists_pair_ne':
  ∃ α : ℂ, ∃ β : ℂ, α ≠ β := by
    use 0, 1
    intro h
    rw [Complex.ext_iff] at h
    simp at h

noncomputable instance : Field ℂ :=
  Field.ofMinimalAxioms ℂ
    add_assoc'
    zero_add'
    neg_add_cancel'
    mul_assoc'
    mul_comm'
    one_mul'
    mul_inv_cancel'
    inv_zero'
    left_distrib'
    exists_pair_ne'
```

```lean -show
end
```

### $`F^{n}` definition
```lean -show
namespace Lists
```

$`F^{n}` is the set of all lists of length n.
$$`F^{n} = {{(x_1,\cdots,x_n) : x_k \in 𝔽, k = 1, \cdots, n }}`

Which can be simply represented as a set of functions in Lean.
One function of the set represents a list,
it takes an index (less than n) and return its corresponding
element.
```lean
variable (F : Type*) [Field F] (n : ℕ)
abbrev Fn := Fin n → F
```

For example, {lean}`Fn ℝ 2` can represent $`ℝ^{2}` by
```lean
-- all pair in ℝ² can be represent in R2
example:
  ∀ p : (ℝ×ℝ), ∃ f : Fn ℝ 2, (f 0) = p.1 ∧ (f 1) = p.2
    := by
    intro p
    -- this is our function
    let f : Fn ℝ 2
      | 0 => p.1
      | 1 => p.2
    use f
```

### Addition

Addition in $`F^{n}` is defined as
$$`(x_1,\cdots,x_n) + (y_1,\cdots,y_n) = (x_1+y_1,\cdots,x_n+y_n)`

```lean
instance : Add (Fn F n) where
  add f1 f2 := fun i ↦ (f1 i) + (f2 i)

#eval (![1,2,3] : (Fn ℚ 3)) + (![3,3,4])
```

Addition has commutativity

```lean
theorem add_comm' : ∀ x y : Fn F n, x + y = y + x := by
  intro x y
  funext i
  exact add_comm (x i) (y i)
```

### Zero

Define $`0 ∈ F^{n}` as an element $`(0,\cdots,0)`.

```lean
instance : Zero (Fn F n) where
  zero := fun _ ↦ 0
```

Then for all element $`x ∈ F^{n}`, we have $`0 + x = x`.

```lean
theorem zero_add': ∀ x : Fn F n, 0 + x = x := by
  intro x
  funext i
  exact zero_add (x i)
```

### Additive inverse

Define additive inverse of `x = (x_1,\cdots,x_n)` is `-x = (-x_1,\cdots,-x_n)`.
```lean
instance : Neg (Fn F n) where
  neg x := fun i ↦ -(x i)
```

Then the additive inverse property holds
```lean
theorem neg_add_cancel': ∀ x : Fn F n, -x + x = 0 := by
  intro x
  funext i
  exact neg_add_cancel (x i)
```

Subtraction can be defined as
```lean
instance : Sub (Fn F n) where
  sub x y := x + (-y)
```

### Scalar multiplication

The product of a number $`c ∈ F` and a vector in $`x ∈ F^{n}`
is defined by
$$`cx = c(x_1,\cdots,x_n) = (cx_1,\cdots,cx_n)`

```lean
instance : HMul F (Fn F n) (Fn F n) where
  hMul c x := fun i ↦ c * (x i)
```

```lean
instance : HDiv (Fn F n) F (Fn F n) where
  hDiv x c := c⁻¹ * x
```

```lean -show
end Lists
end LADR
```
