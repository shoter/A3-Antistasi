/*
Maintainer: Shoter
    Server part of "Restore units" on the HQ vehicle box: refuels and rearms the vehicles at the HQ from the faction
    fuel and munitions reserves, as far as they reach, and tells the player what it cost.

Arguments:
    <ARRAY<OBJECT>> Vehicles at the HQ
    <OBJECT> Player who used the action, gets the hint [DEFAULT = objNull]

Return Value:
    <ARRAY<SCALAR,SCALAR>> Litres of fuel and munitions spent

Scope: Server
Environment: Scheduled
Public: No
Dependencies: A3A_fnc_garageServiceVehicle

Example:
    [_hqVehicles, player] remoteExec ["A3A_fnc_hqRestoreVehicles", 2];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); [0, 0] };
params [["_vehicles", [], [[]]], ["_player", objNull, [objNull]]];

private _fuel = 0;
private _ammo = 0;
{
    if (isNull _x or {!alive _x}) then { continue };
    ([_x, true, true, objNull, 0] call A3A_fnc_garageServiceVehicle) params ["_fuelSpent", "_ammoSpent"];
    _fuel = _fuel + _fuelSpent;
    _ammo = _ammo + _ammoSpent;
} forEach _vehicles;

if (!isNull _player and {_fuel > 0 or _ammo > 0}) then {
    [
        localize "STR_A3A_base_vehicleBoxRestore_restoration_title",
        format [localize "STR_A3A_base_vehicleBoxRestore_reserves", _fuel, _ammo]
    ] remoteExecCall ["A3A_fnc_customHint", _player];
};
[_fuel, _ammo];
