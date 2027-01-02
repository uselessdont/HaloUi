# HaloUi
Ui libary for roblox actually
# No decription cuz I`m too lazy yk

## Плавающая капля

`HaloUi.lua` — клиентский ModuleScript. Он создаёт плавающую каплю с анимацией
раскрытия и пустым контейнером `Content` для вашего интерфейса:

```lua
local HaloUi = require(path.to.HaloUi)
local pill = HaloUi.new({
    -- Необязательно: PillImage = "rbxassetid://...",
    -- Необязательно: OpenIcon = "rbxassetid://...",
})

-- Добавьте свои GuiObject в pill.Content.
pill:SetExpanded(true)
pill:Toggle()
pill:Destroy()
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

## Лидерборд

```lua
pill:AddLeaderboard({
    Title = "Leaderboard",
    ScoreName = "Score",
    GetScore = function(player)
        local leaderstats = player:FindFirstChild("leaderstats")
        local score = leaderstats and leaderstats:FindFirstChild("Score")
        return score and score.Value or 0
    end,
    RefreshRate = 1,
})
```

По умолчанию капля раскрывается при наведении мыши и переключается нажатием на
сенсорных устройствах. Передайте `OpenOnHover = false`, чтобы отключить реакцию
на наведение. В `Parent` можно указать `PlayerGui` или существующий `ScreenGui`;
иначе новый `ScreenGui` будет создан в `PlayerGui` локального игрока.

Реализация капли основана на FOKI-BEST-UI; уведомление об авторских правах и
текст лицензии MIT сохранены в `HaloUi.lua`.
