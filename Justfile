# afm-pandoc Justfile

set shell := ["bash", "-uc"]

default:
    @just --list --unsorted

# golden snapshot tests
test:
    bash test/run.sh

# render the example doc to HTML
example:
    pandoc --lua-filter=src/aozora.lua --to=html5 examples/sample.md > examples/sample.html
    @echo "wrote examples/sample.html"

# lint Lua via luacheck if installed
lint:
    @command -v luacheck >/dev/null && luacheck src/ || echo "luacheck not installed; skipping"
