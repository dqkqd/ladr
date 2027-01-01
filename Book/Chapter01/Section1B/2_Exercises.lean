import VersoManual

import Mathlib.Basic.Real.Basic

import Book.Chapter01.Section1A.«1_ComplexNumbers»
import Book.Chapter01.Section1B.«1_DefVectorSpace»

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean

#doc (Manual) "Exercises 1B" =>

```lean -show
namespace LADR
open Complex
open VectorSpace
variable {V : Type*} (F : Type*) [Field F]
  [Add V] [Zero V] [Neg V] [HMul F V V] [VectorSpace F V]
```

*1.* Prove that $`-(-v) = v` for all $`v \in V`

: Proof

  $`-v` has two additive inverses:
    - $`-(-v)`: because $`-(-v) + (-v) = 0`
    - $`v`: because $`v + (-v) = 0`
  Therefore they must be equal.

: Lean Proof

  ```lean
  include F
  example: ∀ v: V, -(-v) = v := by
    intro v
    apply (uniq_add_inv F (-v) (-(-v)) v)
    . show (-(-v) + (-v)) = 0
      rw [neg_add_cancel F]
    . show v + -v = 0
      rw [← add_comm F]
      rw [neg_add_cancel F]
  ```

  $`\blacksquare`

*2.* Suppose $`a \in F, v \in V`, and $`av = 0`. Prove that $`a = 0` or $`v = 0`

: Proof

  Suppose $`a \ne 0`, because $`a` is an element of a Field, there exists $`a⁻¹`
  such that $`aa⁻¹ = 1`.
  So, we have
  $$`v = 1v = (aa⁻¹)v = a⁻¹(av) = a⁻¹0 = 0`

: Lean Proof

  ```lean
  example: ∀ a : F, ∀ v: V, a * v  = 0 → a = 0 ∨ v = 0 := by
    intro a v h
    by_cases h': a = 0
    . left; exact h'
    right
    calc
      v = (1 : F) * v := by symm; rw [one_mul v]
      _ = (a * a⁻¹) * v := by
        symm
        rw [mul_inv_cancel₀ h']
      _ = (a⁻¹ * a) * v := by rw [mul_comm]
      _ = a⁻¹ * (a * v) := by rw [VectorSpace.mul_assoc]
      _ = a⁻¹ * (0 : V) := by rw [h]
      _ = 0 := by rw [mul_zero]
  ```

  $`\blacksquare`

*3.* Suppose $`v, w \in V`, Explain why there exists a unique $`x \in V` such that $`v + 3x = w`.

: Proof

  Exists $`x`: Take $`x = 3⁻¹(w - v)`, we have
    $$`
    \begin{aligned}
    v + 3x
      &= v + 3(3⁻¹(w - v)) = v + (3\times 3⁻¹)(w - v) \\
      &= v + 1(w - v) = v + w - v = (v + -v) + w = 0 + w = w
    \end{aligned}
    `

  $`x` is unique: Suppose there are $`x` and $`y` satisfy the requirement
    $$`
    \begin{aligned}
    x &= 3⁻¹(3x) = 3⁻¹(3x + 0) = 3⁻¹(3x + v - v) \\
      &= 3⁻¹(w - v) = 3⁻¹(3y + v - v) = 3⁻¹(3y + 0) = 3⁻¹(3y) = y
    \end{aligned}
    `

: Lean Proof

  ```lean
  -- assump F is R or C, so this holds true
  axiom three_ne_zero: (3 : F) ≠ 0

  example: ∀ v w: V, ∃ x : V, v + (3 : F) * x = w := by
    intro v w
    use (3⁻¹ : F) * (w - v)
    calc
      v + (3 : F) * ((3⁻¹ : F) * (w - v))
        = v + (3 * 3⁻¹ : F) * (w - v)
        := by rw [← VectorSpace.mul_assoc]
      _ = v + (1 : F) * (w - v) := by
        rw [mul_inv_cancel₀ (three_ne_zero F)]
      _ = v + (w - v) := by rw [one_mul (w - v)]
      _ = v + (w + -v) := by rfl
      _ = v + (-v + w) := by rw [add_comm F w]
      _ = (v + -v) + w := by rw [← add_assoc F]
      _ = (-v + v) + w := by rw [add_comm F v]
      _ = 0 + w := by rw [neg_add_cancel F]
      _ = w := by rw [zero_add F]

  include F
  example: ∀ v w x y: V,
    v + (3 : F) * x = w → v + (3 : F) * y = w → x = y := by
    intro v w x y hx hy
    calc
      x = (1 : F) * x := by rw [one_mul x]
      _ = (3⁻¹ * 3 : F) * x := by
        rw [← mul_comm, mul_inv_cancel₀ (three_ne_zero F)]
      _ = (3⁻¹ : F) * ((3 : F) * x) := by
        rw [VectorSpace.mul_assoc]
      _ = (3⁻¹ : F) * (0 + (3 : F) * x) := by rw [zero_add F]
      _ = (3⁻¹ : F) * ((-v + v) + (3 : F) * x) := by
        rw [neg_add_cancel F]
      _ = (3⁻¹ : F) * (-v + (v + (3 : F) * x)) := by
        rw [← add_assoc F]
      _ = (3⁻¹ : F) * (-v + w) := by rw [hx]
      _ = (3⁻¹ : F) * (-v + (v + (3 : F) * y)) := by rw [← hy]
      _ = (3⁻¹ : F) * ((-v + v) + (3 : F) * y) := by
        rw [← add_assoc F]
      _ = (3⁻¹ : F) * (0 + (3 : F) * y) := by
        rw [← neg_add_cancel F]
      _ = (3⁻¹ : F) * ((3 : F) * y) := by
        rw [zero_add F]
      _ = (3⁻¹ * 3 : F) * y := by rw [← VectorSpace.mul_assoc]
      _ = (1 : F) * y := by
        rw [mul_comm, mul_inv_cancel₀ (three_ne_zero F)]
      _ = y := by rw [one_mul y]
  ```

  $`\blacksquare`

*4.* The empty set is not a vector space. The empty set fails to satisfy only one
of the requirements listed in the definition of a vector space. Which one?

: Proof

  That is the additive identity one, the empty set does not contain the zero element. $`\blacksquare`

*5.* Show that in the definition of a vector space, the additive inverse condition can be replaced with the condition that
$`0v = 0` for all $`v \in V`.

: Proof

  We have
  $$`
  \begin{aligned}
  0v &= (-1 + 1)v  &&\text{Because 0 is a number in field} \\
     &= (-1)v + 1v &&\text{Distributive property} \\
     &= (-1)v + v  &&\text{multiplicative identity} \\
  \end{aligned}
  `
  So $`(-1)v` is the additive inverse in the vector space $`V`.

: Lean Proof

  ```lean
  class VectorSpace'
    (F' V': Type*) [Field F']
    [Add V'] [Zero V'] [HMul F' V' V'] where
    -- commutativity
    add_comm: ∀ u v : V', u + v = v + u
    -- associativity
    add_assoc: ∀ u v w : V', u + v + w = u + (v + w)
    mul_assoc: ∀ a b : F', ∀ v : V', a * b * v = a * (b * v)
    -- additive identity
    zero_add: ∀ v : V', 0 + v = v
    -- multiplicative identity
    one_mul: ∀ v : V', (1 : F') * v = v
    -- distributive properties
    mul_add: ∀ a : F', ∀ u v : V', a * (u + v) = a * u + a * v
    add_mul: ∀ a b : F', ∀ v : V', (a + b) * v = a * v + b * v

    -- new property
    zero_mul: ∀ v : V', (0 : F') * v = 0

  section
  variable {V' : Type*} (F' : Type*) [Field F']
    [Add V'] [Zero V'] [HMul F' V' V'] [VectorSpace' F' V']

  -- additive inverse
  example: ∀ v : V', (-1 : F') * v + v = 0 := by
    intro v
    calc
      (-1 : F') * v + v = (-1 : F') * v + (1 : F') * v := by
        rw [VectorSpace'.one_mul v]
      _ = ((-1 : F') + (1 : F')) * v := by
        rw [VectorSpace'.add_mul]
      _ = (0 : F') * v := by rw [← _root_.neg_add_cancel]
      _ = 0 := by rw [VectorSpace'.zero_mul]
  end
  ```

  $`\blacksquare`

*6.* Let $`\infty` and $`-\infty` denote two distinct objects, neither of which is in ℝ.
Define an addition and scalar multipliation on $`ℝ \cup \{ \infty, -\infty \}`
as you could guess from the notation. Specifically, the sum and product of two real
numbers is as usual, and for $`t \in ℝ` define

$$`
t\infty =
\begin{cases}
-\infty & \text{if } t < 0, \\
0 &  \text{if } t = 0, \\
\infty & \text{if } t > 0, \\
\end{cases}

\quad

t(-\infty) =
\begin{cases}
\infty & \text{if } t < 0, \\
0 & \text{if } t = 0, \\
-\infty & \text{if } t > 0, \\
\end{cases}
`

and

$$`
\begin{aligned}
&t + \infty = \infty + t = \infty + \infty = \infty, \\
&t + (-\infty) = (-\infty) + t = (-\infty) + (-\infty) = -\infty, \\
&\infty + (-\infty) = (-\infty) + \infty = 0.
\end{aligned}
`

With these operations of addition and scalar multiplication,
is $`ℝ \cup \{ \infty, -\infty \}` a vector space over ℝ? Explain.

: Proof

  No $`ℝ \cup \{ \infty, -\infty \}` does not satisfy the associativity property,
  so it cannot be a vector space over ℝ.
  $$`((-\infty) + \infty) + \infty = 0 + \infty = \infty`
  and
  $$`(-\infty) + (\infty + \infty) = (-\infty) + \infty = 0`

: Lean Proof

  ```lean
  inductive RCup
    | real (value : ℝ)
    | inf
    | minf

  instance : Add RCup where
    add x y :=
      match (x, y) with
        | (.real x, .real y) => .real (x + y)
        | (.real _, .inf) | (.inf, .real y) | (.inf, .inf)
          => .inf
        | (.real _, .minf) | (.minf, .real y) | (.minf, .minf)
          => .minf
        | (.inf, .minf) | (.minf, .inf) => .real 0

  noncomputable instance : HMul ℝ RCup RCup where
    hMul t r :=
      match r with
        | .real r => .real (t * r)
        | .inf =>
          if t > 0 then
            .inf
          else if t = 0 then
            .real 0
          else
            .minf
        | .minf =>
          if t > 0 then
            .minf
          else if t = 0 then
            .real 0
          else
            .inf

  example: ∃ x y z : RCup, (x + y) + z ≠ x + (y + z) := by
    use .minf, .inf, .inf
    intro h
    contradiction
  ```

  $`\blacksquare`

*7.* Suppose $`S` is a nonempty set. Let $`V^{S}` denote the set of functions from
  $`S` to $`V`. Define a natural addition and scalar multiplication on $`V^{S}`, and
  show that $`V^{S}` is a vector space with these definitions.

: Proof

  This is proved in {ref "$`F^{S}`"}[$`F^{S}` is a vector space] $`\blacksquare`.

*8.* Suppose $`V` is a real vector space.

 - The _complexification_ of $`V`, denoted by $`V_{C}`, equals $`V\times V`. An element
 of $`V_{C}` is an ordered pair $`(u,v)`, where $`u,v \in V`, but we write this as
 $`u + iv`.

 - Addition on $`V_{C}` is defined by
   $$`(u_1 + iv_1) + (u_2 + iv_2) = (u_1 + u_2) + i(v_1 + v_2)`
   for all $`u_1,v_1,u_2,v_2 \in V`.

 - Complex scalar multiplication on $`V_{C}` is defined by
   $$`(a + bi)(u + iv) = (au - bv) + i(av + bu)`
   for all $`a,b \in ℝ` and all $`u,v \in V`.

Prove that $`V_{C}` is a complex vector space.

: Lean Proof

  ```lean
  -- VR is a real vector space
  variable (VR : Type*)
    [Add VR] [Zero VR] [Neg VR] [HMul ℝ VR VR]
    [VectorSpace ℝ VR]

  -- complexification V
  abbrev VC := VR×VR

  instance : Add (VC VR) where
    add u v := ⟨u.1 + v.1, u.2 + v.2⟩

  instance : Zero (VC VR) where
    zero := ⟨0, 0⟩

  instance : HMul ℂ (VC VR) (VC VR) where
    hMul c v
      := ⟨c.re * v.1 - c.im * v.2, c.re * v.2 + c.im * v.1⟩


  omit F [Field F] in lemma neg_mul_eq_neg_mul':
    ∀ c : ℝ, ∀ u : VR, (-c) * u = -(c * u) := by
    intro c u
    calc
      (-c) * u = (-1 * c) * u := by ring
      _ = (-1 : ℝ) * (c * u) := by
        rw [VectorSpace.mul_assoc]
      _ = -(c * u) := by rw [minus_one_mul]

  instance : VectorSpace ℂ (VC VR) where

    add_comm u v := by
      ext <;> apply VectorSpace.add_comm ℝ

    add_assoc u v w := by
      ext <;> apply VectorSpace.add_assoc ℝ

    mul_assoc a b v := by
      ext
      . calc
          (a * b * v).1 =
            ((a * b).re * v.1 - (a * b).im * v.2) := rfl
          _ = (a.re * b.re - a.im * b.im) * v.1
            - (a.re * b.im + a.im * b.re) * v.2 := by simp
          _ = (a.re * b.re - a.im * b.im) * v.1
            + -(a.re * b.im + a.im * b.re) * v.2 := by
              rw [neg_mul_eq_neg_mul']; rfl
          _ = (a.re * b.re + -a.im * b.im) * v.1
              + (-a.re * b.im + -a.im * b.re) * v.2
              := by ring
          _ = a.re * b.re * v.1 + -a.im * b.im * v.1
              + (-a.re * b.im * v.2 + -a.im * b.re * v.2)
              := by simp [VectorSpace.add_mul]
          _ = a.re * b.re * v.1 + a.re * -b.im * v.2
              + (-a.im * b.re * v.2 + -a.im * b.im * v.1)
              := by
                simp [← VectorSpace.add_assoc ℝ,
                  VectorSpace.add_comm ℝ]
          _ = a.re * (b.re * v.1 + -b.im * v.2)
              + -a.im * (b.re * v.2 + b.im * v.1)
              := by
                rw [
                  VectorSpace.mul_assoc a.re,
                  VectorSpace.mul_assoc a.re,
                  VectorSpace.mul_assoc (-a.im),
                  VectorSpace.mul_assoc (-a.im),
                  VectorSpace.mul_add,
                  VectorSpace.mul_add
                  ]
          _ = a.re * (b.re * v.1 + -(b.im * v.2))
              + -(a.im * (b.re * v.2 + b.im * v.1)) := by
              simp [← neg_mul_eq_neg_mul']
          _ = (a * (b * v)).1 := rfl

      .
        calc
          (a * b * v).2 =
            ((a * b).re * v.2 + (a * b).im * v.1) := rfl
          _ = (a.re * b.re - a.im * b.im) * v.2
            + (a.re * b.im + a.im * b.re) * v.1 := by simp
          _ = (a.re * b.re + a.im * -b.im) * v.2
            + (a.re * b.im + a.im * b.re) * v.1 := by ring
          _ = a.re * b.re * v.2 + a.im * -b.im * v.2
            + (a.re * b.im * v.1 + a.im * b.re * v.1) := by
              simp only [VectorSpace.add_mul]
          _ = a.re * b.re * v.2 + a.re * b.im * v.1
            + (a.im * b.re * v.1 + a.im * -b.im * v.2)
            := by
              simp [← VectorSpace.add_assoc ℝ,
                    VectorSpace.add_comm ℝ]
          _ = a.re * (b.re * v.2 + b.im * v.1)
            + a.im * (b.re * v.1 + -b.im * v.2)
            := by
              rw [VectorSpace.mul_assoc a.re,
                  VectorSpace.mul_assoc a.re,
                  VectorSpace.mul_assoc a.im,
                  VectorSpace.mul_assoc a.im,
                  VectorSpace.mul_add a.re,
                  VectorSpace.mul_add a.im,
                  ]
          _ = a.re * (b.re * v.2 + b.im * v.1)
            + a.im * (b.re * v.1 + -(b.im * v.2)) := by
              rw [← neg_mul_eq_neg_mul']
          _ = (a * (b * v)).2 := rfl

    zero_add v := by
      ext <;> apply VectorSpace.zero_add ℝ

    neg_add_cancel v := by
      ext <;> apply VectorSpace.neg_add_cancel ℝ

    one_mul v := by
      have h: (-0 : VR) = (0 : VR) := by
        calc
            (-0 : VR) = 0 + -0 := by rw [zero_add ℝ]
            _ = -0 + 0 := by rw [add_comm ℝ]
            _ = 0 := by rw [neg_add_cancel ℝ]
      ext
      . calc
          ((1 : ℂ) * v).1 = (1 : ℝ) * v.1 - (0 : ℝ) * v.2 :=
            rfl
          _ = v.1 - 0 := by
            rw [one_mul v.1, VectorSpace.zero_mul]
          _ = v.1 + -0 := rfl
          _ = v.1 + 0 := by rw [h]
          _ = v.1 := by
            rw [add_comm ℝ, zero_add ℝ]
      . calc
        ((1 : ℂ) * v).2 = (1: ℝ) * v.2 + (0 : ℝ) * v.1 :=
          rfl
        _ = v.2 + 0 := by
            rw [one_mul v.2, VectorSpace.zero_mul]
        _ = v.2 := by
            rw [add_comm ℝ, zero_add ℝ]

    mul_add a v u := by
      ext
      . calc
        (a * (v + u)).1 =
          a.re * (v.1 + u.1) + -(a.im * (v.2 + u.2)) := rfl
        _ = a.re * (v.1 + u.1) + -a.im * (v.2 + u.2) := by
          rw [neg_mul_eq_neg_mul']
        _ = a.re * v.1
          + a.re * u.1 + (-a.im * v.2 + -a.im * u.2) := by
          simp only [VectorSpace.mul_add]
        _ = (a.re * v.1 + -a.im * v.2)
          + (a.re * u.1 + -a.im * u.2) := by
          simp [← VectorSpace.add_assoc ℝ,
                VectorSpace.add_comm ℝ]
        _ = (a.re * v.1 - a.im * v.2)
          + (a.re * u.1 - a.im * u.2) := by
          simp [neg_mul_eq_neg_mul']
          rfl
        _ = (a * v + a * u).1 := rfl
      . calc
        (a * (v + u)).2
          = a.re * (v.2 + u.2) + a.im * (v.1 + u.1) := rfl
        _ = a.re * v.2 + a.re * u.2
          + (a.im * v.1 + a.im * u.1) := by
          simp only [VectorSpace.mul_add]
        _ = a.re * v.2 + a.im * v.1
          + (a.re * u.2 + a.im * u.1) := by
          simp [← VectorSpace.add_assoc ℝ,
                VectorSpace.add_comm ℝ]
        _ = (a * v + a * u).2 := rfl

    add_mul a b v := by
      ext
      . calc
          ((a + b) * v).1
            = (a.re + b.re) * v.1 + -((a.im + b.im) * v.2) :=
            rfl
          _ = (a.re + b.re) * v.1 + -(a.im + b.im) * v.2 := by
            simp [← neg_mul_eq_neg_mul']
          _ = (a.re + b.re) * v.1
            + (-a.im + -b.im) * v.2 := by ring
          _ = a.re * v.1 + b.re * v.1
            + (-a.im * v.2 + -b.im * v.2) := by
            simp only [VectorSpace.add_mul]
          _ = a.re * v.1 + -a.im * v.2
            + (b.re * v.1 + -b.im * v.2) := by
            simp [← VectorSpace.add_assoc ℝ,
                VectorSpace.add_comm ℝ]
          _ = a.re * v.1 + -(a.im * v.2)
            + (b.re * v.1 + -(b.im * v.2)) := by
            simp [neg_mul_eq_neg_mul']
          _ = (a * v + b * v).1 := rfl
      . calc
          ((a + b) * v).2
            = (a.re + b.re) * v.2 + (a.im + b.im) * v.1 := rfl
          _ = a.re * v.2 + b.re * v.2
            + (a.im * v.1 + b.im * v.1) := by
            simp only [VectorSpace.add_mul]
          _ = a.re * v.2 + a.im * v.1
            + (b.re * v.2 + b.im * v.1) := by
            simp [← VectorSpace.add_assoc ℝ,
                VectorSpace.add_comm ℝ]
          _ = (a * v + b * v).2 := rfl
  ```

  $`\blacksquare`


```lean -show
end LADR
```
