/*
Maintainer: Shoter
    Adds captured fuel and munitions to the faction reserves and tells the rebel players about it.
    Used for mission rewards and for the stocks found in a captured enemy site.

Arguments:
    <SCALAR> Litres of fuel
    <SCALAR> Munitions

Return Value:
    Nothing

Scope: Server
Environment: Any
Public: Yes
Dependencies: A3A_fnc_suppliesFIA, A3A_fnc_customHint

Example:
    [300, 0] remoteExec ["A3A_fnc_suppliesReward", 2];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if (!isServer) exitWith { Error("Miscalled server-only function") };
params [["_fuel", 0, [0]], ["_ammo", 0, [0]]];
_fuel = round (_fuel max 0);
_ammo = round (_ammo max 0);
if (_fuel == 0 && _ammo == 0) exitWith {};

[_fuel, _ammo] call A3A_fnc_suppliesFIA;
[localize "STR_A3A_fn_suppliesReward_title", format [localize "STR_A3A_fn_suppliesReward_text", _fuel, _ammo]] remoteExec ["A3A_fnc_customHint", teamPlayer];
