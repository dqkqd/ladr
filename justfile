serve:
  uv run serve.py --d _out/html-multi/

watch:
  watchexec -e lean just build

build:
  lake run versoMain ./Main.lean

typos:
  typos
