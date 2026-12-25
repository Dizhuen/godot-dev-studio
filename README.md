# Godot Dev Studio (`Godot 4.8-stable`)

Универсальный **шаблон репозитория (Template Repository)** для разработки игр любого жанра (2D, 3D, Pixel Art, RPG, Platformer, FPS, Mobile, Desktop, Web) на базе **Godot 4.8-stable** с полной оффлайн-документацией движка, мультиагентными инструкциями (`AGENTS.md` / `CLAUDE.md` / `GEMINI.md`), библиотекой из **53 скиллов** и автоматизированным CI/CD.

## Запуск новой игры из шаблона

1. Нажмите **Use this template → Create a new repository** на GitHub (или выполните `gh repo create <owner>/<game-name> --template Dizhuen/godot-dev-studio --clone`).
2. Откройте созданный репозиторий в вашем AI-агенте и отправьте готовый поэтапный промпт из [`docs/START_NEW_GAME.md`](docs/START_NEW_GAME.md) — он закрепляет фазовый цикл (`Фаза 0 Интервью → Фаза 1 GDD → Фаза 2 План → Фаза 3 Итеративная разработка`), обязательное чтение скиллов/документации и точки вашего утверждения.

## Что внутри

- **Движок**: **Godot 4.8-stable** (Jolt Physics для 3D, `GL Compatibility` по умолчанию с быстрым переключением на `Forward+` / `Mobile`).
- **Мультиагентные инструкции (`AGENTS.md` как Single Source of Truth)**:
  - `AGENTS.md` — канонические правила, команды проверки, инварианты Godot 4.8 и запрещённые антипаттерны (работает в Codex, Cursor, Copilot, Devin/Windsurf).
  - `CLAUDE.md` (`@AGENTS.md`), `GEMINI.md` (`@./AGENTS.md`), `.gemini/settings.json` и `.github/copilot-instructions.md` — тонкие указатели без дублирования правил.
- **Библиотека из 53 скиллов (`.agents/skills/`)**:
  - **Godot 4.8 Router (`router`)** — единая точка маршрутизации под любые задачи разработки на Godot 4.8.
  - **5 кастомных студийных скиллов (`studio-*`)**:
    - `studio-game-design` — предпродакшн GDD, до 3 фальсифицируемых столпов с tie-breaker, 3-уровневый core loop, MDA, формулы баланса (TTK/DPS/EHP/faucet-sink/XP), 4-шаговый онбординг, аудит эксплойтов.
    - `studio-game-planning` — риск-ориентированное планирование (`M0 Risk Prototype -> M1 Vertical Slice -> M2 Alpha -> M3 Beta -> M4 RC`), матрица рисков, строгий Cut List, атомарные задачи `<= 4` файла и DoD-ворота.
    - `studio-godot-quality` — стандарты качества Godot 4.8: композиция, signal-up/call-down, zero-GC физические запросы (`*_into()`), `ObjectPool`, `AudioManager`, сценовые headless-тесты и бюджеты производительности.
    - `studio-game-feel` — полировка средствами Godot 4.8 (`Trail3D`, `Animation.INTERPOLATION_MAKIMA`, `Control.offset_transform_*`, 8-канальный пул `AudioManager`, квадратичная тряска `trauma^2`, проверка читаемости в grayscale, слайдеры доступности).
    - `studio-critic-review` — состязательный аудит по 4 линзам (Геймдизайнер, Игрок/UX, Инженер Godot 4.8, Перформанс/QA), рубрика `P0/P1/P2`, чек-листы софтлоков/соотношений сторон/ввода и цикл обязательной перепроверки.
  - **47 проверенных открытых скиллов (Apache-2.0)** из [`gamedev-skills/awesome-gamedev-agent-skills`](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) (с сохранением `THIRD_PARTY_LICENSE` и `THIRD_PARTY_NOTICE`):
    - **16 скиллов Godot 4.8** (`godot-gdscript`, `godot-nodes-scenes`, `godot-signals-groups`, `godot-2d-movement`, `godot-tilemap`, `godot-physics`, `godot-ui-control`, `godot-animation`, `godot-shaders`, `godot-3d-essentials`, `godot-resources`, `godot-audio`, `godot-multiplayer`, `godot-export`, `godot-csharp`, `godot-gdscript-headless-testing`).
    - **16 дисциплин** (`game-feel`, `level-design`, `game-ui-ux`, `performance-optimization`, `audio-design`, `camera-systems`, `input-systems`, `physics-tuning`, `save-systems`, `shader-programming`, `procedural-gen`, `game-visuals`, `create-game-assets`, `dialogue-systems`, `game-ai`, `ai-behavior-trees-utility-ai`).
    - **9 жанров** (`platformer`, `roguelike`, `rpg`, `fps-shooter`, `tower-defense`, `card-game`, `visual-novel`, `survival-crafting`, `puzzle`).
    - **6 воркфлоу** (`game-loop`, `game-docs`, `prototype-fast`, `game-jam`, `itch-publish`, `steam-publish`).
- **Полная официальная документация Godot 4.8 (`docs/godot-4.8/`)**:
  - Все **1,639 файлов** из официального репозитория [`godotengine/godot-docs`](https://github.com/godotengine/godot-docs) (ветка `4.8`): **1,112** классов Class Reference (`classes/`), **403** руководства (`tutorials/`), **33** вводных гайда (`getting_started/`), `engine_details/`, `about/`, `community/`.
  - Индекс `docs/CLASSREF_INDEX.json` и CLI-поисковик `tools/docs_search.py`.
- **Модульный каркас ядра (`godot/src/`)**: `EventBus`, `SceneManager`, `AudioManager` (8-канальный пул SFX + кроссфейд музыки), `SaveManager` (атомарный JSON + `.bak`), `SettingsManager`, `StateMachine` / `State`, `ObjectPool`.
- **Стартовые шаблоны жанров (`templates/`)**: `2d_platformer/`, `2d_topdown/`, `3d_first_person/`, `ui_incremental/`.
- **Тесты, бенчмарк и CI (`godot/tests/`, `.github/workflows/ci.yml`)**: статический валидатор проекта и всех 53 скиллов (`tools/check_project.py`), сценовые headless юнит-тесты (`res://tests/test_runner.tscn`), Software-GL бенчмарк (`res://tests/benchmark_runner.tscn`), пресеты экспорта (`Linux`, `Web`, `Windows Desktop`, `Android`) и автосборка Linux + Web в GitHub Actions.

## Быстрый старт (локально)

```bash
# 1. Скачать официальный Godot 4.8-stable (Linux x86_64)
make setup

# 2. Проверить целостность проекта, документации и всех 53 скиллов
make check

# 3. Запустить headless юнит-тесты
make test

# 4. Мгновенный поиск по всей документации Godot 4.8
python3 tools/docs_search.py class CharacterBody3D --section methods
python3 tools/docs_search.py search "Trail3D"
```

## Лицензии сторонних материалов
- Официальная документация в `docs/godot-4.8/`: CC BY 3.0 и MIT (Juan Linietsky, Ariel Manzur и сообщество Godot Engine — см. `docs/godot-4.8/LICENSE.txt`).
- Скиллы в `.agents/skills/` из `gamedev-skills/awesome-gamedev-agent-skills`: Apache License 2.0 (см. `.agents/skills/THIRD_PARTY_LICENSE` и `.agents/skills/THIRD_PARTY_NOTICE`).
