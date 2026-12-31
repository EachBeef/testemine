local dfpwm = require("cc.audio.dfpwm")
local speaker = peripheral.find("speaker")
local decoder = dfpwm.make_decoder()

local function playUrl(url)
  local req, err = http.get({ url = url, binary = true })
  if not req then print("Erro HTTP:", err) return end
  print("Tocando:", url)
  while true do
    local chunk = req.read(16 * 1024)
    if not chunk then break end
    local buf = decoder(chunk)
    while not speaker.playAudio(buf) do
      os.pullEvent("speaker_audio_empty")
    end
  end
  req.close()
end

-- Exemplo de loop ouvindo Rednet de outro PC (se colocar Modem sem fio nos dois)
rednet.open("back") -- ajuste o lado do modem
while true do
  local senderId, msg = rednet.receive()
  if type(msg) == "string" and msg:match("^https?://") then
    playUrl(msg)
  end
end
