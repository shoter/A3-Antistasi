/*
Maintainer: Shoter
    Litres of fuel a fuel drum, fuel tank or fuel truck still carries, and optionally takes some out.
    With ACE refuel the ACE fuel cargo is used, otherwise the vanilla fuel cargo (fraction x A3A_fnc_fuelCargoCapacity).

Arguments:
    <OBJECT> Fuel source
    <SCALAR> Litres to take out, a negative amount adds up to the capacity [DEFAULT = 0, only reads]

Return Value:
    <SCALAR> Litres in the source before taking, -1 when the object carries no fuel cargo

Scope: Any
Environment: Any
Public: No
Dependencies: ace_refuel_fnc_getFuel, ace_refuel_fnc_setFuel when ACE is loaded

Example:
    private _litres = [_drum] call A3A_fnc_fuelSourceLitres;
    [_drum, 40] call A3A_fnc_fuelSourceLitres;      // takes 40 L
*/
params [["_source", objNull, [objNull]], ["_take", 0, [0]]];
if (isNull _source) exitWith { -1 };

private _cfg = configOf _source;

if (A3A_hasACE && {!isNil "ace_refuel_fnc_getFuel"}) exitWith {
    if (getNumber (_cfg >> "ace_refuel_fuelCargo") <= 0 && {isNil {_source getVariable "ace_refuel_currentFuelCargo"}}) exitWith { -1 };
    private _litres = [_source] call ace_refuel_fnc_getFuel;
    // Negative values are ACE's "infinite" and "disabled" markers, neither is drained here
    if (_litres < 0) exitWith { -1 };
    if (_take != 0) then { [_source, (_litres - _take) max 0 min ((getNumber (_cfg >> "ace_refuel_fuelCargo")) max _litres)] call ace_refuel_fnc_setFuel };
    _litres;
};

private _capacity = [_source] call A3A_fnc_fuelCargoCapacity;      // capped, vanilla fuel trucks are practically endless
if (_capacity <= 0) exitWith { -1 };
private _litres = (getFuelCargo _source) * _capacity;
// setFuelCargo needs the object to be local
if (_take != 0) then { [_source, (((_litres - _take) max 0) / _capacity) min 1] remoteExecCall ["setFuelCargo", _source] };
_litres;
