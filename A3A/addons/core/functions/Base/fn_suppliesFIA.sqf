/*
Maintainer: Shoter
    Adds to or takes from the rebel faction's fuel and munitions reserves.
    Both are whole numbers kept on the server object as "fuelFIA" (litres) and "ammoFIA", broadcast to all clients.
    A reserve never drops below zero. Check the reserve first when a cost has to be paid in full.

Arguments:
    <NUMBER> Fuel change in litres, negative to spend
    <NUMBER> Munitions change, negative to spend

Return Value:
    <ARRAY<NUMBER,NUMBER>> New fuel and munitions reserves. Empty array when called on a client

Scope: Server (a client call is forwarded to the server)
Environment: Any
Public: Yes
Dependencies:
    server

Example:
    [500, 0] call A3A_fnc_suppliesFIA;      // +500 L of fuel
    [0, -25] call A3A_fnc_suppliesFIA;      // spend 25 munitions
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
params [["_fuel", 0, [0]], ["_ammo", 0, [0]]];

if (!isServer) exitWith { [_fuel, _ammo] remoteExecCall ["A3A_fnc_suppliesFIA", 2]; [] };

private _result = [];
// Unscheduled, so two calls cannot read the same old value and overwrite each other (see fn_resourcesFIA)
isNil {
    private _oldFuel = server getVariable ["fuelFIA", 0];
    private _oldAmmo = server getVariable ["ammoFIA", 0];
    private _newFuel = (round (_oldFuel + _fuel)) max 0;
    private _newAmmo = (round (_oldAmmo + _ammo)) max 0;

    if (_newFuel != _oldFuel) then { server setVariable ["fuelFIA", _newFuel, true] };
    if (_newAmmo != _oldAmmo) then { server setVariable ["ammoFIA", _newAmmo, true] };
    _result = [_newFuel, _newAmmo];
};
_result
