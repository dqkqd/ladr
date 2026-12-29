watch:
  uv run python -m http.server --d _out/html-multi

build:
  lake run versoMain Main.lean

typos:
  typos
