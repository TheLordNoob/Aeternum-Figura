-- ┌─────────────────────────────────────────────────────────────────┐
-- │  MINIMALES BEISPIEL: Integration von Aeternum Scripts           │
-- │  Für dein script.lua, einfach kopieren und nutzen               │
-- │  by LordNoob / Aeternum_Chris                                   │
-- │  by Waldmaus                                                    │
-- └─────────────────────────────────────────────────────────────────┘

-- =====================================================================
-- 1. AFK INDICATOR
-- =====================================================================

-- Modul laden
local afk = require("aeternum_afk_indicator")

-- ===> Optional: Konfiguration anpassen (Einfach auskommentieren und anpassen, niemals das API Script anpassen!)    <=== WICHTIG!
-- afk.config.afkTimeout = 600               -- z.B. 5 Minuten statt 10
-- afk.config.afkSuffix  = " [AFK]"          -- Text hinter dem Namen
-- afk.config.afkColor   = "#4bcbaf"       -- Farbe

-- =====================================================================
-- 2. TYPING INDICATOR
-- =====================================================================

-- ===> Modul laden <===
local typing = require("aeternum_show_typing")

-- ===> Optional: Config (Einfach auskommentieren und anpassen, niemals das API Script anpassen!)    <=== WICHTIG!
-- typing.config.useAlternativeName = true             -- true = alternativeName verwenden, false = echter Minecraft Name
-- typing.config.nameColor          = "§f"             -- Farbe des Namens (Minecraft Color Codes https://minecraft.tools/en/color-code.php)
-- typing.config.alternativeName    = "Wache Hagen"    -- Alternative Name (nur relevant, wenn useAlternativeName = true)
-- typing.config.nameplateReplace   = true             -- true = Ersetzt den Namen beim Tippen, false = Fügt den Tippen Text nur hinzu
-- typing.config.typingColor        = "§6"             -- Farbe des "tippt ..." Textes (Minecraft Color Codes https://minecraft.tools/en/color-code.php)
-- typing.config.nameplateString    = "köpft ..."      -- Text, der in der Nameplate angezeigt wird, wenn getippt wird

-- =====================================================================
-- 3. tick Event (essentiell für die Aktualisierung der Module)
-- =====================================================================

function events.tick()
    -- ===> AFK Indicator updaten (muss in jedem Tick aufgerufen werden) <===
    afk.tick()
end

-- =====================================================================
-- 4. Action Wheel Setup (optional)
-- INFO:
-- in bestehenden Scripten könneen die Namen eurer Action Wheel Pages abweichen, daher bitte anpassen!
-- =====================================================================

-- ===> Action Wheel Setup <===
-- local mainPage = action_wheel:newPage()
-- action_wheel:setPage(mainPage)

-- ===> AFK Button <===
-- function pings.setAFK()
--     if not player:isLoaded() then return end
--     afk.setAfk(true)
-- end

-- mainPage:newAction()
--  :title("AFK aktivieren")
--  :item("minecraft:clock")
--  :onLeftClick(pings.setAFK)