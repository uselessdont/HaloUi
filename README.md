# HaloUi
Ui libary for roblox actually
# No decription cuz I`m too lazy yk

## Плавающая капля

`HaloUi.lua` автоматически создаёт каплю и таблицу игроков при загрузке на
клиенте. Созданный виджет доступен через `HaloUi.Instance`:

```lua
local HaloUi = require(path.to.HaloUi)
local pill = HaloUi.Instance

-- Добавьте свои GuiObject в pill.Content.
pill:Toggle()
```

## Ассеты

| Название | Roblox asset ID |
|---|---|
| wing / open | `124007954727471` |
| leaderboard | `131565822914884` |
| dashboard | `88657675485987` |
| credits | `93778134287293` |
| visuals | `84468681792706` |
| settings | `123754837094536` |
| misc | `76147248438597` |
| search | `88919398735570` |
| close | `73748957256621` |

Все ассеты доступны через `HaloUi.Assets`. Иконка Credits использует
увеличенный размер `HaloUi.IconSizes.credits = 30`.

По умолчанию капля раскрывается при наведении мыши и переключается нажатием на
сенсорных устройствах. Модуль нужно загружать на клиенте.

Реализация капли основана на FOKI-BEST-UI; уведомление об авторских правах и
текст лицензии MIT сохранены в `HaloUi.lua`.
