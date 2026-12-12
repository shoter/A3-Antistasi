/*
Maintainer: Shoter
    Loads a fuel truck or ammo truck that was just taken out of the garage from the faction reserves: the amounts
    the player set with the "Load from HQ reserves" sliders of the garage. Never more than the truck has room for
    and never more than the reserves hold.

Arguments:
    <OBJECT> Vehicle
    <SCALAR> Litres of fuel to load into its fuel cargo
    <SCALAR> Munitions to load as rearm points
    <OBJECT> Player who took the vehicle out, gets the result as a hint [DEFAULT = objNull]
    <SCALAR> Seconds to wait first, so the vehicle's stored state has arrived [DEFAULT = 2]

Return Value:
    <ARRAY<SCALAR,SCALAR>> Litres of fuel and munitions loaded

Scope: Server
Environment: Scheduled
Public: No
Dependencies: A3A_fnc_suppliesFIA, A3A_fnc_fuelSourceLitres, A3A_fnc_getResourceCargo

Example:
    [_veh, 1500, 0, player] remoteExec ["A3A_fnc_garageLoadCargo", 2];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); [0, 0] };
params [
    ["_veh", objNull, [objNull]],
    ["_fuelWanted", 0, [0]],
    ["_ammoWanted", 0, [0]],
    ["_player", objNull, [objNull]],
    ["_delay", 2, [0]]
];

if (_delay > 0) then { sleep _delay };
if (isNull _veh or {!alive _veh}) exitWith { [0, 0] };

private _fuel = 0;
private _ammo = 0;

// Reading and paying in one unscheduled block
isNil {
    if (_fuelWanted > 0) then {
        private _capacity = [_veh] call A3A_fnc_fuelCargoCapacity;
        private _current = [_veh] call A3A_fnc_fuelSourceLitres;
        if (_capacity <= 0 or _current < 0) exitWith {};
        _fuel = floor ((_fuelWanted min (_capacity - _current) min (server getVariable ["fuelFIA", 0])) max 0);
        if (_fuel <= 0) exitWith {};
        [-_fuel, 0] call A3A_fnc_suppliesFIA;
        [_veh, -_fuel] call A3A_fnc_fuelSourceLitres;       // a negative amount adds
    };

    if (_ammoWanted > 0) then {
        private _capacity = [typeOf _veh, "rearm", false] call A3A_fnc_getResourceCargo;
        if (_capacity <= 0) exitWith {};
        private _current = (_veh getVariable ["A3A_rearmCargo", 0]) max 0;
        _ammo = floor ((_ammoWanted min (_capacity - _current) min (server getVariable ["ammoFIA", 0])) max 0);
        if (_ammo <= 0) exitWith {};
        [0, -_ammo] call A3A_fnc_suppliesFIA;
        _veh setVariable ["A3A_rearmCargo", _current + _ammo, true];
    };
};

if (!isNull _player and {_fuel > 0 or _ammo > 0}) then {
    [localize "STR_A3A_fn_garageService_title", format [localize "STR_A3A_fn_garageLoad_loaded", _fuel, _ammo]] remoteExecCall ["A3A_fnc_customHint", _player];
};
Info_3("Garage load of %1: %2 L fuel, %3 munitions", typeOf _veh, _fuel, _ammo);
[_fuel, _ammo];
