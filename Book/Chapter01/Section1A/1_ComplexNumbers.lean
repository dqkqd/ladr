import VersoManual
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean

#doc (Manual) "Complex Numbers" =>

%%%
tag := "complex-numbers"
%%%

```lean -show
namespace LADR
```

We represent complex number with two parts in ℝ: real and imagine

```lean
@[ext]
structure Complex where
  re: ℝ
  im: ℝ

scoped notation "ℂ" => Complex
```

```lean -show
namespace Complex
```

Addition in ℂ is defined by $`(a + bi) + (c + di) = (a + c) + (b + d)i`.
```lean
instance : Add ℂ :=
  ⟨fun ⟨a, b⟩ ⟨c, d⟩ ↦ ⟨a + c, b + d⟩⟩

@[simp] lemma add_re (α β: ℂ):
  (α + β).re = α.re + β.re := rfl
@[simp] lemma add_im (α β: ℂ):
  (α + β).im = α.im + β.im := rfl
```

Multiplication in ℂ is defined by $`(a + bi)(c + di) = (ac - bd) + (ad + bc)i`
```lean
instance : Mul ℂ :=
  ⟨fun ⟨a, b⟩ ⟨c, d⟩ ↦ ⟨a * c - b * d, a * d + b * c⟩⟩

@[simp] lemma mul_re (α β: ℂ):
  (α * β).re = α.re * β.re - α.im * β.im := rfl

@[simp] lemma mul_im (α β : ℂ):
  (α * β).im = α.re * β.im + α.im * β.re := rfl
```

*Example 1:*

```lean
example: (⟨2, 3⟩: ℂ) * ⟨4, 5⟩ = ⟨-7, 22⟩ := by
  ext
  . simp only [mul_re]; ring
  . simp only [mul_im]; ring
```

# Properties of complex arithmetic

## Commutativity

%%%
tag := "complex-numbers-commutativity"
%%%

Commutativity property can be proved by unpacking addition and multiplication.

: Addition
  ```lean
  theorem add_comm': ∀ (α β : ℂ), α + β = β + α := by
    intro α β
    ext
    . simp only [add_re]; apply add_comm
    . simp only [add_im]; apply add_comm
  ```

: Multiplication
  ```lean
  theorem mul_comm': ∀ (α β : ℂ), α * β = β * α := by
    intro α β
    ext
    . simp only [mul_re]; ring
    . simp only [mul_im]; ring
  ```

## Associativity

%%%
tag := "complex-numbers-associativity"
%%%

: Addition
  ```lean
  theorem add_assoc': ∀ (α β γ : ℂ), α + β + γ = α + (β + γ)
  := by
    intro α β γ
    ext
    . simp only [add_re]; ring
    . simp only [add_im]; ring
  ```

: Multiplication
  ```lean
  theorem mul_assoc': ∀ (α β γ : ℂ), α * β * γ = α * (β * γ)
  := by
    intro α β γ
    ext <;> simp only [mul_re, mul_im] <;> ring
  ```

## Identities

: Additive identity

  Add identity states that there exists $`0 ∈ ℂ` such that for all $`α ∈ C, α + 0 = α`.
  Define $`0 + 0i` as $`0` on ℂ.
  ```lean
  instance : Zero ℂ := ⟨⟨0, 0⟩⟩
  @[simp] lemma zero_re : (0 : ℂ).re = 0 := rfl
  @[simp] lemma zero_im : (0 : ℂ).im = 0 := rfl
  ```

  Then the additive identity property holds because
  $$`α + 0 = (a + bi) + (0 + 0i) = (a + 0) + (b + 0)i = a + bi`.
  ```lean
  theorem zero_add': ∀ (α : ℂ), 0 + α = α := by
    intro α
    ext
    . simp only [add_re, zero_re]; ring
    . simp only [add_im, zero_im]; ring
  ```

: Multiplicative identity

  Multiplicative identity states that there exists $`1 ∈ ℂ` such that for all $`α ∈ C, α1 = α`.
  Define $`1 + 0i` as $`1` on ℂ.
  ```lean
  instance : One ℂ := ⟨⟨1, 0⟩⟩
  @[simp] lemma one_re : (1 : ℂ).re = 1 := rfl
  @[simp] lemma one_im : (1 : ℂ).im = 0 := rfl
  ```

  Then the multiplicative identity holds because
  $$`α1 = (a + bi)(1 + 0i) = a1 - b0 + (a0 + b1)i = a + bi`
  ```lean
  theorem one_mul': ∀ (α : ℂ), 1 * α = α := by
    intro α
    ext
    . simp only [mul_re, one_re, one_im]; ring
    . simp only [mul_im, one_re, one_im]; ring
  ```

## Additive inverse

%%%
tag := "complex-numbers-add-inverse"
%%%

Adidtive inverse states that for all $`α ∈ ℂ`:
  - Exists $`β ∈ ℂ`, such that $`α + β = 0`
  - Such $`β` is unique

Define additive inverse of $`α = a + bi` as $`-α = (-a) + (-b)i`.
```lean
instance : Neg ℂ where
  neg z := ⟨-z.re, -z.im⟩

@[simp] lemma neg_re (α : ℂ): (-α).re = -(α.re) := by
   simp [Neg.neg]
@[simp] lemma neg_im (α : ℂ): (-α).im = -(α.im) := by
   simp [Neg.neg]
```

: For all $`α ∈ ℂ`, $`β = -α` satisfies $`α + β = 0`.
  ```lean
  theorem neg_add_cancel': ∀ α : ℂ, -α + α = 0 := by
    intro α
    ext
    . simp only [zero_re, add_re, neg_re]; ring
    simp only [zero_im, add_im, neg_im]; ring
  ```

: Such $`β` is unique. Suppose there is $`γ` such that $`α + γ = 0`, then $`β = γ`.
  ```lean
  theorem add_inv_uniq':
    ∀ α β γ: ℂ, α + β = 0 ∧ α + γ = 0 → β = γ := by

      have add_inv_is_neg {z w : ℂ}: z + w = 0 → w = -z := by
        simp [Complex.ext_iff]
        intro hre him
        constructor
        . exact eq_neg_of_add_eq_zero_right hre
        exact eq_neg_of_add_eq_zero_right him

      rintro α β γ ⟨hβ, hγ⟩
      have βenα := add_inv_is_neg hβ
      have γenα := add_inv_is_neg hγ
      exact βenα.trans γenα.symm
  ```

Subtraction on ℂ is addition with additive inverse, and be defined as
  $$`β - α = β + (-α)`

```lean
instance : Sub ℂ where
  sub z w := z + (-w)

@[simp] lemma sub_re (α β: ℂ):
  (α - β).re = α.re - β.re := rfl
@[simp] lemma sub_im (α β: ℂ):
  (α - β).im = α.im - β.im := rfl

example : (⟨3,4⟩ : ℂ) - ⟨2,2⟩ = ⟨1,2⟩ := by
  ext
  . simp [sub_re]; ring
  simp [sub_im]; ring
```

## Multiplicative inverse

%%%
tag := "complex-numbers-mul-inverse"
%%%

Multiplicative inverse states that for all $`α ∈ ℂ` and $`α ≠ 0`:
  - Exists $`β ∈ ℂ`, such that $`αβ = 1`
  - Such $`β` is unique

For $`α = a + bi`, we can define its multiplicative inverse with
$$`\frac{1}{α} = \frac{1}{a + bi} = \frac{(a - bi)}{(a + bi)(a - bi)} = \frac{a - bi}{a^2 + b^2} = \frac{a}{a^2 + b^2} + \left(-\frac{b}{a^2 + b^2}\right) i`

```lean
noncomputable instance : Inv ℂ where
  inv z :=
    ⟨z.re / (z.re^2 + z.im^2), -z.im / (z.re^2 + z.im^2)⟩

@[simp] lemma inv_re (α : ℂ):
  α⁻¹.re = α.re / (α.re^2 + α.im^2) := by simp [Inv.inv]
@[simp] lemma inv_im (α : ℂ):
  α⁻¹.im = -α.im / (α.re^2 + α.im^2) := by simp [Inv.inv]
```

: For all $`α ∈ ℂ, α ≠ 0`, $`β = α⁻¹` satisfies $`αβ = 1`.
  ```lean
  lemma not_zero' {α : ℂ}: α ≠ 0 → α.re^2 + α.im^2 ≠ 0 := by
      simp [Complex.ext_iff]
      intro ne0 h
      have : α.re = 0 ∧ α.im = 0 := sq_add_sq_eq_zero.mp h
      exact ne0 this.1 this.2

  theorem mul_inv_cancel': ∀ α : ℂ, α ≠ 0 → α * α⁻¹ = 1 := by
    intro α h
    ext
    . simp [← mul_div_assoc, ← sq, ← sub_div]
      exact not_zero' h
    simp [← mul_div_assoc, ← add_div]
    left
    ring
  ```

: Such $`β` is unique. Suppose there is $`γ` such that $`αγ = 1`, then $`β = γ`.
  ```lean
  theorem mul_inv_uniq':
    ∀ α β γ: ℂ, α ≠ 0 ∧ α * β = 1 ∧ α * γ = 1 → β = γ := by
      have mul_inv_is_inv {z w : ℂ}:
        z ≠ 0 → z*w = 1 → w = z⁻¹ := by
          intro ne0
          simp [Complex.ext_iff]
          intro h1 h2
          rw [
            eq_div_iff (not_zero' ne0),
            eq_div_iff (not_zero' ne0),
            mul_add, mul_add, sq, sq]

          have heq1: z.im * w.re = -(z.re * w.im) := by
            linear_combination h2
          have heq2: z.re * w.im = -(z.im * w.re) := by
            linear_combination h2

          rw [
            ← mul_assoc w.re z.im,
            ← mul_assoc w.im z.re,
            mul_comm w.im z.re,
            mul_comm w.re z.im,
          ]
          constructor
          . rw [heq1]; linear_combination z.re * h1
          rw [heq2]; linear_combination -z.im * h1

      rintro α β γ ⟨hα, hβ, hγ⟩
      have βenα := mul_inv_is_inv hα hβ
      have γenα := mul_inv_is_inv hα hγ
      exact βenα.trans γenα.symm
  ```


For $`α ≠ 0`, division on ℂ is defined by
  $$`\frac{β}{α} = βα^{-1}`

```lean
noncomputable instance : Div ℂ where
  div z w := z * w⁻¹

@[simp] lemma div_re (α β: ℂ):
  (β / α).re =
    (α.re * β.re + α.im * β.im) / (α.re^2 + α.im^2) := by
      have: β / α = β * α⁻¹ := rfl
      simp [this]
      linear_combination

@[simp] lemma div_im (α β: ℂ):
  (β / α).im =
    (β.im * α.re - β.re * α.im) / (α.re^2 + α.im^2) := by
      have: β / α = β * α⁻¹ := rfl
      simp [this]
      linear_combination
```
## Distributive property

%%%
tag := "complex-numbers-distrib"
%%%

For all $`α, β, γ ∈ ℂ`, we have $`γ(α + β) = γα + γβ`

```lean
theorem left_distrib':
  ∀ γ α β: ℂ, γ * (α + β) = γ * α + γ * β := by
    intro α β γ
    ext <;> simp <;> linear_combination
```

## Power

Given a complex number $`α` and an integer $`n ∈ ℕ`,
the power $`α^{n}` is defined as

$$`α^{n} = \underbrace{α \cdots\cdots\cdots α}_{n \text{ times}}`


```lean
def npow (z : ℂ): ℕ → ℂ
 | 0 => 1
 | n + 1 => (npow z n) * z

local instance : Pow ℂ ℕ where
  pow z n := npow z n

@[simp] lemma pow_zero' (α : ℂ): α ^ 0 = 1 := rfl
@[simp] lemma pow_succ' (α : ℂ) (n : ℕ):
   α ^ (n + 1) = α ^ n * α := rfl

example: (⟨1, 2⟩ : ℂ) ^ 3 = ⟨-11, -2⟩ := by
  simp
  ext <;> simp <;> linear_combination
```

```lean -show
end Complex
end LADR
```
