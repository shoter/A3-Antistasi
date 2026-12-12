/*
Maintainer: Shoter
    What a resource site produces: "cash" (the default), "fuel" or "ammo".
    The choice is stored whichever side holds the site, like its upgrade level.

Arguments:
    <STRING> Resource marker

Return Value:
    <STRING> "cash", "fuel" or "ammo"

Scope: Any
Environment: Any
Public: No
Dependencies:
    <HASHMAP> A3A_resourceProduction

Example:
    private _mode = [_marker] call A3A_fnc_resourceProduction;
*/
params [["_marker", "", [""]]];

if (isNil "A3A_resourceProduction") exitWith { "cash" };
A3A_resourceProduction getOrDefault [_marker, "cash"];
