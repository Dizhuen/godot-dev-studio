# Godot Dev Studio (`Godot 4.8-stable`)

Универсальное, готовое к продакшену окружение для разработки игр любого жанра (2D, 3D, Pixel Art, RPG, Platformer, FPS, Mobile, Desktop, Web) на базе **самой последней стабильной версии Godot 4.8-stable** с полной оффлайн-документацией движка и автоматизированным CI/CD.

## Что внутри

- **Движок**: **Godot 4.8-stable** (Jolt Physics для 3D, `GL Compatibility` по умолчанию с быстрым переключением на `Forward+` / `Mobile`).
- **Полная официальная документация Godot 4.8 (`docs/godot-4.8/`)**:
  - Все **1,639 файлов** из официального репозитория [`godotengine/godot-docs`](https://github.com/godotengine/godot-docs) (ветка `4.8`): полный Class Reference (`classes/`), все руководства (`tutorials/`, `getting_started/`, `engine_details/`, `about/`).
  - Машиночитаемый индекс всех классов (`docs/CLASSREF_INDEX.json`) и быстрый CLI-поисковик (`tools/docs_search.py`).
  - Инженерное руководство для ИИ-агентов и разработчиков (`docs/AGENT_GUIDE.md`).
- **Модульный каркас ядра (`godot/src/`)**:
  - `EventBus` — типизированная шина событий.
  - `SceneManager` — переключение сцен с плавным fade-переходом.
  - `AudioManager` — пул из 8 SFX-каналов + кроссфейд музыки (`Master`, `Music`, `SFX`, `UI`).
  - `SaveManager` — версионированные JSON-сохранения с атомарной записью и резервными копиями (`.bak`).
  - `SettingsManager` — хранение пользовательских настроек (`ConfigFile`).
  - `StateMachine` / `State` и `ObjectPool` — переиспользуемые базовые классы для игровой логики и оптимизации.
- **Стартовые шаблоны жанров (`templates/`)**:
  - `2d_platformer/` (coyote time, jump buffer, переменная высота прыжка)
  - `2d_topdown/` (8-направленное движение с инерцией)
  - `3d_first_person/` (3D-контроллер с mouse-look, готов к Jolt Physics)
  - `ui_incremental/` (форматтер больших чисел для стратегий и idle-игр)
- **Тесты, бенчмарк и CI (`godot/tests/`, `.github/workflows/ci.yml`)**:
  - Статический валидатор проекта и ссылок `res://` (`tools/check_project.py`).
  - Headless юнит-тесты без внешних зависимостей (`godot/tests/run_tests.gd`).
  - Software-GL рендер-бенчмарк под Xvfb + Mesa `llvmpipe` (`godot/tests/run_benchmark.gd`).
  - Готовые пресеты экспорта (`Linux`, `Web`, `Windows Desktop`, `Android`) и автоматическая сборка Linux + Web в GitHub Actions.

## Быстрый старт

```bash
# 1. Скачать официальный Godot 4.8-stable (Linux x86_64)
make setup

# 2. Проверить целостность проекта и документации
make check

# 3. Запустить headless юнит-тесты
make test

# 4. Мгновенный поиск по всей документации Godot 4.8
python3 tools/docs_search.py class CharacterBody3D --section methods
python3 tools/docs_search.py search "NavigationAgent2D"
```

## Лицензия документации
Официальная документация в `docs/godot-4.8/` распространяется по лицензиям CC BY 3.0 и MIT (авторы: Juan Linietsky, Ariel Manzur и сообщество Godot Engine — см. `docs/godot-4.8/LICENSE.txt`).
