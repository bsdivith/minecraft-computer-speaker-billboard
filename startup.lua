local dfpwm = require("cc.audio.dfpwm")
local speakers = { peripheral.find("speaker") }
local url = "https://githubusercontent.com"

if #speakers == 0 then
    error("No speakers attached!")
end

while true do
    local response, err = http.get(url, nil, true)
    if not response then
        error("Failed to connect: " .. tostring(err))
    end

    local decoder = dfpwm.make_decoder()
    while true do
        local chunk = response.read(16 * 1024)
        if not chunk then break end

        local buffer = decoder(chunk)
        for _, speaker in ipairs(speakers) do
            while not speaker.playAudio(buffer) do
                os.pullEvent("speaker_audio_empty")
            end
        end
    end

    response.close()
end
