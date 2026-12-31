import VersoManual
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.FinCases

import Book.Chapter01.Section1A.«1_ComplexNumbers»
import Book.Chapter01.Section1A.«2_Lists»

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean

#doc (Manual) "Exercises 1A" =>

```lean -show
namespace LADR
open Complex
open Lists
open Real
```

*1.* Show that $`α + β = β + α` for all $`α,β ∈ ℂ`.

: Proof

  This is proved in {ref "complex-numbers-commutativity"}[Complex Numbers Commutativity]. $`\blacksquare`

*2.* Show that $`(α + β) + γ = α + (β + γ)` for all $`α,β,γ ∈ ℂ`.

: Proof

  This is proved in {ref "complex-numbers-associativity"}[Complex Numbers Associativity]. $`\blacksquare`


*3.* Show that $`(αβ)γ = α(βγ)` for all $`α,β,γ ∈ ℂ`.

: Proof

  This is proved in {ref "complex-numbers-associativity"}[Complex Numbers Associativity]. $`\blacksquare`

*4.* Show that $`γ(α + β) = γα + γβ` for all $`α,β,γ ∈ ℂ`.

: Proof

  This is proved in {ref "complex-numbers-distrib"}[Complex Numbers Distributive property]. $`\blacksquare`

*5.* Show that for every $`α ∈ ℂ` there exists a unique $`β ∈ ℂ` such that $`α + β = 0`.

: Proof

  This is proved in {ref "complex-numbers-add-inverse"}[Complex Numbers Additive inverse]. $`\blacksquare`

*6.* Show that for every $`α ∈ ℂ` and $`α ≠ 0`, there exists a unique $`β ∈ ℂ` such that $`αβ = 1`.

: Proof

  This is proved in {ref "complex-numbers-mul-inverse"}[Complex Numbers Multiplicative inverse]. $`\blacksquare`


*7.* Show that

$$`\frac{-1 + \sqrt{3}i}{2}` is a cube root of 1


: Lean Proof

  ```lean
  example: (⟨-1/2, √3/2⟩: ℂ) ^ 3 = 1 := by
    have h : √3 ^ 2 = 3 := Real.sq_sqrt'
    ext
    . simp [pow_succ]
      linear_combination (3/8 : ℝ) * h
    simp [pow_succ]
    linear_combination (-√3/8) * h
  ```

  $`\blacksquare`
*8.* Find two distinct square roots of $`i`.

: Proof

  Suppose $`(a + bi)^{2} = i`, we have
  $$`
  \begin{cases}
  a^2 - b^2 = 0 \\
  2ab = 1
  \end{cases}
  \implies
  \begin{cases}
  a = b \\
  a^2 = \frac{1}{2}
  \end{cases}
  \implies
  \begin{aligned}
  a &= b = \frac{\sqrt{2}}{2} \\
  a &= b = -\frac{\sqrt{2}}{2}
  \end{aligned}
  `

: Lean Proof

  ```lean
  example: (⟨√2/2, √2/2⟩: ℂ) ^ 2 = ⟨0, 1⟩  := by
    have h : √2 ^ 2 = 2 := Real.sq_sqrt'
    ext
    . simp [pow_succ]
    simp [pow_succ]
    linear_combination (1/2) * h

  example: (⟨-√2/2, -√2/2⟩: ℂ) ^ 2 = ⟨0, 1⟩  := by
    have h : √2 ^ 2 = 2 := Real.sq_sqrt'
    ext
    . simp [pow_succ]
    simp [pow_succ]
    linear_combination (1/2) * h
  ```

  $`\blacksquare`

*9.* Find $`x ∈ ℝ^{4}` such that $`(4,-3,1,7) + 2x = (5,9,-6,8)`

: Proof

  $$`x = ((5,9,-6,8) - (4,-3,1,7)) / 2 = (0.5,6,-3.5,0.5)`

: Lean Proof

  ```lean
  example (x : (Fn ℝ 4)):
    x = ![0.5,6,-3.5,0.5] →
      ![4,-3,1,7] + 2 * x = ![5,9,-6,8] := by
        intro h
        subst h
        simp
        funext i
        fin_cases i <;> simp <;> ring
  ```

  $`\blacksquare`

*10.* Explain why there does not exist $`γ ∈ ℂ` such that

$$`γ(2-3i,5+4i,-6+7i) = (12-5i,7+22i,-32-9i)`

: Proof

  Suppose $`γ = a + bi`, from the first element, we have $`(a + bi)(2 - 3i) = (12 - 5i)`
  $$`
  \begin{cases}
  2a + 3b = 12 \\
  -3a + 2b = -5
  \end{cases}
  \implies
  \begin{cases}
  a = 3 \\
  b = 2
  \end{cases}
  `

  However, for the third element, we have
  $$`
  \begin{cases}
  -6a - 7b = -32 \\
  7a - 6b = -9
  \end{cases}
  \implies
  \begin{cases}
  a = \frac{129}{85} \\
  b = \frac{278}{85}
  \end{cases}
  `

  This is a contradiction.

: Lean Proof

  ```lean
  example:
    ¬ ∃ γ : ℂ,
      γ * (![⟨2,-3⟩, ⟨5,4⟩, ⟨-6,7⟩] : (Fn ℂ 3))
        = (![⟨12,-5⟩, ⟨7,22⟩, ⟨-32,-9⟩] : (Fn ℂ 3))
      := by
        rintro ⟨γ, h⟩
        have h0 : γ * ⟨2, -3⟩ = ⟨12, -5⟩ := congrFun h 0
        have h2 : γ * ⟨-6, 7⟩ = ⟨-32, -9⟩ := congrFun h 2
        simp [Complex.ext_iff] at *

        obtain ⟨h0re, h0im⟩ := h0
        have hx0 : γ.re = 3 := by linarith

        obtain ⟨h2re, h2im⟩ := h2
        have hx2 : γ.re = 129 / 85 := by linarith

        -- contradiction
        linarith
  ```

  $`\blacksquare`

*11.* Show that $`(x + y) + z = x + (y + z)` for all $`x,y,z ∈ F^{n}`.

: Lean Proof

  ```lean
  example [Field F] :
    ∀ x y z: Fn F n, x + y + z = x + (y + z) := by
      intro x y z
      funext i
      exact add_assoc (x i) (y i) (z i)
  ```

  $`\blacksquare`

*12.* Show that $`(ab)x = a(bx)` for all $`x ∈ F^{n}` and $`a,b ∈ F `

: Lean Proof

  ```lean
  example [Field F] :
    ∀ x: Fn F n, ∀ a b : F, a * b * x = a * (b * x) := by
      intro x a b
      funext i
      exact mul_assoc a b (x i)
  ```

  $`\blacksquare`

*13.* Show that $`1x = x` for all $`x ∈ F^{n}`.

: Lean Proof

  ```lean
  example [Field F] :
    ∀ x: Fn F n, 1 * x = x := by
      intro x
      funext i
      exact one_mul (x i)
  ```

  $`\blacksquare`

*14.* Show that $`α(x + y) = αx + αy` for all $`α ∈ F`, $`x, y ∈ F^{n}`.

: Lean Proof

  ```lean
  example [Field F] :
    ∀ x y : Fn F n, ∀ α : F, α * (x + y) = α * x + α * y := by
      intro x y α
      funext i
      exact mul_add α (x i) (y i)
  ```

  $`\blacksquare`

*15.* Show that $`(a + b)x = ax + bx` for all $`a, b ∈ F`, $`x ∈ F^{n}`.

: Lean Proof

  ```lean
  example [Field F] :
    ∀ x : Fn F n, ∀ a b : F, (a + b) * x = a * x + b * x := by
      intro x a b
      funext i
      exact add_mul a b (x i)
  ```

  $`\blacksquare`

```lean -show
end LADR
```
