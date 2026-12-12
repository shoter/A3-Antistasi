/*
Maintainer: Shoter
    What a resource site makes per income tick in a production mode, at an upgrade level.
    Fuel and munitions come from the placeholder tables A3A_resourceFuelPerLevel and A3A_resourceAmmoPerLevel.
    Cash is the site's part of the faction income, A3A_rebelCashResMult x (1 + 0.1 x level), before the factory and
    seaport multiplier of the income tick.

Arguments:
    <STRING> Mode: "cash", "fuel" or "ammo"
    <SCALAR> Upgrade level, 0 to A3A_siteUpgradeMaxLevel

Return Value:
    <SCALAR> Money, litres of fuel or munitions per tick, a whole number

Scope: Any
Environment: Any
Public: No
Dependencies:
    A3A_resourceFuelPerLevel, A3A_resourceAmmoPerLevel, A3A_rebelCashResMult

Example:
    private _litres = ["fuel", [_marker] call A3A_fnc_siteLevel] call A3A_fnc_resourceOutput;
*/
params [["_mode", "cash", [""]], ["_level", 0, [0]]];

switch (_mode) do {
    case "fuel": { A3A_resourceFuelPerLevel param [_level, 0] };
    case "ammo": { A3A_resourceAmmoPerLevel param [_level, 0] };
    default { round (A3A_rebelCashResMult * (1 + 0.1 * _level)) };
};
