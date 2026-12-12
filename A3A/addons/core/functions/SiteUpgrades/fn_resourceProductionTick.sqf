/*
Maintainer: Shoter
    Fuel and munitions production of one income tick. Every rebel-held, not destroyed resource site set to fuel or
    munitions adds its level's amount (A3A_fnc_resourceOutput) to the faction reserves.
    Sites set to cash are paid by A3A_fnc_siteUpgradeIncome instead, which skips the fuel and munitions sites.

Arguments:
    None

Return Value:
    <ARRAY<SCALAR,SCALAR>> Fuel (litres) and munitions added this tick

Scope: Server
Environment: Any
Public: No
Dependencies: A3A_fnc_resourceProduction, A3A_fnc_resourceOutput, A3A_fnc_siteLevel, A3A_fnc_suppliesFIA

Example:
    ([] call A3A_fnc_resourceProductionTick) params ["_fuelAdd", "_ammoAdd"];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); [0, 0] };

private _fuel = 0;
private _ammo = 0;
{
    if (sidesX getVariable [_x, sideUnknown] != teamPlayer or {_x in destroyedSites}) then { continue };
    private _mode = [_x] call A3A_fnc_resourceProduction;
    if (_mode == "cash") then { continue };
    private _amount = [_mode, [_x] call A3A_fnc_siteLevel] call A3A_fnc_resourceOutput;
    if (_mode == "fuel") then { _fuel = _fuel + _amount } else { _ammo = _ammo + _amount };
} forEach resourcesX;

[_fuel, _ammo] call A3A_fnc_suppliesFIA;
[_fuel, _ammo];
