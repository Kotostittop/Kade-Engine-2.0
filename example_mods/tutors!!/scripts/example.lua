-- Put this file in "mods/scripts/" (global) or "mods/data/your-song/" (single song)

local defaultWinX = 0
local defaultWinY = 0

function start(song)
    -- Save starting window position
    defaultWinX = getWindowX()
    defaultWinY = getWindowY()
end

function beatHit(beat)
    -- Example: shake camera every 4 beats
    if beat % 4 == 0 then
        shakeCamera(0.01, 0.1)
        shakeHUD(0.005, 0.1)
    end
end

function update(elapsed)
    -- Available custom functions in Kade Engine UPDATE:
    -- setWindowPos(x, y)
    -- getWindowX() / getWindowY()
    -- shakeCamera(intensity, duration)
    -- shakeHUD(intensity, duration)
    -- setHealth(value) / addHealth(value) / getHealth()
    -- playSound("soundName", volume)
end
