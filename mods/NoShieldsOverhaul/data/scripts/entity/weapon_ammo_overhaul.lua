package.path = package.path .. ";mods/NoShieldsOverhaul/data/scripts/lib/?.lua"

-- Turret handler that forces weapon consumption of ammunition items or ship energy.
-- Missiles/rockets draw from cargo bay, energy weapons draw from ship battery.

local ammoNames = {
    cannon = "Cannon Ammunition",
    chaingun = "Chaingun Rounds",
    railgun = "Railgun Slugs",
    plasma = "Plasma Cells",
    missilelauncher = "Missile"
}

local energyTags = {
    laser = true,
    beam = true,
    tesla = true,
    plasma = true
}

function initialize()
    if onServer() then
        local entity = Entity()
        entity:registerCallback("onWeaponFired", "onWeaponFired")
    end
end

local function consumeCargo(entity, itemName)
    local cargo = CargoBay(entity.id)
    if not cargo then return false end

    local amount = cargo:find(itemName)
    if not amount or amount == 0 then
        return false
    end

    cargo:take(itemName, 1)
    return true
end

local function consumeEnergy(entity, amount)
    local energySystem = EnergySystem(entity.id)
    if not energySystem then return false end

    if energySystem.energy < amount then
        return false
    end

    energySystem.energy = energySystem.energy - amount
    return true
end

function onWeaponFired(weaponIndex, turretIndex, barrel, position)
    local entity = Entity()
    local turrets = {entity:getTurrets()}
    local turret = turrets[turretIndex]
    if not turret then return end

    local weapon = turret.weapon
    if not weapon then return end

    local weaponType = string.lower(weapon.type or "")

    if energyTags[weaponType] then
        local ok = consumeEnergy(entity, weapon.damage * 100)
        if not ok then
            turret.coolingTime = 5
        end
        return
    end

    local ammoName = ammoNames[weaponType] or "Generic Ammunition"
    local ok = consumeCargo(entity, ammoName)
    if not ok then
        turret.coolingTime = 5
    end
end
