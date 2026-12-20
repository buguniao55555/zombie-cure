-- Thanks for use this mod. 
-- Zombie Cure Medical cocktail By Buguniao & Eazybot
-- Original mod by Erdato
-- Also thanks to Nolan Ritchie. i took some lines from one of his code.

local random_instance = newrandom()

-- function onItemUse()
--     local player = getPlayer()
--     local stats = player:getStats()
--     local nutrition = player:getNutrition()
--     local bodyDamage = player:getBodyDamage()
--     local drunk = stats:get(CharacterStat.INTOXICATION)
--     local endurance = stats:get(CharacterStat.ENDURANCE)
--     local panic = stats:get(CharacterStat.PANIC)
--     local weight = nutrition:getWeight()


-- 	player:getInventory():Remove("ZombieCureAntidote")

--     if drunk < 20 then
--         -- Handle weight-based logic
--         if weight >= 100 then
--             player:Say(getText("IGUI_ZombieCure_Say_NeedSurvive"))
--             nutrition:setWeight(weight - 19) -- 19kg weight loss.
--         elseif weight >= 80 then
--             player:Say(getText("IGUI_ZombieCure_Say_BodyWeakReally"))
--             nutrition:setWeight(weight - 17) -- 17kg weight loss.
--         elseif weight >= 70 then
--             player:Say(getText("IGUI_ZombieCure_Say_BodyWeak"))
--             nutrition:setWeight(weight - 15) -- 15kg weight loss.
--         elseif weight >= 60 then
--             player:Say(getText("IGUI_ZombieCure_Say_BodyWeakDots"))
--             nutrition:setWeight(weight - 14) -- 14kg weight loss.
--         elseif weight >= 40 then
--             player:Say(getText("IGUI_ZombieCure_Say_BodyResists"))
--             nutrition:setWeight(weight - 13) -- 13kg weight loss.
--         else
--             player:Say(getText("IGUI_ZombieCure_Say_CantBreathe"))
--             player:setHealth(0)
--             return -- Exit function as player is dead
--         end

--         -- Apply common effects for survivors (weight >= 40)
--         bodyDamage:RestoreToFullHealth() 
--         stats:add(CharacterStat.INTOXICATION, 100);
--         stats:set(CharacterStat.ENDURANCE, endurance - 0.55) -- Lungs

-- 		-- 哮喘情况下触发流血效果
-- 		-- In case of Asthmatic trait, trigger bleeding effect
--         if player:getCharacterTraits():get(CharacterTrait.ASTHMATIC) and random_instance:random(0, 99) <= 33 then
--             bodyDamage:ReduceGeneralHealth(80) -- Take damage
--             player:Say(getText("IGUI_ZombieCure_Say_BloodNose"))
--             stats:set(CharacterStat.ENDURANCE, endurance - 0.25)
--         end

-- 		local hasBraveTrait = player:getCharacterTraits():get(CharacterTrait.DESENSITIZED) or player:getCharacterTraits():get(CharacterTrait.BRAVE)
--         if hasBraveTrait then
-- 			stats:set(CharacterStat.PANIC, panic + 120.0) -- Panic
-- 			stats:set(CharacterStat.BOREDOM, -25)
--         end

--         if not player:getCharacterTraits():get(CharacterTrait.IRON_GUT) then 
--             stats:set(CharacterStat.HUNGER, 50)
--             player:Say(getText("IGUI_ZombieCure_Say_StomachHurts"))
--         end

--     -- 在醉酒状态下服药产生的严重后果，33% 概率死亡、33% 概率疼痛、33% 概率耳聋
--     -- In case of high drunkenness when taking medicine, 33% chance of death, 33% chance of pain, 33% chance of deafness
--     elseif drunk >= 20 then
--         getPlayer():getStats():set(CharacterStat.INTOXICATION, 0.0)
--         if random_instance:random(100) <= 33 then
--             player:Say(getText("IGUI_ZombieCure_Say_AlcoholBad"))
--             player:setHealth(0)
--         elseif random_instance:random(67) <= 33 then
--             player:Say(getText("IGUI_ZombieCure_Say_PainAgony"))
--         elseif random_instance:random(34) <= 33 then
--             player:Say(getText("IGUI_ZombieCure_Say_DeafError"))
--             if not player:getCharacterTraits():get(CharacterTrait.DEAF) then
--                 player:getCharacterTraits():set(CharacterTrait.DEAF, true)
--             end
--         else -- ALWAYS executes if previous conditions fail
--             nutrition:setWeight(weight - 1)
--             bodyDamage:RestoreToFullHealth()
--             stats:add(CharacterStat.INTOXICATION, 100)
--             stats:set(CharacterStat.ENDURANCE, endurance - 0.55)
--         end
--     end
-- end


local function cureSpeech(player, key)
    if not isServer() then
        player:Say(getText(key))
        return
    end
    local listeners = getOnlinePlayers()
    local args = { speaker = player:getOnlineID(), key = key }
    for i = 0, listeners:size() - 1 do
        local other = listeners:get(i)
        local dx, dy = other:getX() - player:getX(), other:getY() - player:getY()
        if dx * dx + dy * dy <= 900 then
            sendServerCommand(other, "ZombieCure", "Speech", args)
        end
    end
end

local Commands = {}

function Commands.UseAntidote(player, args)
    -- 1) Validate player actually has the antidote
    local inv = player:getInventory()
    local item = inv:FindAndReturn("ZombieCure.ZombieCureAntidote")
    if not item then return end  -- anti-cheat: client lied or desynced

    -- 2) Remove item on SERVER and sync removal to client
    inv:Remove(item)
    sendRemoveItemFromContainer(inv, item) 

    -- 3) Apply your existing effects HERE (server-side)
    local stats = player:getStats()
    local nutrition = player:getNutrition()
    local bodyDamage = player:getBodyDamage()

    local drunk = stats:get(CharacterStat.INTOXICATION)
    local endurance = stats:get(CharacterStat.ENDURANCE)
    local panic = stats:get(CharacterStat.PANIC)
    local weight = nutrition:getWeight()



	-- player:getInventory():Remove("ZombieCureAntidote")

    if drunk < 20 then
        -- Handle weight-based logic
        if weight >= 100 then
            cureSpeech(player, "IGUI_ZombieCure_Say_NeedSurvive")
            nutrition:setWeight(weight - 19) -- 19kg weight loss.
        elseif weight >= 80 then
            cureSpeech(player, "IGUI_ZombieCure_Say_BodyWeakReally")
            nutrition:setWeight(weight - 17) -- 17kg weight loss.
        elseif weight >= 70 then
            cureSpeech(player, "IGUI_ZombieCure_Say_BodyWeak")
            nutrition:setWeight(weight - 15) -- 15kg weight loss.
        elseif weight >= 60 then
            cureSpeech(player, "IGUI_ZombieCure_Say_BodyWeakDots")
            nutrition:setWeight(weight - 14) -- 14kg weight loss.
        elseif weight >= 40 then
            cureSpeech(player, "IGUI_ZombieCure_Say_BodyResists")
            nutrition:setWeight(weight - 13) -- 13kg weight loss.
        else
            cureSpeech(player, "IGUI_ZombieCure_Say_CantBreathe")
            player:setHealth(0)
            return -- Exit function as player is dead
        end

        -- Apply common effects for survivors (weight >= 40)
        bodyDamage:RestoreToFullHealth() 
        stats:add(CharacterStat.INTOXICATION, 100);
        stats:set(CharacterStat.ENDURANCE, endurance - 0.55) -- Lungs

		-- 哮喘情况下触发流血效果
		-- In case of Asthmatic trait, trigger bleeding effect
        if player:getCharacterTraits():get(CharacterTrait.ASTHMATIC) and random_instance:random(0, 99) <= 33 then
            bodyDamage:ReduceGeneralHealth(80) -- Take damage
            cureSpeech(player, "IGUI_ZombieCure_Say_BloodNose")
            stats:set(CharacterStat.ENDURANCE, endurance - 0.25)
        end

		local hasBraveTrait = player:getCharacterTraits():get(CharacterTrait.DESENSITIZED) or player:getCharacterTraits():get(CharacterTrait.BRAVE)
        if hasBraveTrait then
			stats:set(CharacterStat.PANIC, panic + 120.0) -- Panic
			stats:set(CharacterStat.BOREDOM, -25)
        end

        if not player:getCharacterTraits():get(CharacterTrait.IRON_GUT) then 
            stats:set(CharacterStat.HUNGER, 50)
            cureSpeech(player, "IGUI_ZombieCure_Say_StomachHurts")
        end

    -- 在醉酒状态下服药产生的严重后果，33% 概率死亡、33% 概率疼痛、33% 概率耳聋
    -- In case of high drunkenness when taking medicine, 33% chance of death, 33% chance of pain, 33% chance of deafness
    elseif drunk >= 20 then
        player:getStats():set(CharacterStat.INTOXICATION, 0.0)
        if random_instance:random(100) <= 33 then
            cureSpeech(player, "IGUI_ZombieCure_Say_AlcoholBad")
            player:setHealth(0)
        elseif random_instance:random(67) <= 33 then
            cureSpeech(player, "IGUI_ZombieCure_Say_PainAgony")
        elseif random_instance:random(34) <= 33 then
            cureSpeech(player, "IGUI_ZombieCure_Say_DeafError")
            if not player:getCharacterTraits():get(CharacterTrait.DEAF) then
                player:getCharacterTraits():set(CharacterTrait.DEAF, true)
            end
        else -- ALWAYS executes if previous conditions fail
            nutrition:setWeight(weight - 1)
            bodyDamage:RestoreToFullHealth()
            stats:add(CharacterStat.INTOXICATION, 100)
            stats:set(CharacterStat.ENDURANCE, endurance - 0.55)
        end
    end
end

Events.OnClientCommand.Add(function(module, command, player, args)
    if module == "ZombieCure" and Commands[command] then
        Commands[command](player, args)
    end
end)

local function onAntidoteUse(item, player)
    sendClientCommand(player, "ZombieCure", "UseAntidote", { })
end

local function addAntidoteMenu(player, context, items)
    local item = nil
    for _, v in ipairs(items) do
        if not instanceof(v, "InventoryItem") then
            item = v.items[1]
        else
            item = v
        end
    end

    if item:getType() == "ZombieCureAntidote" then
        context:addOption(getText("ContextMenu_ZombieCure_TryCure"), item, onAntidoteUse, getPlayer())
    end
end


local dropItems = {
    "Base.Antibiotics",
    "ZombieCure.ZombieCureMed1",
    "ZombieCure.ZombieCureMed2",
    "ZombieCure.ZombieCureMed3",
    "ZombieCure.ZombieCureMed4",
    "ZombieCure.ZombieCureMed5",
}
local function onZombieDeadDropMeds(zombie)
    if isClient() then return end

    local currentThreshold = SandboxVars.ZombieCure.DropChance
    currentThreshold = math.min(currentThreshold, 1000)
    currentThreshold = math.max(currentThreshold, 0)
    local player = getPlayer()
    local dropChance = random_instance:random(0, 1000)

    if dropChance > currentThreshold then
        return
    end

    local randomIndex = random_instance:random(1, #dropItems)
    local selectedItemType = dropItems[randomIndex]
    local item = instanceItem(selectedItemType)


    local inv = zombie:getInventory()
    if inv then
        inv:AddItem(item)
    end
end

-- guard, only add this event when in SP mode or server side in MP mode
if not isClient() then
    Events.OnZombieDead.Add(onZombieDeadDropMeds);
end

Events.OnFillInventoryObjectContextMenu.Add(addAntidoteMenu);
