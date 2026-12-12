// @description: The service dialog finds a box or fuel drum first, the HQ reserves within 100 m, and Restore units pays from the reserves
// @timeout: 90
// @start: new
// @world: Altis
#include "\x\A3A_autotest\test.hpp"

private _oldFuel = server getVariable ["fuelFIA", 0];
private _oldAmmo = server getVariable ["ammoFIA", 0];
server setVariable ["fuelFIA", 700, true];
server setVariable ["ammoFIA", 9000, true];
SETTLE;

private _posHQ = getMarkerPos respawnTeamPlayer;
private _veh = createVehicle ["I_G_Offroad_01_armed_F", _posHQ vectorAdd [60, 0, 0], [], 0, "NONE"];
_veh allowDamage false;
private _farVeh = createVehicle ["I_G_Offroad_01_armed_F", _posHQ vectorAdd [400, 0, 0], [], 0, "NONE"];
_farVeh allowDamage false;
SETTLE;

// Near the HQ, nothing next to the vehicle: the reserves
private _rearmHQ = ["rearm", _veh, _veh] call A3A_fnc_serviceSupplySource;
private _want = [objNull, 9000, true];
ASSERT_EQ(_rearmHQ, _want, "munitions reserve within 100 m of the HQ");
private _pylonHQ = ["pylon", _veh, _veh] call A3A_fnc_serviceSupplySource;
ASSERT_EQ(_pylonHQ, _want, "pylons use the munitions reserve too");
private _refuelHQ = ["refuel", _veh, _veh] call A3A_fnc_serviceSupplySource;
_want = [objNull, 700, true];
ASSERT_EQ(_refuelHQ, _want, "fuel reserve within 100 m of the HQ");

// Far from the HQ: nothing
private _rearmFar = ["rearm", _farVeh, _farVeh] call A3A_fnc_serviceSupplySource;
_want = [objNull, -1, false];
ASSERT_EQ(_rearmFar, _want, "no munitions source far from the HQ");
private _refuelFar = ["refuel", _farVeh, _farVeh] call A3A_fnc_serviceSupplySource;
ASSERT_EQ(_refuelFar, _want, "no fuel source far from the HQ");

// A fuel drum next to the vehicle comes before the reserve, also far from the HQ
private _drumClass = (A3A_faction_reb get "vehicleFuelDrum") select 0;
private _drum = createVehicle [_drumClass, (getPosATL _farVeh) vectorAdd [5, 0, 0], [], 0, "NONE"];
// A supply object has to stand still, a new drum needs a moment to settle
sleep 3;
private _drumLitres = [_drum] call A3A_fnc_fuelSourceLitres;
ASSERT(_drumLitres > 0, "a new fuel drum carries fuel");
private _refuelDrum = ["refuel", _farVeh, _farVeh] call A3A_fnc_serviceSupplySource;
ASSERT(_refuelDrum select 0 isEqualTo _drum, "the fuel drum is the source");
ASSERT(!(_refuelDrum select 2), "a fuel drum is not the HQ reserve");
[_drum, 10] call A3A_fnc_fuelSourceLitres;
SETTLE;
private _drumAfter = [_drum] call A3A_fnc_fuelSourceLitres;
ASSERT(abs (_drumAfter - (_drumLitres - 10)) < 0.5, "taking 10 litres leaves 10 less in the drum");
private _notSource = [_veh] call A3A_fnc_fuelSourceLitres;
ASSERT_EQ(_notSource, -1, "an offroad is no fuel source");

// An ammo box next to the vehicle comes before the reserve
private _boxClass = (A3A_faction_reb get "vehicleAmmoStation") select 0;
private _box = createVehicle [_boxClass, (getPosATL _veh) vectorAdd [5, 0, 0], [], 0, "NONE"];
sleep 3;
private _rearmBox = ["rearm", _veh, _veh] call A3A_fnc_serviceSupplySource;
ASSERT(_rearmBox select 0 isEqualTo _box, "the ammo box is the source");
ASSERT(!(_rearmBox select 2), "an ammo box is not the HQ reserve");
deleteVehicle _box;

// Restore units at the HQ: fuel and munitions come out of the reserves
_veh setFuel 0.5;
_veh setVehicleAmmo 0.5;
SETTLE;
private _spent = [[_veh], objNull] call A3A_fnc_hqRestoreVehicles;
SETTLE;
ASSERT(_spent select 0 > 0, "restore spent fuel");
ASSERT(_spent select 1 > 0, "restore spent munitions");
ASSERT_EQ(server getVariable "fuelFIA", 700 - (_spent select 0), "fuel came out of the reserve");
ASSERT_EQ(server getVariable "ammoFIA", 9000 - (_spent select 1), "munitions came out of the reserve");
ASSERT(fuel _veh > 0.99, "the tank is full");

{ deleteVehicle _x } forEach [_veh, _farVeh, _drum];
server setVariable ["fuelFIA", _oldFuel, true];
server setVariable ["ammoFIA", _oldAmmo, true];
