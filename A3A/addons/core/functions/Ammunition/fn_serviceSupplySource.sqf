/*
Maintainer: Shoter
    Finds what the vehicle service dialog rearms or refuels a vehicle from.
    A supply object next to the vehicle comes first: an ammo box or ammo truck with rearm points within 25 m for
    "rearm" and "pylon", a fuel drum, fuel tank or fuel truck with fuel within 25 m for "refuel".
    Without one, a vehicle within A3A_HQ_SERVICE_RANGE (100 m) of the HQ is served from the faction reserves:
    munitions for "rearm" and "pylon", litres of fuel for "refuel".

Arguments:
    <STRING> Mode: "rearm", "pylon" or "refuel"
    <OBJECT> Centre of the 25 m search for supply objects (the player, or the AI vehicle in remote mode)
    <OBJECT> Vehicle that is serviced, its distance to the HQ decides whether the reserves can be used

Return Value:
    <ARRAY> [<OBJECT> supply object or objNull, <SCALAR> points or litres available (-1 without any source),
             <BOOL> true when the faction reserve at the HQ is the source]

Scope: Any
Environment: Any
Public: No
Dependencies: A3A_fnc_lookForSupplyVehicle, A3A_fnc_fuelSourceLitres, respawnTeamPlayer

Example:
    (["rearm", player, cursorObject] call A3A_fnc_serviceSupplySource) params ["_supplyVeh", "_available", "_fromHQ"];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_mode", "rearm", [""]], ["_center", objNull, [objNull]], ["_veh", objNull, [objNull]]];

private _found = if (_mode == "refuel") then {
    // Every object near the centre, not a class list or nearestObjects with a position: both miss a fuel drum
    // at times. getObjectType 8 leaves out map objects, the fuel pumps of the terrain keep their own fuel system
    private _near = (_center nearObjects 25) select {
        getObjectType _x == 8 && {alive _x} && {_x != _veh} && {(side group _x) in [sideUnknown, teamPlayer]} && {speed _x < 1} && {([_x] call A3A_fnc_fuelSourceLitres) > 0}
    };
    if (_near isEqualTo []) then { [objNull, -1] } else {
        _near = [_near, [], { _x distance _center }, "ASCEND"] call BIS_fnc_sortBy;
        [_near # 0, [_near # 0] call A3A_fnc_fuelSourceLitres]
    };
} else {
    [_mode, getPosATL _center, 25] call A3A_fnc_lookForSupplyVehicle;
};
if (!isNull (_found # 0)) exitWith { [_found # 0, _found # 1, false] };

if (_veh distance2D (getMarkerPos respawnTeamPlayer) > A3A_HQ_SERVICE_RANGE) exitWith { [objNull, -1, false] };
[objNull, server getVariable [["ammoFIA", "fuelFIA"] select (_mode == "refuel"), 0], true];
