# Godot Dev Studio (`Godot 4.8-stable`)

Универсальный **шаблон репозитория (Template Repository)** для разработки игр любого жанра (2D, 3D, Pixel Art, RPG, Platformer, FPS, Mobile, Desktop, Web) на базе **Godot 4.8-stable** с полной оффлайн-документацией движка, мультиагентными инструкциями (`AGENTS.md` / `CLAUDE.md` / `GEMINI.md`), библиотекой из **54 скиллов**, встроенным **3D-мостом в `Dizhuen/blender-dev-studio` (Blender 5.3.1)** и автоматизированным CI/CD.

## Запуск новой игры из шаблона

1. Нажмите **Use this template → Create a new repository** на GitHub (или выполните `gh repo create <owner>/<game-name> --template Dizhuen/godot-dev-studio --clone`).
2. Откройте созданный репозиторий в вашем AI-агенте и отправьте готовый поэтапный промпт из [`docs/START_NEW_GAME.md`](docs/START_NEW_GAME.md) — он закрепляет фазовый цикл (`Фаза 0 Интервью → Фаза 1 GDD → Фаза 2 План и список 3D-ассетов → Фаза 3 Итеративная разработка`), обязательное чтение скиллов/документации и точки вашего утверждения.

## Что внутри

- **Движок**: **Godot 4.8-stable** (Jolt Physics для 3D, `GL Compatibility` по умолчанию с быстрым переключением на `Forward+` / `Mobile`).
- **Автономный 3D-пайплайн с Blender 5.3.1 (`tools/setup_blender_studio.sh`, `tools/asset_pipeline.py`)**:
  - По команде `make setup-blender` автоматически подключает [`Dizhuen/blender-dev-studio`](https://github.com/Dizhuen/blender-dev-studio) в `.blender-studio/` (в `.gitignore`) и устанавливает Blender 5.3.1.
  - Позволяет Godot-агенту самостоятельно планировать нужные 3D-модели (`assets_src/3d/ASSET_LIST.md`), генерировать их по циклу `init → build → inspect (8-ракурсный contact_sheet.png + mesh_audit.json) → доработка до PASS` и импортировать проверенные `.glb` напрямую в `godot/assets/models/<slug>/<slug>.glb` с проверкой через `godot --headless --import`.
- **Мультиагентные инструкции (`AGENTS.md` как Single Source of Truth)**:
  - `AGENTS.md` — канонические правила, команды проверки, инварианты Godot 4.8 и запрещённые антипаттерны (работает в Codex, Cursor, Copilot, Devin/Windsurf).
  - `CLAUDE.md` (`@AGENTS.md`), `GEMINI.md` (`@./AGENTS.md`), `.gemini/settings.json` и `.github/copilot-instructions.md` — тонкие указатели без дублирования правил.
- **Библиотека из 54 скиллов (`.agents/skills/`)**:
  - **Godot 4.8 Router (`router`)** — единая точка маршрутизации под любые задачи разработки на Godot 4.8.
  - **6 кастомных студийных скиллов (`studio-*`)**:
    - `studio-game-design` — предпродакшн GDD, до 3 фальсифицируемых столпов с tie-breaker, 3-уровневый core loop, MDA, формулы баланса, 4-шаговый онбординг, аудит эксплойтов.
    - `studio-game-planning` — риск-ориентированное планирование (`M0 -> M4`), матрица рисков, Cut List, атомарные задачи `<= 4` файла и DoD-ворота.
    - `studio-3d-asset-pipeline` — автономная генерация 3D-моделей через `Dizhuen/blender-dev-studio` (Blender 5.3.1), визуальный цикл доработки и импорт `.glb` в Godot 4.8.
    - `studio-godot-quality` — стандарты качества Godot 4.8: композиция, signal-up/call-down, zero-GC физические запросы (`*_into()`), `ObjectPool`, `AudioManager`, сценовые headless-тесты и бюджеты производительности.
    - `studio-game-feel` — полировка средствами Godot 4.8 (`Trail3D`, `Animation.INTERPOLATION_MAKIMA`, `Control.offset_transform_*`, 8-канальный пул `AudioManager`, квадратичная тряска `trauma^2`, проверка читаемости в grayscale, слайдеры доступности).
    - `studio-critic-review` — состязательный аудит по 4 линзам (Геймдизайнер, Игрок/UX, Инженер Godot 4.8, Перформанс/QA), рубрика `P0/P1/P2`, чек-листы софтлоков/соотношений сторон/ввода и цикл обязательной перепроверки.
  - **47 проверенных открытых скиллов (Apache-2.0)** из [`gamedev-skills/awesome-gamedev-agent-skills`](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) (16 Godot 4.8, 16 дисциплин, 9 жанров, 6 воркфлоу).
- **Полная официальная документация Godot 4.8 (`docs/godot-4.8/`)**: 1,639 файлов (`1,112` классов, `403` руководства, `33` вводных гайда) + `tools/docs_search.py`.
- **Модульный каркас ядра (`godot/src/`)**: `EventBus`, `SceneManager`, `AudioManager`, `SaveManager`, `SettingsManager`, `StateMachine` / `State`, `ObjectPool`.
- **Стартовые шаблоны жанров (`templates/`)**: `2d_platformer/`, `2d_topdown/`, `3d_first_person/`, `ui_incremental/`.
- **Тесты, бенчмарк, 3D-мост и CI (`godot/tests/`, `.github/workflows/ci.yml`)**: статический валидатор (`tools/check_project.py`), headless юнит-тесты, Software-GL бенчмарк, сквозная проверка 3D-моста `Blender 5.3.1 -> Godot 4.8 GLB` и автосборка Linux + Web.

## Быстрый старт (локально)

```bash
# 1. Скачать Godot 4.8-stable (Linux x86_64)
make setup

# 2. (Для 3D-игр) Подключить Dizhuen/blender-dev-studio и Blender 5.3.1
make setup-blender

# 3. Проверить целостность проекта, документации и всех 54 скиллов
make check

# 4. Запустить headless юнит-тесты
make test

# 5. Сгенерировать, проинспектировать и импортировать 3D-модель в Godot
make asset-init SLUG=supply_crate TEMPLATE=hard_surface_prop
make asset-build SLUG=supply_crate
make asset-inspect SLUG=supply_crate
make asset-import SLUG=supply_crate
```

## Лицензии сторонних материалов
- Официальная документация в `docs/godot-4.8/`: CC BY 3.0 и MIT (см. `docs/godot-4.8/LICENSE.txt`).
- Скиллы в `.agents/skills/` из `gamedev-skills/awesome-gamedev-agent-skills`: Apache License 2.0 (см. `.agents/skills/THIRD_PARTY_LICENSE` и `.agents/skills/THIRD_PARTY_NOTICE`).
