local dfpwm = require("cc.audio.dfpwm")
local speakers = { peripheral.find("speaker") }
local url = "https://github.com/bsdivith/minecraft-computer-speaker-billboard/raw/refs/heads/main/09)%20Highway%20to%20Hell.dfpwm"

if #speakers == 0 then
    error("No speakers attached!")
end

while true do
    local response, err = http.get(url, nil, true)
    if not response then
        print("Connection failed: " .. tostring(err) .. " - retrying in 5s...")
        sleep(5)
    else
        local decoder = dfpwm.make_decoder()
        while true do
            local chunk = response.read(16 * 1024)
            if not chunk then break end

            local buffer = decoder(chunk)
            local tasks = {}
            for i, speaker in ipairs(speakers) do
                tasks[i] = function()
                    while not speaker.playAudio(buffer) do
                        os.pullEvent("speaker_audio_empty")
                    end
                end
            end
            parallel.waitForAll(table.unpack(tasks))
        end
        response.close()
    end
end
