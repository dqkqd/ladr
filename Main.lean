import VersoManual
import Book.Main

open Verso.Genre Manual

def main := manualMain (%doc Book.Main) (config := {
  extraCss := [include_str "custom.css"]
})
