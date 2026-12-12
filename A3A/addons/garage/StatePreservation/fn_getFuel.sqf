/*
    Author: [Håkon]
    [Description]
        gets the fuel state of a vehicle

    Arguments:
        0. <Objet> Vehicle

    Return Value:
        <Array> [
            <Int> Fuel
            <Int> Fuel cargo
            <Int> Ace Fuel cargo
        ] Fuel state
        or
        <Int> Fuel if it doesn't have cargo

    Scope: Any
    Environment: Any
    Public: Yes
    Dependencies:

    Example:

    License: APL-ND
*/
params [["_vehicle", objNull, [objNull]]];

private _maxFuelCargo = getNumber (configOf _vehicle/"transportFuel");
private _maxAceFuelCargo = getNumber (configOf _vehicle/"ace_refuel_fuelCargo");
if (HR_GRG_reduceState and (_maxFuelCargo <= 0 and _maxAceFuelCargo <= 0)) exitWith { fuel _vehicle };
// Antistasi: without ACE the fuel cargo is tracked in litres (A3A_fnc_fuelSourceLitres), stored here as a fraction
private _fuelCargo = getFuelCargo _vehicle;
if (!isNil "A3A_fnc_fuelCargoCapacity" and {!(missionNamespace getVariable ["A3A_hasACE", false])}) then {
    private _capacity = [_vehicle] call A3A_fnc_fuelCargoCapacity;
    if (_capacity > 0) then { _fuelCargo = (([_vehicle] call A3A_fnc_fuelSourceLitres) max 0) / _capacity };
};
[fuel _vehicle, _fuelCargo, _vehicle getVariable ["ace_refuel_currentFuelCargo", _maxAceFuelCargo]];
