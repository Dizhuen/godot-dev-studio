GODOT ?= .godot-bin/godot

.PHONY: setup setup-templates check test bench docs-index docs-search export-linux export-web

setup:
	@chmod +x tools/setup_godot.sh
	@./tools/setup_godot.sh

setup-templates:
	@chmod +x tools/setup_godot.sh
	@INSTALL_TEMPLATES=1 ./tools/setup_godot.sh

check:
	@python3 tools/check_project.py
	@python3 tools/docs_search.py --self-test

test:
	@$(GODOT) --headless --path godot --import --quit
	@$(GODOT) --headless --path godot --script res://tests/run_tests.gd

bench:
	@LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s "-screen 0 1280x720x24" \
		$(GODOT) --path godot --rendering-driver opengl3 --script res://tests/run_benchmark.gd

docs-index:
	@python3 tools/docs_search.py --build-index

docs-search:
	@python3 tools/docs_search.py search "$(Q)"

export-linux:
	@mkdir -p build/linux
	@$(GODOT) --headless --path godot --export-release "Linux" ../build/linux/godot-dev-studio.x86_64

export-web:
	@mkdir -p build/web
	@$(GODOT) --headless --path godot --export-release "Web" ../build/web/index.html
