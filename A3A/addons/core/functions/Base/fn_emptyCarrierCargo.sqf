/*
Maintainer: Shoter
    Empties the fuel cargo and the rearm points of a fuel or ammo truck that was just bought for money.
    Money must not turn into fuel or munitions: the buyer loads the truck from the HQ reserves in the garage.
    Fuel drums, fuel tanks and ammo boxes bought with fuel or munitions are left alone, they hold what they cost.

Arguments:
    <OBJECT> The bought vehicle
    <OBJECT> Buyer, gets a hint when something was emptied (optional)

Return Value:
    <BOOL> True if the vehicle carried fuel or rearm points

Scope: Server
Environment: Any
Public: No
Dependencies: A3A_fnc_fuelSourceLitres, A3A_fnc_getResourceCargo, A3A_utilityItemHM

Example:
    [_vehicle, _player] call A3A_fnc_emptyCarrierCargo;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_veh", objNull, [objNull]], ["_player", objNull, [objNull]]];
if (isNull _veh) exitWith { false };
if (!isServer) exitWith { _this remoteExecCall ["A3A_fnc_emptyCarrierCargo", 2]; false };
if (typeOf _veh in A3A_utilityItemHM) exitWith { false };

private _emptied = false;
private _litres = [_veh] call A3A_fnc_fuelSourceLitres;
if (_litres > 0) then { [_veh, _litres] call A3A_fnc_fuelSourceLitres; _emptied = true };
if (([typeOf _veh, "rearm", false] call A3A_fnc_getResourceCargo) > 0) then {
    _veh setVariable ["A3A_rearmCargo", 0, true];
    _emptied = true;
};

if (_emptied and {!isNull _player}) then {
    [localize "STR_A3A_fn_emptyCarrier_title", localize "STR_A3A_fn_emptyCarrier_text"] remoteExecCall ["A3A_fnc_customHint", _player];
};
_emptied;
