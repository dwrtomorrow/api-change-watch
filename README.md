# Навык «Проверка изменений API (WMS)» — как установить и как делиться

Комплект: навык (`api-change-watch`) + две слэш-команды (`/api-check`, `/api-sources`) + скрипт выгрузки xlsx.

```
api-change-watch-share/
├── index.json                       # манифест для HTTP-каталога
├── install.ps1                      # установка одной командой
├── api-change-watch/
│   ├── SKILL.md
│   ├── references/
│   │   ├── workflow.md              # регламент в машинном виде
│   │   ├── output-format.md         # шаблоны А1/А2/Б/В/Г/Д
│   │   ├── sources.md               # реестр, обходы блокировок, baseline
│   │   └── regulation-original.txt  # исходный «Проверка API.txt» (эталон)
│   └── scripts/dump-xlsx.ps1
└── commands/
    ├── api-check.md
    └── api-sources.md
```

## Вариант 1. Одна машина (быстро, себе)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Копирует навык и команды в `%USERPROFILE%\.config\opencode\`. Перезапуск не нужен: OpenCode подхватывает новые файлы на ходу.

Проверка: в списке навыков появляется «Проверка изменений API (WMS)», работает `/api-check`.

## Вариант 2. Проект + git (для команды, версионируется)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -Scope Project -ProjectDir "D:\work\wms"
```

Появятся `D:\work\wms\.opencode\skills\api-change-watch\...` и `D:\work\wms\.opencode\commands\*.md`. Закоммитить — и у всех, кто откроет эту папку, навык и команды есть сразу, без установки.

Это лучший вариант для команды: изменения навыка видны в диффах и ревьюятся как код.

## Вариант 3. HTTP-каталог (централизованные обновления)

Выложить содержимое этой папки на любой статический хостинг (GitHub Pages, внутренний nginx, S3) так, чтобы `index.json` был в корне. У коллег в `opencode.json`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "skills": ["https://skills.example.com/api-change-watch/"]
}
```

OpenCode скачает файлы из `<URL>/api-change-watch/<файл>`. Чтобы обновление дошло до клиентов, **поднимать `version` в `index.json`** при каждом изменении — иначе отдаётся кэш.

Ограничение: каталог переносит только навык; слэш-команды так не раздаются — их копируют вариантом 1/2 или держат в проекте.

## Вариант 4. Архив (мессенджер, сетевой диск)

Рядом лежит `api-change-watch-share.zip`. Получатель распаковывает и запускает `install.ps1` (или просто копирует `api-change-watch\` в `%USERPROFILE%\.config\opencode\skills\`, а `commands\*.md` — в `...\commands\`).

## Что важно знать получателю

- **Windows + PowerShell 5.1** — основной сценарий (скрипт выгрузки xlsx). На macOS/Linux навык работает, но книгу придётся выгружать иначе: xlsx — это zip, `unzip file.xlsx -d /tmp/xl` даёт `xl/sharedStrings.xml` и `xl/worksheets/*.xml`; гиперссылки — в `xl/worksheets/_rels/*.rels`. Либо просто открыть книгу и прочитать листы глазами — регламент от этого не меняется.
- **`sources.md` — снимок на 09.12.2026.** Реестр источников каждый раз строится заново из листа NewsChannels; baseline нужен только для быстрого диффа. Перед раздачей широкой аудитории baseline можно вычистить — на работу навыка это не влияет.
- **Файл книги не входит в комплект** — он у каждого свой, актуальный.
- **Данные не уходят наружу:** в навыке только URL публичной документации и процедура, никаких токенов, логинов и выгрузок из книги.
- **Права:** если в конфигурации включены ограничения, нужен `allow` на действие `skill` для `api-change-watch` (по умолчанию навыки доступны).

## Обновление навыка у получателей

| Способ раздачи | Как обновить |
|---|---|
| Копия папки | Перезапустить `install.ps1 -Force` |
| Проект + git | `git pull` |
| HTTP-каталог | Поднять `version` в `index.json` и перевыложить |
| Архив | Раздать новый zip |

`install.ps1` без `-Force` не перезаписывает существующий навык — специально, чтобы не затереть локальные правки.
