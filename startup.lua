local mon = peripheral.find("monitor")
if not mon then
    error("No monitor found! Attach an Advanced Monitor first.")
end

local speaker = peripheral.find("speaker") -- Optional: attach a Speaker for subtle chimes

-- Adjust scale (try 0.5, 1, or 1.5 depending on monitor size)
mon.setTextScale(1.5)

local taglines = {
    "Prime Plots & Luxury Bases Available!",
    "24/7 Power, High-Speed Transit & Trade",
    "Join The Fastest-Growing Hub in ATM10!",
    "Visit City Hall Today to Claim Your Spot"
}

local ticker = "   *** WELCOME TO THE GREAT DBS CITY - THE ULTIMATE HUB FOR BUILDERS, TRADERS & EXPLORERS! ***   "
local tickerLen = #ticker
local paddedTicker = ticker .. ticker

local tickerPos = 1
local taglineIndex = 1
local frame = 0

local function centerText(y, text, textColor, bgColor)
    local w, _ = mon.getSize()
    local display = text
    if #display > w then
        display = string.sub(display, 1, w)
    end
    local x = math.max(1, math.floor((w - #display) / 2) + 1)
    mon.setCursorPos(x, y)
    mon.setTextColor(textColor)
    mon.setBackgroundColor(bgColor or colors.black)
    mon.write(display)
end

local function drawBanners(borderColor)
    local w, h = mon.getSize()
    mon.setBackgroundColor(borderColor)
    mon.setCursorPos(1, 1)
    mon.write(string.rep(" ", w))
    mon.setCursorPos(1, h)
    mon.write(string.rep(" ", w))
end

local function playChime()
    if speaker and speaker.playNote then
        pcall(function()
            speaker.playNote("chime", 0.4, 12)
        end)
    end
end

while true do
    local w, h = mon.getSize()

    -- Fill background cleanly without a full-screen flash where possible
    mon.setBackgroundColor(colors.black)
    mon.setTextColor(colors.white)
    for y = 2, h - 1 do
        mon.setCursorPos(1, y)
        mon.write(string.rep(" ", w))
    end

    -- Alternate border color every 10 frames for a neon billboard effect
    local borderColor = (math.floor(frame / 10) % 2 == 0) and colors.orange or colors.yellow
    drawBanners(borderColor)

    local midY = math.floor(h / 2)
    if h >= 7 then
        centerText(midY - 2, "-- NOW OPEN TO ALL CITIZENS --", colors.lightBlue)
    end

    centerText(midY, "THE GREAT DBS CITY", colors.yellow)

    if h >= 6 then
        centerText(midY + 2, taglines[taglineIndex], colors.lime)
    end

    if h >= 4 then
        local scrollRow = h - 1
        mon.setCursorPos(1, scrollRow)
        mon.setBackgroundColor(colors.blue)
        mon.setTextColor(colors.white)

        local slice = string.sub(paddedTicker, tickerPos, tickerPos + w - 1)
        if #slice < w then
            slice = slice .. string.rep(" ", w - #slice)
        end
        mon.write(slice)
    end

    -- Advance scrolling ticker
    tickerPos = tickerPos + 1
    if tickerPos > tickerLen then
        tickerPos = 1
    end

    -- Switch marketing tagline every 30 frames (~4.5 seconds)
    frame = frame + 1
    if frame % 30 == 0 then
        taglineIndex = (taglineIndex % #taglines) + 1
        playChime()
    end

    sleep(0.15)
end
