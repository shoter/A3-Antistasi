/*
    Maintainer: Shoter
    Description:
        Shows the "Load from HQ reserves" panel of the garage when the selected vehicle carries fuel or ammunition
        (fuel truck, ammo truck), and sets up its two sliders. A truck is stored empty, its cargo went to the faction
        reserves, so this is where the player chooses how much to load again when taking it out.
        A slider goes from 0 to what fits in the truck, but not past what the reserve holds. It starts at the top.
        The chosen amounts are kept in HR_GRG_loadFuel and HR_GRG_loadAmmo, which HR_GRG_fnc_confirm sends to the server.

        States: no carrier selected (whole group hidden), fuel carrier (fuel row), ammo carrier (ammo row), both rows.
        The group is shown first and the unused row hidden after it, showing a group shows all its children.

    Arguments:
    0. <Bool> Only refresh the amount texts from the sliders, keep ranges and positions [DEFAULT = false]

    Return Value: <nil>
    Scope: Clients
    Environment: Unscheduled
    Public: No
    Dependencies: HR_GRG_previewVeh, HR_GRG_previewVehState, A3A_fnc_getResourceCargo, A3A_fnc_suppliesFormat

    Example: [] call HR_GRG_fnc_updateLoadPanel;

    License: MIT
*/
#include "defines.inc"
FIX_LINE_NUMBERS()
params [["_textOnly", false, [false]]];

private _disp = findDisplay HR_GRG_IDD_Garage;
if (isNull _disp) exitWith {};
private _group = _disp displayCtrl HR_GRG_IDC_LoadGroup;
private _rows = [
    [HR_GRG_IDC_LoadFuelLabel, HR_GRG_IDC_LoadFuelSlider, HR_GRG_IDC_LoadFuelValue],
    [HR_GRG_IDC_LoadAmmoLabel, HR_GRG_IDC_LoadAmmoSlider, HR_GRG_IDC_LoadAmmoValue]
] apply { _x apply { _disp displayCtrl _x } };

private _fnc_format = { if (isNil "A3A_fnc_suppliesFormat") then { str round _this } else { [_this] call A3A_fnc_suppliesFormat } };
private _fnc_texts = {
    {
        _x params ["", "_slider", "_value"];
        private _amount = floor sliderPosition _slider;
        private _max = floor ((sliderRange _slider) # 1);
        _value ctrlSetText format [["%1 / %2 L", "%1 / %2"] select _forEachIndex, _amount call _fnc_format, _max call _fnc_format];
        missionNamespace setVariable [["HR_GRG_loadFuel", "HR_GRG_loadAmmo"] select _forEachIndex, [0, _amount] select (ctrlShown _slider)];
    } forEach _rows;
};
if (_textOnly) exitWith { call _fnc_texts };

HR_GRG_loadFuel = 0;
HR_GRG_loadAmmo = 0;

private _veh = missionNamespace getVariable ["HR_GRG_previewVeh", objNull];
if (isNull _veh or {isNil "server"}) exitWith { _group ctrlShow false };

private _class = typeOf _veh;
private _cfg = configFile >> "CfgVehicles" >> _class;
private _state = missionNamespace getVariable ["HR_GRG_previewVehState", []];
if (isNil "_state" or {!(_state isEqualType [])}) then { _state = [] };
private _hasACE = missionNamespace getVariable ["A3A_hasACE", false];

// Fuel cargo: capacity and what the stored truck still carries (trucks stored before this feature kept their cargo)
private _fuelCapacity = if (isNil "A3A_fnc_fuelCargoCapacity") then { 0 } else { [_class] call A3A_fnc_fuelCargoCapacity };
private _fuelStored = 0;
private _fuelState = _state param [0, 1];
if (_fuelState isEqualType []) then {
    _fuelStored = if (_hasACE) then { (_fuelState param [2, 0]) max 0 } else { ((_fuelState param [1, 0]) max 0) * _fuelCapacity };
};

// Rearm points: capacity by class, stored points from the ammo cargo state
private _ammoCapacity = if (isNil "A3A_fnc_getResourceCargo") then { -1 } else { [_class, "rearm", false] call A3A_fnc_getResourceCargo };
private _ammoStored = 0;
private _ammoState = _state param [3, []];
if (_ammoState isEqualType [] and {count _ammoState > 0}) then { _ammoStored = ((_ammoState # 0) max 0) };

private _showFuel = _fuelCapacity > 0;
private _showAmmo = _ammoCapacity > 0;
if (!_showFuel and !_showAmmo) exitWith { _group ctrlShow false };

// Group first, then the row that does not apply
_group ctrlShow true;
{
    private _show = [_showFuel, _showAmmo] select _forEachIndex;
    { _x ctrlShow _show } forEach _x;
    if (!_show) then { continue };

    _x params ["", "_slider"];
    private _room = ([_fuelCapacity - _fuelStored, _ammoCapacity - _ammoStored] select _forEachIndex) max 0;
    private _reserve = server getVariable [["fuelFIA", "ammoFIA"] select _forEachIndex, 0];
    private _max = floor (_room min _reserve);
    _slider sliderSetRange [0, _max max 1];
    _slider sliderSetSpeed [1 max (0.01 * _max), 1 max (0.1 * _max), 1];
    _slider sliderSetPosition _max;
    _slider ctrlEnable (_max > 0);
    if (_max <= 0) then { _slider sliderSetRange [0, 0]; _slider sliderSetPosition 0 };
} forEach _rows;

call _fnc_texts;
