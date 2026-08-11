# Як зібрати Dereross (DEEOS)

## Системні вимоги

| | Linux | macOS | Windows |
|---|---|---|---|
| ОС | Ubuntu 20.04+ | 12.0+ | 10 / 11 |
| RAM | 16 ГБ+ | 16 ГБ+ | 16 ГБ+ |
| Диск | 120 ГБ+ SSD | 120 ГБ+ SSD | 120 ГБ+ SSD |
| CPU | 8 ядер+ | 8 ядер+ | 8 ядер+ |

## Крок 1 — Клонуй репо

```bash
git clone https://github.com/Danik25326/thereross-browser
cd dereross-core
```

## Крок 2 — Setup

```bash
chmod +x scripts/*.sh
./scripts/setup.sh
```

## Крок 3 — Збери

```bash
./scripts/build.sh debug
```

## Крок 4 — Запусти

```bash
../chromium/src/out/DEEOS_Debug/chrome
```

## Windows (специфічно)

```bash
export PATH="/t/depot_tools:$PATH"
export DEPOT_TOOLS_WIN_TOOLCHAIN=0
export WINDOWSSDKDIR="T:/Windows Kits/10"
cd /t/chromium/src
autoninja -C out/DEEOS_Debug chrome
```

## Виникли проблеми?

Пиши в [Issues](https://github.com/Danik25326/thereross-browser/issues).
