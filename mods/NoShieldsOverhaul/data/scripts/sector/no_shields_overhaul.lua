package.path = package.path .. ";mods/NoShieldsOverhaul/data/scripts/lib/?.lua"

local NSO = require("no_shields_overhaul")

function initialize()
    if onServer() then
        Sector():registerCallback("onEntityCreated", "onEntityCreated")
        Sector():registerCallback("onPlayerEntered", "onPlayerEntered")
    end
end

function onEntityCreated(id)
    if not onServer() then return end

    local entity = Entity(id)
    if not entity or not entity.type or (entity.type ~= EntityType.Ship and entity.type ~= EntityType.Station) then
        return
    end

    NSO.normalizeEntity(entity)

    -- Attach weapon rules so turrets consume ammunition or energy
    if entity:hasComponent(ComponentType.Boarding) or entity:hasComponent(ComponentType.FlightAI) then
        entity:addScriptOnce("mods/NoShieldsOverhaul/data/scripts/entity/weapon_ammo_overhaul.lua")
    end
end

function onPlayerEntered(playerIndex)
    if not onServer() then return end

    local player = Player(playerIndex)
    NSO.adjustInventory(player)
end
