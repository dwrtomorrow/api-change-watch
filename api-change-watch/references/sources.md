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
| Wildberries | https://chat.wb.ru/all/019e9619-ce9e-7d5e-b08d-cc5db2297a92 | web |
| Wildberries | https://dev.wildberries.ru/release-notes | web (бот-защита) |
| Wildberries | https://dev.wildberries.ru/ | web (бот-защита) |
| Яндекс Маркет | https://yandex.ru/dev/market/partner-api/doc/ru/changelog/all | web (есть `.md`) |
| Яндекс Маркет | https://t.me/s/yandex_market_api | Telegram |
| Яндекс Маркет | https://yandex.ru/dev/market/partner-api/doc/ru/ | web (есть `.md`) |
| Мегамаркет | https://openapi.megamarket.ru/ (гиперссылка вне таблицы) | web |
| CDEK | https://api-cdek.yonote.ru/share/api-cdek | web (SPA) |
| CDEK | https://apidoc.cdek.ru/ | web (SPA) |
| ГИС МТ | https://docs.crpt.ru/gismt/Exchange/?search=планы%20изменения | web |
| ГИС МТ | https://docs.crpt.ru/gismt/True_API/ | web |
| ГИС МТ | https://registry.intuot.crpt.ru/byteam/Main?scene=eller.kbase.main | web (авторизация) |

Дополнительно к проверке плановых — те же True API доки: страница версий (`v.NNN.0 от ДД.ММ.ГГГГ`) и changelog в `docs.crpt.ru/gismt/Exchange/`.

## Доступ: что работает и чем компенсировать

| Проблема | Проявление | Решение |
|---|---|---|
| `docs.ozon.ru` | webfetch «Too many redirects»; браузер отдаёт пустой `innerText` (SPA на JS) | ждать 3–5 с, повторять `eval` по `document.body.innerText`; не вышло — компенсировать `t.me/s/OzonSellerAPI`, URL оставить в блоке Д |
| `dev.wildberries.ru` | HTTP 498 / «Проверяем браузер» | 2 попытки с ожиданием 6–10 с; не помогло — Telegram WB, URL в блок Д |
| `seller.wildberries.ru` | пустой контент, авторизация | то же; в Д писать «требуется авторизация» |
| `chat.wb.ru` | редирект на лендинг приложения | сразу в блок Д |
| `api-cdek.yonote.ru` | SPA, контент не извлекается | 2 попытки, потом `apidoc.cdek.ru`; оба в Д, если пусто |
| `apidoc.cdek.ru` | заставка/«Portal of CDEK API», JS не догружается | повторить с `waitUntil: load` + 5–10 с; в Д писать «контент не извлёкся» |
| `registry.intuot.crpt.ru` | редирект на `/byteam/Login` | «требуется авторизация», компенсация — docs.crpt.ru |
| `docs.crpt.ru/gismt/True_API/` | >5 МБ для webfetch | только браузер + `eval` по тексту |
| Telegram `t.me/s/...` | таймаут сети | повторить; если сеть не пускает — в блок Д с причиной «таймаут» |

## Повторные попытки через встроенный браузер

Если страница не открывается обычным способом (`webfetch`):
1. Открыть её через встроенный браузер OpenCode (`browse.navigate` + `browse.eval` по `document.body.innerText`).
2. Если контент не извлёкся — подождать 30 секунд и повторить попытку.
3. Если и во второй раз не получилось — ещё раз подождать 30 секунд и сделать третью и последнюю попытку.
4. Если после трёх попыток контент всё не извлёкся — зафиксировать URL в блоке Д с причиной и компенсацией.

Титры/подсказки: у Яндекс-доков Diplodoc отдаёт markdown по суффиксу `.md` (`.../changelog/all.md`) — быстрее и чище, чем HTML.

## Приёмы извлечения

**Telegram** (в браузере, после `navigate`):
```js
[...document.querySelectorAll('.tgme_widget_message')].map(m => ({
  id: m.getAttribute('data-post'),
  dt: m.querySelector('.tgme_widget_message_date time')?.getAttribute('datetime'),
  txt: (m.querySelector('.tgme_widget_message_text')?.innerText || '').replace(/\s+/g,' ').slice(0,200)
}))
```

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
