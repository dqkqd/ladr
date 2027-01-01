import VersoManual
import Book.VersoLean

import Mathlib.Algebra.Field.Defs

import Book.Chapter01.Section1B.«1_DefVectorSpace»

open Verso.Genre Manual
open Book

#doc (Manual) "Subspaces" =>

```lean -show
namespace LADR
```

# Definition

A subset $`U` of a vector space $`V` is called a subspace of $`V` if $`U` is also a vector space.

## Condition for a subspace.

A subset $`U`  of $`V` is a subspace if it satisfies three conditions

- Additive identity: $`0 ∈ U`
- Closed under addition: $`u, w \in U` then $`u + w \in U`
- Closed under scalar multiplication: $`a \in F`, $`u \in U` then $`au \in U`

```lean
variable (F V : Type*) [Field F]
  [Add V] [Zero V] [Neg V] [HMul F V V] [VectorSpace F V]

structure Subspace where
  carrier: Set V
  zero_mem: (0 : V) ∈ carrier
  add_mem:
    ∀ u w : V, u ∈ carrier → w ∈ carrier → u + w ∈ carrier
  smul_mem: ∀ a : F, ∀ u : V, u ∈ carrier → a * u ∈ carrier

variable (U : Subspace F V)

-- enable coercion for Subspace
instance : CoeSort (Subspace F V) (Type _) where
  coe m :=  m.carrier
example (u : U) : V := u.val
```

With the above definition, {lean}`Subspace` is a vector space.

: Proof
  - Because $`0 \in U`, so additive identity property is satisfied.
  - For all $`u \in U`, we alose have $`u \in V`, so commutativity,
    associativity, multiplicative identity, distributive properties are
    all satisfied.
  - We must prove the additive inverse. Because $`U` closed under scalar
    multiplication, for $`u \in U`, $`-u = (-1)u \in U`, which satisfies
    the additive inverse.

: Lean Proof

  First we need to declare {lean}`Add`, {lean}`Zero`, {lean}`HMul`, {lean}`Neg` for {lean}`U`.

  ```lean
  instance : Add U  where
    add u w :=
      ⟨u.val + w.val, U.add_mem _ _ u.property w.property⟩

  instance : Zero U  where
    zero := ⟨0, U.zero_mem⟩

  instance : HMul F U U :=
    ⟨fun a u => ⟨a * u.val, U.smul_mem a _ u.property⟩⟩

  instance : Neg U  where
    neg u := by
      use (-u.val)
      rw [← VectorSpace.minus_one_mul F]
      exact (U.smul_mem (-1) _ u.property)
  ```

  Then {lean}`VectorSpace`
  ```lean
  instance : VectorSpace F U where
    add_comm _ _ := Subtype.ext (VectorSpace.add_comm F _ _)
    add_assoc _ _ _
      := Subtype.ext (VectorSpace.add_assoc F _ _ _)
    mul_assoc _ _ _
      := Subtype.ext (VectorSpace.mul_assoc _ _ _)
    zero_add _ := Subtype.ext (VectorSpace.zero_add F _)
    neg_add_cancel _
      := Subtype.ext (VectorSpace.neg_add_cancel F _)
    one_mul _ := Subtype.ext (VectorSpace.one_mul _)
    mul_add _ _ _ := Subtype.ext (VectorSpace.mul_add _ _ _)
    add_mul _ _ _ := Subtype.ext (VectorSpace.add_mul _ _ _)
  ```
