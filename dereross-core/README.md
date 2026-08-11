# dereross-core

Chromium fork — основа браузера Dereross (DEEOS).

## Структура

```
dereross-core/
├── scripts/
│   ├── setup.sh          ← СТАРТ ЗВІДСИ: клонує Chromium, налаштовує depot_tools
│   ├── build.sh          ← збирає браузер (debug / release)
│   ├── update.sh         ← синхронізує з upstream Chromium
│   └── brand.sh          ← замінює назви Chrome → DEEOS у коді
│
├── src/                  ← власний код DEEOS (не Chromium)
│   ├── browser/
│   │   ├── deeos_browser_main.cc   ← точка входу DEEOS
│   │   ├── deeos_content_client.cc ← кастомний контент-клієнт
│   │   └── deeos_content_client.h
│   ├── ai_engine/
│   │   ├── ai_sidebar.cc           ← AI-панель у браузері
│   │   ├── ai_sidebar.h
│   │   ├── page_analyzer.cc        ← аналіз відкритої сторінки
│   │   └── page_analyzer.h
│   ├── shield/
│   │   ├── deeos_shield.cc         ← DEEOS Shield: блокування RU/трекерів
│   │   ├── deeos_shield.h
│   │   └── blocklists/
│   │       ├── ru_domains.txt      ← список RU-доменів
│   │       └── trackers.txt        ← трекери
│   └── edu/
│       ├── workspace.cc            ← Edu Workspace
│       └── workspace.h
│
├── config/
│   ├── deeos_branding.gni          ← назва, версія, іконки для білду
│   └── deeos_features.gni          ← feature flags (що вмикати)
│
├── resources/
│   └── icons/
│       ├── deeos_logo_16.png
│       ├── deeos_logo_32.png
│       ├── deeos_logo_128.png
│       └── deeos_logo_256.png
│
├── docs/
│   ├── BUILD.md                    ← як зібрати браузер
│   ├── ARCHITECTURE.md             ← як влаштований dereross-core
│   └── CONTRIBUTING.md             ← як долучитись
│
├── .github/
│   └── workflows/
│       ├── build-linux.yml         ← CI: автоматичний білд Linux
│       ├── build-windows.yml       ← CI: автоматичний білд Windows
│       └── build-mac.yml           ← CI: автоматичний білд macOS
│
├── .gitignore
├── LICENSE
└── README.md
```

## Залежності

- Python 3.8+
- Git 2.28+
- ~100 ГБ вільного місця (Chromium великий)
- Linux: `build-essential`, `clang`, `ninja-build`
- macOS: Xcode Command Line Tools
- Windows: Visual Studio 2022+ з C++ компонентами

## Починаємо

```bash
./scripts/setup.sh        # перший раз — займає 1-2 год
./scripts/build.sh debug  # debug-білд
./scripts/build.sh release # release-білд
```
