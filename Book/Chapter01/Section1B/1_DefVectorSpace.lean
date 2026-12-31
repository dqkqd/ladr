import VersoManual

import Mathlib.Algebra.Field.Defs
import Mathlib.Basic.Real.Basic

import Book.Chapter01.Section1A.«2_Lists»

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean

#doc (Manual) "Definition of Vector Space" =>

```lean -show
namespace LADR
open Lists
```

# Vector Space

```lean
class VectorSpace
  (F V: Type*) [Field F]
  [Add V] [Zero V] [Neg V] [HMul F V V] where
  -- commutativity
  add_comm: ∀ u v : V, u + v = v + u
  -- associativity
  add_assoc: ∀ u v w : V, u + v + w = u + (v + w)
  mul_assoc: ∀ a b : F, ∀ v : V, a * b * v = a * (b * v)
  -- additive identity
  zero_add: ∀ v : V, 0 + v = v
  -- additive inverse
  neg_add_cancel: ∀ v : V, -v + v = 0
  -- multiplicative identity
  one_mul: ∀ v : V, (1 : F) * v = v
  -- distributive properties
  mul_add: ∀ a : F, ∀ u v : V, a * (u + v) = a * u + a * v
  add_mul: ∀ a b : F, ∀ v : V, (a + b) * v = a * v + b * v
```

```lean
namespace VectorSpace

variable {V : Type*} (F : Type*) [Field F]
  [Add V] [Zero V] [Neg V] [HMul F V V] [VectorSpace F V]
```

: We have $`ℝ^{n}` is a vector space over $`ℝ`, and $`ℂ^{n}` is a vector space over $`ℂ`.
  ```lean
  instance {n : ℕ}: VectorSpace F (Fn F n) where

    add_comm u v :=
      funext fun i ↦ _root_.add_comm (u i) (v i)

    add_assoc u v w :=
      funext fun i ↦ _root_.add_assoc (u i) (v i) (w i)

    mul_assoc a b v :=
      funext fun i ↦ _root_.mul_assoc a b (v i)

    zero_add v :=
      funext fun i ↦ _root_.zero_add (v i)

    neg_add_cancel v :=
      funext fun i ↦ _root_.neg_add_cancel (v i)

    one_mul v :=
      funext fun i ↦ _root_.one_mul (v i)

    mul_add a u v :=
      funext fun i ↦  _root_.mul_add a (u i) (v i)

    add_mul a b v :=
      funext fun i ↦ _root_.add_mul a b (v i)
  ```


# $`F^{\infty}`

$`F^{\infty}` is defined to be the set of all sequences of elements of F:

$$`F^{\infty} = \{(x_1,x_2,\cdots) : x_k \in F, k = 1,2,\cdots \}`

In lean, $`F^{\infty}` can be represented as a function, with the parameter to be
the index, similar to {ref "F^n definition"}[$`F^{n}` definition]

```lean
abbrev FInf := ℕ → F
```

: Similar to lists, we can define addition and scalar multiplication for $`F^{\infty}`.

  ```lean
  instance : Add (FInf F)
    where
    add u v := fun i => (u i) + (v i)

  instance : HMul F (FInf F) (FInf F)
    where
    hMul a v := fun i => a * (v i)
  ```

: $`F^{\infty}` is a vector space over $`F`.

  ```lean
  instance : Zero (FInf F) where
    zero := fun _ ↦ 0

  instance : VectorSpace F (FInf F) where

    add_comm u v :=
      funext fun i ↦ _root_.add_comm (u i) (v i)

    add_assoc u v w :=
      funext fun i ↦ _root_.add_assoc (u i) (v i) (w i)

    mul_assoc a b v :=
      funext fun i ↦ _root_.mul_assoc a b (v i)

    zero_add v :=
      funext fun i ↦ _root_.zero_add (v i)

    neg_add_cancel v :=
      funext fun i ↦ _root_.neg_add_cancel (v i)

    one_mul v :=
      funext fun i ↦ _root_.one_mul (v i)

    mul_add a u v :=
      funext fun i ↦  _root_.mul_add a (u i) (v i)

    add_mul a b v :=
      funext fun i ↦ _root_.add_mul a b (v i)
  ```

# $`F^{S}`

: If $`S` is a set, then $`F^{S}` denotes the set of functions from $`S` to $`F`.
  ```lean
  abbrev FS (S : Type*) := S → F

  def fs_example : FS ℚ (Fin 3) :=
  fun i => i.val

  #eval fs_example 2
  ```

: For $`f,g \in F^{S}`,  $`f + g \in F^{S}` is defined
$$`(f + g)(x) = f(x) + g(x)`
  ```lean
  instance (S : Type*) : Add (FS F S) where
    add f g := fun x ↦ f x + g x
  ```

: For $`α \in F` and $`f \in F^{s}`,  $`αf \in F^{S}` is defined
$$`(αf)(x) = αf(x)`
  ```lean
  instance (S : Type*) : HMul F (FS F S) (FS F S)
    where
    hMul a f := fun x ↦ a * f x
  ```

: Some examples with $`F^{S}`
  ```lean
  def fs_odd : FS ℚ ℤ := fun x => x * 2 + 1
  def fs_even : FS ℚ ℤ := fun x => x * 2

  #check (fs_odd + fs_even : FS ℚ ℤ)
  #eval (fs_odd + fs_even) 2

  #check (2 * fs_odd : FS ℚ ℤ)
  #eval 2 * (fs_odd) 2
  ```

: $`F^{S}` is a vector space
  ```lean
  instance (S : Type*) : Zero (FS F S) where
    zero := fun _ ↦ 0

  instance (S : Type*) : Neg (FS F S) where
    neg f := fun x ↦ - (f x)

  instance {S: Type*} : VectorSpace F (FS F S)
    where
    add_comm f g :=
      funext fun x ↦ _root_.add_comm (f x) (g x)

    add_assoc f g h :=
      funext fun x ↦ _root_.add_assoc (f x) (g x) (h x)

    mul_assoc a b f :=
      funext fun x ↦ _root_.mul_assoc a b (f x)

    zero_add f :=
      funext fun x ↦ _root_.zero_add (f x)

    neg_add_cancel f :=
      funext fun x ↦ _root_.neg_add_cancel (f x)

    one_mul f :=
      funext fun x ↦ _root_.one_mul (f x)

    mul_add a f g :=
      funext fun x ↦  _root_.mul_add a (f x) (g x)

    add_mul a b f :=
      funext fun x ↦ _root_.add_mul a b (f x)
  ```

# Vector Space properties

: A vector space has a unique additive identity

  We prove that for all $`z` and $`z'` such that both of them are additive identity, then they must be equal.
  $$`
  \begin{aligned}
  z &= 0 + z  &&\text{0 is additive identity} \\
    &= z + 0  &&\text{commutativity} \\
    &= 0      &&\text{z is additive identity} \\
    &= z' + 0 &&\text{z' is additive identity} \\
    &= 0 + z' &&\text{commutativity} \\
    &= z'     &&\text{0 is additive identity} \\
    \end{aligned}
   `

  ```lean
  include F
  theorem uniq_add_identity:
    ∀ z z' : V,
      (∀ v : V, z + v = 0) → (∀ v : V, z' + v = 0) → z = z'
      := by
        intro z z' hz hz'
        calc
          z = 0 + z := by symm; apply zero_add F
          _ = z + 0 := by apply add_comm F
          _ = 0 := hz 0
          _ = z' + 0 := (hz' 0).symm
          _ = 0 + z' := by apply add_comm F
          _ = z' := by apply zero_add F
  ```

: Every element in a vector space has a unique additive inverse

  Suppose $`v \in V` and $`u` and $`u'` is its additive inverse.
  We have
  $$`
  \begin{aligned}
  u &= 0 + u         &&\text{0 is additive identity} \\
    &= (u' + v) + u  &&\text{w is v's additive inverse} \\
    &= u' + (v + u)  &&\text{associativity} \\
    &= u' + (u + v)  &&\text{commutativity} \\
    &= u' + 0        &&\text{u is v's additive inverse} \\
    &= 0 + u'        &&\text{commutativity} \\
    &= u'            &&\text{0 is additive identity} \\
    \end{aligned}
   `

  ```lean
  include F
  theorem uniq_add_inv:
    ∀ v u u': V,
      u + v = 0 → u' + v = 0 → u = u'
      := by
        intro v u u' hu hu'
        calc
          u = 0 + u := by symm; apply zero_add F
          _ = (u' + v) + u := by rw [hu']
          _ = u' + (v + u) := by apply add_assoc F
          _ = u' + (u + v) := by rw [add_comm F v u]
          _ = u' + 0 := by rw [hu]
          _ = 0 + u' := by apply add_comm F
          _ = u' := by apply zero_add F
  ```

: Subtraction on $`V` can be defined as $`v - w = v + (-w)`

  Example with $`F^{S}`
  ```lean
  instance (S : Type*) : Sub (FS F S) where
    sub f g := f + (-g)
  ```

: The number 0 times a vector: $`0v = 0` for all $`v \in V`.

  We have

  $`
  \begin{aligned}
  0 &= -(0v) + 0v         &&\text{additive inverse} \\
    &= -(0v) + (0 + 0)v   &&\text{0 is an element in a Field} \\
    &= -(0v) + (0v + 0v)  &&\text{distributive property} \\
    &= (-(0v) + 0v) + 0v) &&\text{associativity} \\
    &= 0 + 0v             &&\text{additive inverse} \\
    &= 0v                 &&\text{0 is additive identity} \\
    \end{aligned}
   `

  ```lean
  include F
  theorem zero_mul: ∀ v : V, (0 : F) * v = 0
      := by
        intro v
        let z := (0 : F)
        symm
        calc
          0 = -(z * v) + (z * v) := by
            rw [← neg_add_cancel F]
          _ = -(z * v) + (z + z) * v := by
            have : z = z + z := by rw [_root_.zero_add z]
            rw [← this]
          _ = -(z * v) + (z * v + z * v) := by
            rw [add_mul z z v]
          _ = -(z * v) + z * v + z * v := by
            rw [← add_assoc F]
          _ = 0 + z * v := by
            rw [neg_add_cancel F]
          _ = z * v := by
            rw [zero_add F]
  ```

: A number times the vector 0: $`a0 = 0` for all $`a \in F`.

  ```lean
  include V
  theorem mul_zero: ∀ a : F, a * (0 : V) = 0
      := by
        intro a
        let z := (0 : V)
        symm
        calc
          0 = -(a * z) + (a * z) := by
            rw [← neg_add_cancel F]
          _ = -(a * z) + a * (z + z) := by
            have : z = z + z := by rw [zero_add F]
            rw [← this]
          _ = -(a * z) + (a * z + a * z) := by
            rw [mul_add a z]
          _ = -(a * z) + a * z + a * z := by
            rw [← add_assoc F]
          _ = 0 + a * z := by
            rw [neg_add_cancel F]
          _ = a * z := by
            rw [zero_add F]
  ```

: A number -1 times a vector: $`(-1)v = -v` for all $`v \in V`.

  For all $`v \in V`, we have $`(-1)v + v = (-1)v + 1v = ((-1) + 1)v = 0v = 0`.
  Which means $`(-1)v` is the additive inverse of $`v`, so: $`(-1)v = -v`.


  ```lean
  include F
  theorem minus_one_mul: ∀ v : V, (-1 : F) * v = -v
      := by
        intro v
        suffices h: (-1 : F) * v + v = 0 by
          calc
            (-1 : F) * v = (-1 : F) * v + 0 := by
              rw [add_comm F, zero_add F]
            _ = (-1 : F) * v + (-v + v) := by
              rw [neg_add_cancel F]
            _ = (-1 : F) * v + (v + -v) := by
              rw [add_comm F v]
            _ = ((-1 : F) * v + v) + -v := by rw [add_assoc F]
            _ = 0 + -v := by rw [← h]
            _ = -v := by rw [zero_add F]
        calc
          (-1 : F) * v + v = (-1 : F) * v + (1 : F) * v := by
            rw [one_mul]
          _ = ((-1 : F) + (1 : F)) * v := by rw [add_mul]
          _ = (0 : F) * v := by rw [_root_.neg_add_cancel]
          _ = 0 := zero_mul F v
  ```

```lean -show
end VectorSpace
end LADR
```
