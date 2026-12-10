# Источники: реестр, доступы, baseline

> Реестр строить **по файлу** при каждом запуске (NewsChannels меняется). Ниже — состав на 09.12.2026, использовать как сверку и как стартовую точку.
> Baseline в конце — чтобы за пару запросов понять, что нового.

## Базовый реестр на 09.12.2026

| Сервис | URL | Тип |
|---|---|---|
| Ozon | https://docs.ozon.ru/api/seller/?__rr=1#tag/News | web (SPA) |
| Ozon | https://t.me/s/OzonSellerAPI | Telegram |
| Ozon | https://docs.ozon.ru/api/seller/ | web (SPA) |
| Wildberries | https://seller.wildberries.ru/news-v2/news-list?types=8 | web (авторизация) |
| Wildberries | https://t.me/s/wb_api_notifications | Telegram |
| Wildberries | https://chat.wb.ru/all/019e9619-ce9e-7d5e-b08d-cc5db2297a93 | web |
| Wildberries | https://dev.wildberries.ru/release-notes | web (открывается в браузере) |
| Wildberries | https://dev.wildberries.ru/ | web (открывается в браузере) |
| Яндекс Маркет | https://yandex.ru/dev/market/partner-api/doc/ru/changelog/all | web (есть `.md`) |
| Яндекс Маркет | https://t.me/s/yandex_market_api | Telegram |
| Яндекс Маркет | https://yandex.ru/dev/market/partner-api/doc/ru/ | web (лендинг без журнала) |
| Мегамаркет | https://openapi.megamarket.ru/ (гиперссылка вне таблицы) | web |
| CDEK | https://api-cdek.yonote.ru/share/api-cdek | web (SPA) |
| CDEK | https://apidoc.cdek.ru/ | web (SPA) |
| ГИС МТ | https://docs.crpt.ru/gismt/Exchange/?search=планы%20изменения | web |
| ГИС МТ | https://docs.crpt.ru/gismt/True_API/ | web |
| ГИС МТ | https://registry.intuot.crpt.ru/byteam/Main?scene=eller.kbase.main | web (авторизация) |

Дополнительно к проверке плановых — те же True API доки: страница версий (`v.NNN.0 от ДД.ММ.ГГГГ`) и changelog в `docs.crpt.ru/gismt/Exchange/`.

## Доступ: что работает и чем компенсировать (факт 09.12.2026)

| Сервис | URL | Фактический результат | Статус | Чем компенсировано |
|---|---|---|---|---|
| Ozon | https://docs.ozon.ru/api/seller/?__rr=1#tag/News | Открывается в браузере; `snapshot` может таймаутить; извлекать через `browser.eval` по `document.body.innerText` | открыт, контент не извлечён | `t.me/s/OzonSellerAPI` (Telegram) |
| Ozon | https://t.me/s/OzonSellerAPI | Прочитан через `webfetch` (веб-версия Telegram) | прочитан | — |
| Ozon | https://docs.ozon.ru/api/seller/ | То же, что `#tag/News` (один документ) | открыт, контент не извлечён | `t.me/s/OzonSellerAPI` |
| Wildberries | https://seller.wildberries.ru/news-v2/news-list?types=8 | Требуется авторизация | не открыт: требуется авторизация | `t.me/s/wb_api_notifications` |
| Wildberries | https://t.me/s/wb_api_notifications | Прочитан через `webfetch` (веб-версия Telegram) | прочитан | — |
| Wildberries | https://chat.wb.ru/all/019e9619-ce9e-7d5e-b08d-cc5db2297a93 | Редирект на лендинг приложения | не открыт: редирект | `t.me/s/wb_api_notifications` |
| Wildberries | https://dev.wildberries.ru/release-notes | Открывается в браузере (бот-защита не подтверждена) | прочитан | — |
| Wildberries | https://dev.wildberries.ru/ | Открывается в браузере | прочитан | — |
| Яндекс Маркет | https://yandex.ru/dev/market/partner-api/doc/ru/changelog/all | Прочитан, есть `.md` | прочитан | — |
| Яндекс Маркет | https://t.me/s/yandex_market_api | Прочитан через `webfetch` (веб-версия Telegram) | прочитан | — |
| Яндекс Маркет | https://yandex.ru/dev/market/partner-api/doc/ru/ | Открывается, но это лендинг без журнала изменений | прочитан, журнала изменений нет | `changelog/all` |
| Мегамаркет | https://openapi.megamarket.ru/ | Прочитан, журнала изменений нет | прочитан, журнала изменений нет | — |
| CDEK | https://api-cdek.yonote.ru/share/api-cdek | SPA, контент не извлёкся | открыт, контент не извлечён | `apidoc.cdek.ru` (для changelog, не для планов) |
| CDEK | https://apidoc.cdek.ru/ | Открывается, раздел «История изменений» | прочитан | — |
| ГИС МТ | https://docs.crpt.ru/gismt/Exchange/?search=планы%20изменения | Прочитан | прочитан | — |
| ГИС МТ | https://docs.crpt.ru/gismt/True_API/ | Прочитан (>5 МБ, только браузер) | прочитан | — |
| ГИС МТ | https://registry.intuot.crpt.ru/byteam/Main?scene=eller.kbase.main | Требуется авторизация | не открыт: требуется авторизация | `docs.crpt.ru/gismt/True_API/` |

**Правило:** «открыт» (загрузилась вкладка, HTTP 200) ≠ «прочитан» (извлечён и проверен содержательный текст).
**Компенсация по типу контента:** планы CDEК (`api-cdek.yonote.ru`) нельзя компенсировать обычным changelog’ом (`apidoc.cdek.ru`) — в блоке Д указать, что A2 по CDEК может быть неполной.

## Повторные попытки через встроенный браузер

Относится к web-страницам (SPA/JS). Telegram в этот раздел не входит — он читается через `webfetch`.

Если страница не открывается обычным способом (`webfetch`):
1. Открыть её через встроенный браузер OpenCode (`browser.tabs.open` → дождаться `loading=false` / целевого текста через `browser.wait_for`, до 60 с → `browser.snapshot` → `browser.eval`).
2. Если `snapshot` ушёл в таймаут — сразу пробовать `browser.eval` по `document.body.innerText` на той же вкладке.
3. Если контент не извлёкся — подождать 30 секунд и повторить попытку (второй запуск браузера).
4. Если и во второй раз не получилось — ещё раз подождать 30 секунд и сделать третью и последнюю попытку.
5. Если после трёх попыток контент всё не извлёкся — зафиксировать URL в блоке Д со статусом `открыт, контент не извлечён` или `не открыт: <причина>`, причиной и компенсацией.
6. Все открытые вкладки закрыть через `browser.tabs.close`.

Титры/подсказки: у Яндекс-доков Diplodoc отдаёт markdown по суффиксу `.md` (`.../changelog/all.md`) — быстрее и чище, чем HTML.

## Приёмы извлечения

**Telegram — только `webfetch`, браузер не нужен:**
1. Лента: `webfetch` с `format: "text"` по `https://t.me/s/<канал>` — читается текст постов.
2. Точные даты: `webfetch` с `format: "html"`. На каждый пост есть `data-post="<канал>/<id>"`, дата — в `<time datetime="YYYY-MM-DDTHH:MM:SS+00:00">`, текст — в `.tgme_widget_message_text`. Брать дату из `datetime`, а не из «20 октября» в тексте.
3. Пагинация в прошлое: `?before=<id>` (ссылка `rel="prev"`), если в окне нужны более старые посты.
4. Пост без текста («Please open Telegram to view this post»): открыть `https://t.me/<канал>/<id>?embed=1` через `webfetch` с `format: "html"` — там полный текст и `<time datetime=...>` (обычный URL поста отдаёт только виджет). Если и там пусто — статус `открыт, контент не извлечён` (в браузер не отправлять).
5. Если `webfetch` вернул ошибку/пусто — повторить `webfetch` (text, затем html); только после этого — общий резервный порядок из раздела «Повторные попытки».

**Страница с версиями (ГИС МТ)**: искать `v.(\d+)\.0\s+от\s+(\d{2})\.(\d{2})\.(\d{4})`, брать блок до следующей версии, фильтровать по `auth`, `cises`, `токен`, `JWT`, `simpleSignIn`.

**CDEK**: искать в тексте «Фактическая дата», «плановая дата», «Наши планы», затем пути `/v2/orders`, `/v2/print/orders`.

**Отбор по методам**: список методов брать только из дампа листа «Методы»; сравнение — нормализованный путь (без глагола, домена, `%7b/%7d`), посимвольно.

## Baseline последней проверки (09.12.2026, ДАТА_СТАРТА 07.12.2026)

Ориентир для быстрого диффа, **перепроверять**:

- Яндекс changelog: последняя запись 02.12.2026 → вне окна.
- Яндекс Telegram: 02.12.2026 — устаревание offer-prices/updates, offer stamps; 08.12.2026 — `offer-mappings/update` (лимит URL 512). Методов листа не касается.
- Ozon Telegram: 12.11, 17.11, 03.12, 07.12.2026 — отключения `/v1/product/certificate/products/list`, `/v1/finance/realization/posting`, `/v2/analytics/stock_on_warehouses`, поле `total`→`total_items`. Методов листа не касается.
- WB Telegram: 21.12.2026 — отключение `firstName/secondName/patronymic` в `/api/v1/users`. Не метод листа.
- ГИС МТ: True API v.768.0, Exchange v.649.0 (08.12.2026). Плановое: JWT-токен поддерживается «до конца 2026 года» → UUID; «ЭДО Лайт» ноябрь–декабрь 2026; маркировка остатков игрушек с 01.03.2027.
- Мегамаркет: журнала изменений нет.
- Не прочитано: Ozon docs, WB seller/dev/chat, CDEK оба, registry.intuot.
