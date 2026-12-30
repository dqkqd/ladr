import VersoManual
import Book.Main

open Verso.Genre Manual

def main := manualMain (%doc Book.Main) (config := {
  extraCss := [include_str "custom.css"]
  -- allow render sections into different pages
  htmlDepth := 3
})
