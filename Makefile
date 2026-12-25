GODOT ?= .godot-bin/godot
SLUG ?= my_prop
TEMPLATE ?= hard_surface_prop

.PHONY: setup setup-templates setup-blender check test bench docs-index docs-search export-linux export-web asset-init asset-build asset-inspect asset-import asset-status

setup:
	@chmod +x tools/setup_godot.sh
	@./tools/setup_godot.sh

setup-templates:
	@chmod +x tools/setup_godot.sh
	@INSTALL_TEMPLATES=1 ./tools/setup_godot.sh

setup-blender:
	@chmod +x tools/setup_blender_studio.sh
	@./tools/setup_blender_studio.sh

check:
	@python3 tools/check_project.py
	@python3 tools/docs_search.py --self-test

test:
	@$(GODOT) --headless --path godot --import --quit
	@$(GODOT) --headless --path godot res://tests/test_runner.tscn

bench:
	@LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s "-screen 0 1280x720x24" \
		$(GODOT) --path godot --rendering-driver opengl3 res://tests/benchmark_runner.tscn

docs-index:
	@python3 tools/docs_search.py --build-index

docs-search:
	@python3 tools/docs_search.py search "$(Q)"

asset-init:
	@python3 tools/asset_pipeline.py init --slug "$(SLUG)" --template "$(TEMPLATE)"

asset-build:
	@python3 tools/asset_pipeline.py build --slug "$(SLUG)"

asset-inspect:
	@python3 tools/asset_pipeline.py inspect --slug "$(SLUG)"

asset-import:
	@python3 tools/asset_pipeline.py import-godot --slug "$(SLUG)"

asset-status:
	@python3 tools/asset_pipeline.py status

export-linux:
	@mkdir -p build/linux
	@$(GODOT) --headless --path godot --export-release "Linux" ../build/linux/godot-dev-studio.x86_64

export-web:
	@mkdir -p build/web
	@$(GODOT) --headless --path godot --export-release "Web" ../build/web/index.html
