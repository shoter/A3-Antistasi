/*
Maintainer: Shoter
    A fuel truck or ammo truck that is stored in the garage is unloaded first: its fuel cargo goes to the faction
    fuel reserve, its rearm points to the munitions reserve, and the stored state is written with empty cargo.
    The truck is loaded again from the reserves when it is taken out (A3A_fnc_garageLoadCargo).

Arguments:
    <ARRAY> Garage state of the vehicle from HR_GRG_fnc_getState, changed in place
    <STRING> Vehicle classname

Return Value:
    <ARRAY<SCALAR,SCALAR>> Litres of fuel and munitions moved to the reserves

Scope: Server
Environment: Any
Public: No
Dependencies: A3A_fnc_suppliesFIA

Example:
    ([_stateData, typeOf _veh] call A3A_fnc_garageUnloadCargo) params ["_fuel", "_ammo"];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); [0, 0] };
params [["_state", [], [[]]], ["_class", "", [""]]];

private _fuel = 0;
private _ammo = 0;

// Fuel state is [fuel, fuel cargo fraction, ACE fuel cargo in litres] for vehicles that carry fuel
private _fuelState = _state param [0, 1];
if (_fuelState isEqualType []) then {
    _fuelState params [["_tank", 1], ["_cargoFraction", 0], ["_aceLitres", 0]];
    private _capacity = [_class] call A3A_fnc_fuelCargoCapacity;
    if (A3A_hasACE) then {
        // Negative ACE values mean infinite or disabled, those stay as they are
        // Never more than the capped capacity, ACE fuel trucks stored before the cap can hold far more
        if (_aceLitres > 0) then { _fuel = floor (if (_capacity > 0) then { _aceLitres min _capacity } else { _aceLitres }); _fuelState set [2, 0] };
    } else {
        if (_capacity > 0 and {_cargoFraction > 0}) then { _fuel = floor (_cargoFraction * _capacity); _fuelState set [1, 0] };
    };
};

// Ammo cargo state is [rearm points, ACE supply count] for vehicles that carry ammunition
private _ammoState = _state param [3, []];
if (_ammoState isEqualType [] and {count _ammoState > 0}) then {
    private _points = _ammoState # 0;
    if (_points isEqualType 0 and {_points > 0}) then { _ammo = floor _points; _ammoState set [0, 0] };
};

if (_fuel > 0 or _ammo > 0) then { [_fuel, _ammo] call A3A_fnc_suppliesFIA };
[_fuel, _ammo];
