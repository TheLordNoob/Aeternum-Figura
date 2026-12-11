-- ┌─────────────────────────────────────────────────────────────────┐
-- │  AETERNUM SHOW TYPING INDICATOR                                 │
-- │  by LordNoob / Aeternum_Chris                                   │
-- └─────────────────────────────────────────────────────────────────┘

local Typing = {}

-- =====================================================================
-- KONFIGURATION 
-- !!!von außen überschreibbar, siehe script.lua !!!
-- !!! nicht defaults anpassen, für wartbarkeit der API !!!
-- =====================================================================

Typing.config = {
    useAlternativeName = false,
    alternativeName    = "",
    typingColor        = "§6",
    nameColor          = "§f",
    tablistString      = "...",
    nameplateString    = "tippt ...",
    nameplateReplace   = true,
    maxCooldown        = 50,
}

-- =====================================================================
-- INTERN
-- =====================================================================

local cooldown       = 0
local lastTypedTime  = 0
local displayName    = nil
local isInitialized  = false

local function getRealPlayerName()
    local ok, pname = pcall(function() return player:getName() end)
    if ok and pname and pname ~= "" and pname ~= "default" then
        return pname
    end

    local ok2, aname = pcall(function() return avatar:getName() end)
    if ok2 and aname and aname ~= "" and aname ~= "default" then
        return aname
    end

    return nil
end

local function updateDisplayName()
    if Typing.config.useAlternativeName and Typing.config.alternativeName and Typing.config.alternativeName ~= "" then
        displayName = Typing.config.alternativeName
    else
        displayName = getRealPlayerName()
    end
    isInitialized = true
end

local function updateNameplates(isTyping)
    if not displayName then
        updateDisplayName()
        if not displayName then
            return  -- Noch kein gültiger Name verfügbar
        end
    end

    local fullName = Typing.config.nameColor .. displayName

    -- Tabliste
    if isTyping then
        nameplate.LIST:setText(fullName .. Typing.config.typingColor .. Typing.config.tablistString)
    else
        nameplate.LIST:setText(fullName)
    end

    -- Nameplate über dem Kopf
    if isTyping then
        if Typing.config.nameplateReplace then
            nameplate.ENTITY:setText(Typing.config.typingColor .. Typing.config.nameplateString)
        else
            nameplate.ENTITY:setText(fullName .. " " .. Typing.config.typingColor .. Typing.config.nameplateString)
        end
    else
        nameplate.ENTITY:setText(fullName)
    end
end

-- Pings
function pings.TypingIsTyping()
    updateNameplates(true)
end

function pings.TypingEndsTyping()
    updateNameplates(false)
end

-- =====================================================================
-- ÖFFENTLICHE API
-- =====================================================================

function Typing.enable()
    updateDisplayName()
    updateNameplates(false)
end

function Typing.disable()
    updateNameplates(false)
end

function Typing.setUseAlternative(state)
    Typing.config.useAlternativeName = state == true
    updateDisplayName()           -- WICHTIG: Neu berechnen
    updateNameplates(false)
end

function Typing.setAlternativeName(name)
    Typing.config.alternativeName = name or ""
    if Typing.config.useAlternativeName then
        displayName = Typing.config.alternativeName
    end
    updateNameplates(false)
end

-- =====================================================================
-- EVENTS
-- =====================================================================

function events.ENTITY_INIT()
    updateDisplayName()
    updateNameplates(false)
end

function events.CHAR_TYPED(char)
    local screen = host:getScreen()
    if not screen then return end
    if not (screen:find("ChatScreen") or screen:find("chat", 1, true) or screen:find("class_408")) then
        return
    end

    local now = client:getSystemTime()
    if now - lastTypedTime > 100 then
        pings.TypingIsTyping()
        cooldown = Typing.config.maxCooldown
    end
    lastTypedTime = now
end

function events.TICK()
    -- Fallback Polling
    if not displayName then
        updateDisplayName()
        if displayName then
            updateNameplates(false)
        end
    end

    if cooldown <= 0 then return end
    cooldown = cooldown - 1
    if cooldown == 1 then
        pings.TypingEndsTyping()
    end
end

-- Initialisierung
Typing.enable()
return Typing