import VersoManual
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean

#doc (Manual) "Lists" =>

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
