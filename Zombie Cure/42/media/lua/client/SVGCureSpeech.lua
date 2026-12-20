local function onCureSpeech(module, command, args)
    if module ~= "ZombieCure" or command ~= "Speech" or not args then return end
    local speaker = getPlayerByOnlineID(args.speaker)
    if not speaker then return end
    local text = getTextOrNull(args.key)
    if text then speaker:addLineChatElement(text, 0.55, 0.85, 0.55) end
end

Events.OnServerCommand.Add(onCureSpeech)
