/*
Maintainer: Shoter
Description:
    Updates the faction fuel and munitions lines of the garage, below the vehicle lists.
    The reserves are the "fuelFIA" and "ammoFIA" variables of the Antistasi server object (A3A_fnc_suppliesFIA).

Arguments: nil

Return Value: nil

Scope: Clients
Environment: Any
Public: No
Dependencies:
    server (Antistasi), shows zero without it

Example:
    call HR_GRG_fnc_updateSupplies;

License: APL-ND
*/
#include "defines.inc"
FIX_LINE_NUMBERS()
private _disp = findDisplay HR_GRG_IDD_Garage;
if (isNull _disp) exitWith {};
private _ctrl = _disp displayCtrl HR_GRG_IDC_SuppliesText;

private _fuel = 0;
private _ammo = 0;
if (!isNil "server") then {
    _fuel = server getVariable ["fuelFIA", 0];
    _ammo = server getVariable ["ammoFIA", 0];
};

// Skip the redraw while nothing changed, this runs once a second while the garage is open
private _shown = [_fuel, _ammo];
if (_shown isEqualTo (_ctrl getVariable ["HR_GRG_suppliesShown", []])) exitWith {};
_ctrl setVariable ["HR_GRG_suppliesShown", _shown];

// k and m suffixes for large amounts come from Antistasi, plain numbers without it
private _fnc_text = {
    if (isNil "A3A_fnc_suppliesFormat") exitWith { _this toFixed 0 };
    [_this] call A3A_fnc_suppliesFormat
};

// One line each
_ctrl ctrlSetStructuredText composeText [
    "  ", image RefuelIcon, " ", localize "STR_HR_GRG_Supplies_fuel", " ", _fuel call _fnc_text, " L"
    , lineBreak
    , "  ", image RearmIcon, " ", localize "STR_HR_GRG_Supplies_ammo", " ", _ammo call _fnc_text
];
