import VersoManual
import Book

open Verso.Genre Manual

def main := manualMain (%doc Book) (config := {
  extraCss := [include_str "custom.css"]
})
