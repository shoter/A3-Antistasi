/*
Maintainer: Shoter
    Server side of the Resources page of the Battle Menu: sets what a rebel-held resource site produces.
    Only the commander may change it. The change is free and counts from the next income tick.
    A3A_resourceProduction is broadcast again in every case, so a refused change resets the page of the player who asked.

Arguments:
    <STRING> Resource marker
    <STRING> Mode: "cash", "fuel" or "ammo"
    <OBJECT> Player who asked, gets the refusal

Return Value:
    <BOOL> True when the mode was set

Scope: Server
Environment: Unscheduled, called with remoteExecCall from the Resources page
Public: No
Dependencies: A3A_fnc_siteName, A3A_resourceProduction, A3A_resourceProductionModes

Example:
    [_marker, "fuel", player] remoteExecCall ["A3A_fnc_resourceProductionSet", 2];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); false };
params [["_marker", "", [""]], ["_mode", "", [""]], ["_player", objNull, [objNull]]];

private _refusal = call {
    if (isNull _player or {_player isNotEqualTo theBoss}) exitWith { localize "STR_A3A_fn_resourceProduction_commanderOnly" };
    if !(_marker in resourcesX and {_mode in A3A_resourceProductionModes}) exitWith { localize "STR_A3A_fn_resourceProduction_invalid" };
    if (sidesX getVariable [_marker, sideUnknown] != teamPlayer) exitWith { localize "STR_A3A_fn_resourceProduction_notHeld" };
    "";
};

if (_refusal != "") exitWith {
    publicVariable "A3A_resourceProduction";
    if (!isNull _player) then { [localize "STR_A3A_fn_resourceProduction_title", _refusal] remoteExecCall ["A3A_fnc_customHint", _player] };
    Info_3("Production change of %1 to %2 refused: %3", _marker, _mode, _refusal);
    false;
};

// Cash is the default and is not stored
if (_mode == "cash") then { A3A_resourceProduction deleteAt _marker } else { A3A_resourceProduction set [_marker, _mode] };
publicVariable "A3A_resourceProduction";
Info_3("%1 now produces %2, set by %3", _marker, _mode, name _player);
true;
