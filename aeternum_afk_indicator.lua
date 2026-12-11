-- ┌─────────────────────────────────────────────────────────────────┐
-- │  AETERNUM AFK INDICATOR                                         │
-- │  by LordNoob / Aeternum_Chris                                   │
-- └─────────────────────────────────────────────────────────────────┘

local AFK = {}

-- =====================================================================
-- KONFIGURATION
-- !!!von außen überschreibbar, siehe script.lua !!!
-- !!! nicht defaults anpassen, für wartbarkeit der API !!!
-- =====================================================================

AFK.config = {
    afkTimeout  = 600,          -- Sekunden ohne Aktivität bis AFK
    afkSuffix   = " [AFK]",     -- Text, der angehängt wird
    afkColor    = "#4bcbaf",  -- Farbe des AFK-Textes (Hex)
}

-- =====================================================================
-- INTERNE VARIABLEN
-- =====================================================================

local enabled          = true
local isAfk            = false
local lastActivityTime = 0
local originalNameText = nil

local lastPos   = vec(0, 0, 0)
local lastYaw   = 0
local lastPitch = 0

-- =====================================================================
-- ÖFFENTLICHE API
-- =====================================================================

function AFK.enable()
    enabled = true
end

function AFK.disable()
    enabled = false
    AFK.reset()
end

function AFK.setTimeout(seconds)
    AFK.config.afkTimeout = math.max(10, seconds or 600)
end

function AFK.setColor(hex)
    if type(hex) ~= "string" then return end
    if not hex:match("^#") then hex = "#" .. hex end
    AFK.config.afkColor = hex
end

function AFK.setAfk(state)
    if state then
        lastActivityTime = (world.getTime() / 20) - AFK.config.afkTimeout - 10
    else
        AFK._updateActivity()
    end
end

function AFK.reset()
    if isAfk then
        isAfk = false
        if originalNameText then
            nameplate.ENTITY:setText(originalNameText)
        else
            nameplate.ENTITY:setText()
        end
    end
end

-- =====================================================================
-- INTERNE FUNKTIONEN
-- =====================================================================

function AFK._updateActivity()
    lastActivityTime = world.getTime() / 20
    AFK.reset()
end

-- =====================================================================
-- TICK-LOGIK
-- =====================================================================

function AFK.tick()
    if not enabled then return end

    local now     = world.getTime() / 20
    local pos     = player:getPos()
    local rot     = player:getRot()

    local moved   = (pos - lastPos):length() > 0.02
    local rotated = math.abs(rot.y - lastYaw) > 1 or math.abs(rot.x - lastPitch) > 1

    if moved or rotated then
        AFK._updateActivity()
    end

    lastPos   = pos
    lastYaw   = rot.y
    lastPitch = rot.x

    if (now - lastActivityTime) >= AFK.config.afkTimeout and not isAfk then
        isAfk = true
        originalNameText = nameplate.ENTITY:getText() or player:getName()

        local jsonText = toJson({
            { text = originalNameText,       color = AFK.config.afkColor },
            { text = AFK.config.afkSuffix,   color = AFK.config.afkColor }
        })

        nameplate.ENTITY:setText(jsonText)
    end
end

-- =====================================================================
-- EVENTS
-- =====================================================================

function events.chat_send_message(msg)
    AFK._updateActivity()   -- Reset bei gesendeter Nachricht
    return msg
end

function events.CHAR_TYPED(char)
    -- Reset AFK-Timer während man tippt (verhindert AFK während Chat)
    local screen = host:getScreen()
    if screen and (screen:find("ChatScreen") or screen:find("chat", 1, true) or screen:find("class_408")) then
        AFK._updateActivity()
    end
end

function events.key_press(key, action, modifiers)
    if key == 69 and action == 1 then   -- Taste T (Chat öffnen)
        AFK._updateActivity()
    end
end

-- =====================================================================
-- INITIALISIERUNG
-- =====================================================================

lastActivityTime = world.getTime() / 20

return AFK