/*
Maintainer: Shoter
    Litres of fuel a fuel drum, fuel tank or fuel truck can carry, 0 when it carries none.
    With ACE refuel: the ACE fuel cargo of the class, capped at A3A_FUEL_CARGO_CAP_ACE. Without: the vanilla
    transportFuel, capped at A3A_FUEL_CARGO_CAP because vanilla fuel trucks have a practically endless cargo (1e12).
    A fuel drum or fuel tank bought with fuel holds the litres it cost.

Arguments:
    <STRING or OBJECT> Classname or vehicle

Return Value:
    <SCALAR> Capacity in litres, 0 for vehicles without fuel cargo

Scope: Any
Environment: Any
Public: No
Dependencies: A3A_hasACE

Example:
    private _litres = ["C_Van_01_fuel_F"] call A3A_fnc_fuelCargoCapacity;
*/
#include "..\..\script_component.hpp"

params [["_vehicle", "", ["", objNull]]];
private _cfg = if (_vehicle isEqualType objNull) then { configOf _vehicle } else { configFile >> "CfgVehicles" >> _vehicle };

private _capacity = if (missionNamespace getVariable ["A3A_hasACE", false]) then {
    ((getNumber (_cfg >> "ace_refuel_fuelCargo")) max 0) min A3A_FUEL_CARGO_CAP_ACE
} else {
    ((getNumber (_cfg >> "transportFuel")) max 0) min A3A_FUEL_CARGO_CAP
};
if (_capacity <= 0) exitWith { 0 };
// A fuel drum or fuel tank bought with fuel holds exactly the litres it cost
private _item = if (isNil "A3A_utilityItemHM") then { [] } else { A3A_utilityItemHM getOrDefault [configName _cfg, []] };
if (_item param [5, "money"] isEqualTo "fuel") exitWith { (_item # 1) max 0 };
_capacity;
