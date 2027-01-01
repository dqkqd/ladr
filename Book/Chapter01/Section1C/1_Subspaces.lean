import VersoManual
import Book.VersoLean

import Mathlib.Algebra.Field.Defs
import Mathlib.Basic.Real.Basic
import Mathlib.Topology.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul


import Book.Chapter01.Section1A.«1_ComplexNumbers»
import Book.Chapter01.Section1B.«1_DefVectorSpace»
import Book.Chapter01.Section1A.«2_Lists»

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

### {lean}`Subspace` is a vector space.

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

## Examples of subspace

*a.* If $`b \in F`, then

  $$`\{(x_1,x_2,x_3,x_4) \in F^{4}: x_3 = 5x_4 + b\}`

is a subspace of $`F^{4}` if and only if $`b = 0`

: Proof

  Let's call the set is $`S`.

  If $`S` is a subspace, then $`0 = (0,0,0,0) \in S`, because $`x_3 = 5x_4 + b`, so $`0 = 5\times 0 + b \implies b = 0`

  If $`b = 0`, then $`S` is a subspace because
  - $`0 = (0,0,0,0) \in S` because $`x_3 = 0 = 5\times 0 + 0 = 5x_4 + b`
  - $`(x_1,x_2,x_3,x_4) + (y_1,y_2,y_3,y_4) = (x_1 + y_1, x_2 + y_2, x_3 + y_3, x_4 + y_4) \in S`
    because $`(x_3 + y_3 = 5x_4 + 0 + 5y_4 + 0 = 5(x_4 + y_4) + 0)`
  - $`α(x_1,x_2,x_3,x_4)  = (αx_1,αx_2,αx_3,αx_4) \in S`
    because $`(αx_3 = α(5x_4 + 0)  = 5αx_4 + 0)`

: Lean Proof

  ```lean -keep
  -- the set S
  def S (b : F) : Set (Lists.Fn F 4) :=
    {x | x 2 = 5 * (x 3) + b}

  example (b : F):
    (∃ U : Subspace F (Lists.Fn F 4), U.carrier = S F b)
    ↔ b = 0 := by
      -- zero element
      let z := (0 : Lists.Fn F 4)
      have hz: ∀ n : Fin 4, z n = 0 := by simp [z]

      constructor
      . rintro ⟨U, hU⟩
        have h: z ∈ (S F b) := by
          rw [← hU]
          exact U.zero_mem

        have : z 2 = 5 * (z 3) + b := h

        rw [hz 2, hz 3] at this
        simp at this
        exact this.symm

      . intro hb
        subst hb
        use {
          carrier := S F 0,
          zero_mem := by
           show z 0 = 5 * (z 3) + 0
           simp [hz 0, hz 3]
          add_mem := by
            intro u w
              (hu: u 2 = 5 * (u 3) + 0)
              (hw: w 2 = 5 * (w 3) + 0)
            show u 2 + w 2 = 5 * (u 3 + w 3) + 0
            simp [hu, hw]
            ring
          smul_mem := by
            intro a u
              (hu: u 2 = 5 * (u 3) + 0)
            show a * (u 2)  = 5 * (a * u 3) + 0
            simp [hu]
            ring
        }
  ```

  $`\blacksquare`

*b.* The set of continuous real-valued functions on the interval $`[0,1]`
is a subspace of $`R^{[0,1]}`.


: Proof

  Let's call the set is question is $`S`.
  For set of functions defined similar in {ref "$`F^{S}`"}[$`F^{S}`]. We have

  - $`0` in $`S` because the zero function $`f : [0, 1] \rightarrow 0` is continuous
  - $`S` is closed under addition because sum of two continuous functions is continuous
  - $`S` is closed under scalar multiplication because scalar multiplication of a function returns
    a continuous function

: Lean Proof

  ```lean -keep
  def I : Set ℝ := {x | x ≥ 0 ∧ x ≤ 1}

  example :
    ∃ U : Subspace ℝ (VectorSpace.FS ℝ I),
      U.carrier = {f | Continuous f} := by
      use {
        carrier := {f | Continuous f},
        zero_mem := by
          let z : I → ℝ := fun _ ↦ 0
          show z ∈ {f | Continuous f}
          exact continuous_const
        add_mem := by
          intro u w hu hw
          exact hu.add hw
        smul_mem := by
          intro a u hu
          exact continuous_const.mul hu
        }
  ```

  $`\blacksquare`

*c.* The set of differentiable real-valued functions on $`R` is a subspace
of $`R^{R}`.

: Proof

  Let's call the set of differentiable is $`D`

  - $`0 \in S` because the zero function is differentiable
  - $`D` is closed under addition because sum of two differentiable functions is differentiable.
  - $`D` is closed under scalar multiplication because a scalar multiple of a differentiable function is differentiable.

: Lean Proof

  ```lean -keep
  example :
    ∃ U : Subspace ℝ (VectorSpace.FS ℝ ℝ),
      U.carrier = {f | Differentiable ℝ f} := by
        use {
          carrier := {f | Differentiable ℝ f},
          zero_mem := by
            let z : ℝ → ℝ := fun _ ↦ 0
            show z ∈ {f | Differentiable ℝ f}
            exact differentiable_const 0
          add_mem := by
            intro u w hu hw
            exact hu.add hw
          smul_mem := by
            intro a u hu
            exact hu.const_mul a
          }
  ```

  $`\blacksquare`

*d.* The set of differentiable real-valued functions on the interval $`(0,3)`
such that $`f'(2) = b` is a subspace of $`R^{(0,3)}` if and only if $`b = 0`.

: Proof

  Define $`S` to be the set of functions question

  If $`S` is a subspace of $`R^{(0,3)}`, then the zero function $`0` is in $`S`.
  We have $`0'(2) = 0`, so $`b = 0`.

  If $`b = 0`, then

  - The zero function is in $`S` because it is differentiable and $`0'(2) = 0`
  - Sum of two functions in $`S` is differentiable and
    $$`(f + g)'(2) = f'(2) + g'(2) = 0 + 0 = 0`
  - Scalar multiplication of a function in $`S` is differentiable and
    $$`(αf)'(2) = αf'(2) = α0 = 0`

: Lean Proof

  ```lean -keep
  def I := Set.Ioo (0 : ℝ) 3
  -- the set S
  def S (b : ℝ)
    := {f | DifferentiableOn ℝ f I ∧ deriv f 2 = b}

  example (b : ℝ):
    (∃ U : Subspace ℝ (VectorSpace.FS ℝ ℝ), U.carrier = S b)
    ↔ b = 0 := by
      -- the zero function
      let z : ℝ → ℝ := fun _ ↦ 0
      have hz: deriv z 2 = 0 := by simp [z]

      have hI : I ∈ nhds (2 : ℝ) := by
        unfold I
        apply Ioo_mem_nhds <;> linarith

      constructor
      . rintro ⟨U, hU⟩
        have h: z ∈ (S b) := by
          rw [← hU]
          exact U.zero_mem
        have : deriv z 2 = b := h.2
        rw [hz] at this
        exact this.symm

      . intro hb
        subst hb
        use {
          carrier := S 0,
          zero_mem := by
            show z ∈ S 0
            constructor
            . exact differentiableOn_const 0
            exact hz
          add_mem := by
            intro u w hu hw
            constructor
            .  exact hu.1.add hw.1
            calc
              deriv (u + w) 2
                = (deriv u 2) + (deriv w 2) := by
                apply deriv_add
                . exact hu.1.differentiableAt hI
                exact hw.1.differentiableAt hI
              _ = 0 := by rw [hu.2, hw.2]; simp
          smul_mem := by
            intro a u hu
            constructor
            . exact hu.1.const_mul a
            calc
              deriv (a * u) 2
                = a * (deriv u 2) := by
                apply deriv_const_mul
                exact hu.1.differentiableAt hI
              _ = 0 := by rw [hu.2]; simp

          }
  ```

  $`\blacksquare`

*e.* The set of all sequences of complex numbers with limit 0 is a subspace of $`C^{\infty}`

: Proof

  Suppose $`S` is a set of all sequences of complex numbers with limit 0

  $$`S = \{(c_1,c_2,\cdots) \in ℂ^{\infty}, \lim_{n \to 0} c_n = 0 \}`

  Write $`c_k = a_{ck} + b_{ck}i` with $`a_{ck}, b_{ck} \in ℝ`, then
  $$`\lim_{n \to 0} c_n = \lim_{n \to 0} (a_{cn} + b_{cn}i) = 0 \implies
  \begin{cases}
  \lim_{n \to 0} a_{cn} = 0 \\
  \lim_{n \to 0} b_{cn} = 0 \\
  \end{cases}
  `
  - The zero sequence: $`(0,0,\cdots)` is in $`S`
  - The sum of two sequences give
    $$`(c_1,c_2,\cdots) + (z_1,z_2,\cdots) = (c_1 + z_1,c_2 + z_2,\cdots)`
    We have
      $$`\lim_{n \to 0} (c_n + z_n) = \lim_{n \to 0} ((a_{cn} +a_{zn}) + (b_{cn} + + b_{zn})i)`
    Since
      $$`
      \begin{aligned}
      &\lim_{n \to 0} (a_{cn} + a_{zn}) = \lim_{n \to 0} a_{cn} + \lim_{n \to 0} a_{zn} = 0 + 0 = 0 \\
      &\lim_{n \to 0} (b_{cn} + b_{zn}) = \lim_{n \to 0} b_{cn} + \lim_{n \to 0} b_{zn} = 0 + 0 = 0
      \end{aligned}
      `
    So $`\lim_{n \to 0} (c_n + z_n) = 0`, which means $`(c_1 + z_1,c_2 + z_2,\cdots) \in S`.
  - The scalar multiplication is
    $$`α(c_1,c_2,\cdots) = (αc_1,αc_2 + z_2,\cdots), α \in ℂ`
    Suppose $`α = a + bi`, then we have
      $$`\lim_{n \to 0} αc_n = \lim_{n \to 0} (a + bi)(a_{cn} + b_{cn}i) = \lim_{n \to 0} ((aa_{cn} - bb_{cn}) + (ab_{cn} + ba_{cn})i) = 0`
    So $`\lim_{n \to 0} αc_n = 0`, which means $`α(c_1,c_2,\cdots) \in S`.

: Lean Proof
  ```lean -keep
  open Filter Topology
  -- define ℂ to be limit by its real and imagine part
  instance : TopologicalSpace ℂ
    := TopologicalSpace.induced
      (fun z : ℂ => (z.re, z.im)) inferInstance

  def C := VectorSpace.FS ℂ ℕ
  def S := {f : C | Tendsto f atTop (𝓝 (0 : ℂ)) }

  lemma tendsto_re
    (f: ℕ → ℂ) (h : Tendsto f atTop (𝓝 (0 : ℂ)))
    : (Tendsto (fun n ↦ (f n).re ) atTop (𝓝 0))
    := by
      simp [nhds_induced, nhds_prod_eq,
        tendsto_prod_iff'] at *
      exact h.1

  lemma tendsto_im
    (f: ℕ → ℂ) (h : Tendsto f atTop (𝓝 (0 : ℂ)))
    : (Tendsto (fun n ↦ (f n).im ) atTop (𝓝 0))
    := by
      simp [nhds_induced, nhds_prod_eq,
        tendsto_prod_iff'] at *
      exact h.2

  example :
    ∃ U : Subspace ℂ (VectorSpace.FS ℂ ℕ),
      U.carrier = S := by
        use {
          carrier := S,
          zero_mem := by apply tendsto_const_nhds
          add_mem := by
            intro u w hu hw
            show Tendsto (u + w) atTop (𝓝 0)
            simp [nhds_induced,
              nhds_prod_eq,
              tendsto_prod_iff']
            constructor
            . simpa using
              Tendsto.add (tendsto_re u hu) (tendsto_re w hw)
            simpa using
              Tendsto.add (tendsto_im u hu) (tendsto_im w hw)
          smul_mem := by
            intro a u hu
            show Tendsto (a * u) atTop (𝓝 0)
            simp [nhds_induced,
              nhds_prod_eq,
              tendsto_prod_iff']
            constructor
            . show
                Tendsto (fun n => (a * (u n)).re) atTop (𝓝 0)
              simp
              have h1:
                Tendsto (fun n => a.re * (u n).re) atTop (𝓝 0)
                := by
                  simpa using
                  Tendsto.const_mul a.re (tendsto_re u hu)
              have h2:
                Tendsto (fun n => a.im * (u n).im) atTop (𝓝 0)
                := by
                  simpa using
                  Tendsto.const_mul a.im (tendsto_im u hu)
              simpa using Tendsto.sub h1 h2
            . show
                Tendsto (fun n => (a * (u n)).im) atTop (𝓝 0)
              simp
              have h1:
                Tendsto (fun n => a.re * (u n).im) atTop (𝓝 0)
                := by
                  simpa using
                  Tendsto.const_mul a.re (tendsto_im u hu)
              have h2:
                Tendsto (fun n => a.im * (u n).re) atTop (𝓝 0)
                := by
                  simpa using
                  Tendsto.const_mul a.im (tendsto_re u hu)
              simpa using Tendsto.add h1 h2
          }

  ```

  $`\blacksquare`

```lean -show
end LADR
```
