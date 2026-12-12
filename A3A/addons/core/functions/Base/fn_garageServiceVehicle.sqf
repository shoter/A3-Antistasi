/*
Maintainer: Shoter
    Refuels and rearms a vehicle that was just taken out of the garage, paid from the faction fuel and munitions
    reserves (the "Refuel from HQ" and "Rearm from HQ" checkboxes of the garage).

    Fuel: one litre of the reserve per litre of the vehicle's tank (fuelCapacity, the ACE capacity when it has one).
    Munitions: the default turret magazines are topped up, a round costs its rearm point price
    (A3A_GUI_fnc_calculateItemPrice x A3A_REARM_PRICE_MUL, as at an ammo truck). Pylons are left as they are.
    When a reserve does not cover everything the vehicle gets what the reserve has.

Arguments:
    <OBJECT> Vehicle
    <BOOL> Refuel from the fuel reserve
    <BOOL> Rearm from the munitions reserve
    <OBJECT> Player who took the vehicle out, gets the result as a hint [DEFAULT = objNull]
    <SCALAR> Seconds to wait first, so the vehicle's state and a refuel from garaged fuel sources have arrived [DEFAULT = 2]

Return Value:
    <ARRAY<SCALAR,SCALAR>> Litres of fuel and munitions spent

Scope: Server
Environment: Scheduled
Public: No
Dependencies: A3A_fnc_suppliesFIA, HR_GRG_fnc_getDefaultMags, A3A_GUI_fnc_calculateItemPrice, A3A_GUI_fnc_serviceVehicleGlobal

Example:
    [_veh, true, true, player] remoteExec ["A3A_fnc_garageServiceVehicle", 2];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); [0, 0] };
params [
    ["_veh", objNull, [objNull]],
    ["_refuel", false, [false]],
    ["_rearm", false, [false]],
    ["_player", objNull, [objNull]],
    ["_delay", 2, [0]]
];

if (_delay > 0) then { sleep _delay };
if (isNull _veh or {!alive _veh}) exitWith { [0, 0] };

private _fuelSpent = 0;
private _ammoSpent = 0;
private _fuelShort = false;
private _ammoShort = false;

if (_refuel) then {
    private _cfg = configOf _veh;
    private _capacity = getNumber (_cfg >> "ace_refuel_fuelCapacity");
    if (_capacity <= 0) then { _capacity = getNumber (_cfg >> "fuelCapacity") };
    if (_capacity <= 0) exitWith {};
    // Reading and paying in one unscheduled block, two vehicles cannot spend the same litres
    isNil {
        private _fuelNow = fuel _veh;
        private _needed = ceil ((1 - _fuelNow) * _capacity);
        if (_needed < 1) exitWith {};
        _fuelSpent = _needed min (server getVariable ["fuelFIA", 0]);
        _fuelShort = _fuelSpent < _needed;
        if (_fuelSpent <= 0) exitWith {};
        [-_fuelSpent, 0] call A3A_fnc_suppliesFIA;
        [_veh, (_fuelNow + _fuelSpent / _capacity) min 1] remoteExecCall ["setFuel", _veh];
    };
};

if (_rearm) then {
    private _blacklistMags = ["FakeWeapon", "FakeMagazine"];
    private _defaultMags = ([typeOf _veh] call HR_GRG_fnc_getDefaultMags) select { !((_x # 0) in _blacklistMags) };
    if (_defaultMags isEqualTo []) exitWith {};

    // Default loadout combined per magazine type and turret: key -> [mag, turret, current, max, pricePerRound]
    private _magsHM = createHashMap;
    {
        _x params ["_mag", "_turret", "_rounds"];
        private _val = _magsHM getOrDefault [toLower _mag + str _turret, [_mag, _turret, 0, 0, -1], true];
        _val set [3, (_val # 3) + _rounds];
        // The item price is for a whole magazine, the rearm dialog divides it by the rounds in it as well
        if (_val # 4 < 0) then {
            private _perMag = getNumber (configFile >> "CfgMagazines" >> _mag >> "count") max 1;
            _val set [4, ([_mag, "mag"] call A3A_GUI_fnc_calculateItemPrice) * A3A_REARM_PRICE_MUL / _perMag];
        };
    } forEach _defaultMags;

    isNil {
        {
            _x params ["_mag", "_turret", "_rounds"];
            private _key = toLower _mag + str _turret;
            if (_key in _magsHM) then { (_magsHM get _key) set [2, ((_magsHM get _key) # 2) + _rounds] };
        } forEach magazinesAllTurrets _veh;

        private _points = server getVariable ["ammoFIA", 0];
        private _pointsAtStart = _points;
        {
            (_magsHM get _x) params ["_mag", "_turret", "_current", "_max", "_price"];
            private _deficit = _max - _current;
            if (_deficit <= 0) then { continue };
            private _affordable = if (_price <= 0) then { _deficit } else { floor (_points / _price) };
            private _buy = _deficit min _affordable;
            if (_buy < _deficit) then { _ammoShort = true };
            if (_buy <= 0) then { continue };
            _points = _points - _buy * _price;

            // Same magazine split as fn_serviceVehicle: full boxes plus one partial, applied where the turret is local
            private _targetRounds = _current + _buy;
            private _roundsPerMag = getNumber (configFile >> "CfgMagazines" >> _mag >> "count") max 1;
            private _fullBoxes = floor (_targetRounds / _roundsPerMag);
            private _partialMagSize = _targetRounds % _roundsPerMag;
            if (_partialMagSize isEqualTo 0) then {
                _fullBoxes = _fullBoxes - 1;
                _partialMagSize = _roundsPerMag;
            };
            [_veh, "rearm", [_mag, _turret, _fullBoxes, _partialMagSize]] remoteExecCall ["A3A_GUI_fnc_serviceVehicleGlobal", 0];
        } forEach keys _magsHM;

        // Whole munitions only, rounded up
        _ammoSpent = (ceil (_pointsAtStart - _points)) min _pointsAtStart;
        if (_ammoSpent > 0) then { [0, -_ammoSpent] call A3A_fnc_suppliesFIA };
    };
};

if (!isNull _player and {_fuelSpent > 0 or _ammoSpent > 0 or _fuelShort or _ammoShort}) then {
    private _lines = [];
    if (_fuelSpent > 0) then { _lines pushBack format [localize "STR_A3A_fn_garageService_fuel", _fuelSpent] };
    if (_ammoSpent > 0) then { _lines pushBack format [localize "STR_A3A_fn_garageService_ammo", _ammoSpent] };
    if (_fuelShort) then { _lines pushBack localize "STR_A3A_fn_garageService_fuelShort" };
    if (_ammoShort) then { _lines pushBack localize "STR_A3A_fn_garageService_ammoShort" };
    [localize "STR_A3A_fn_garageService_title", _lines joinString "<br/>"] remoteExecCall ["A3A_fnc_customHint", _player];
};

Info_3("Garage service of %1: %2 L fuel, %3 munitions", typeOf _veh, _fuelSpent, _ammoSpent);
[_fuelSpent, _ammoSpent];
