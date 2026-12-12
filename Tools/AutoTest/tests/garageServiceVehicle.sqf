// @description: A vehicle taken out of the garage is refuelled and rearmed from the faction reserves, as far as they reach
// @timeout: 90
// @start: new
// @world: Altis
#include "\x\A3A_autotest\test.hpp"

private _oldFuel = server getVariable ["fuelFIA", 0];
private _oldAmmo = server getVariable ["ammoFIA", 0];

private _veh = createVehicle ["I_G_Offroad_01_armed_F", [200, 200, 0], [], 0, "NONE"];
_veh allowDamage false;
private _capacity = getNumber (configOf _veh >> "fuelCapacity");
ASSERT(_capacity > 0, "the test vehicle has a fuel tank");

// Full refuel from a large reserve
server setVariable ["fuelFIA", 1000, true];
server setVariable ["ammoFIA", 0, true];
_veh setFuel 0.5;
SETTLE;
private _spent1 = [_veh, true, false, objNull, 0] call A3A_fnc_garageServiceVehicle;
private _litres = ceil ((1 - fuel _veh) * _capacity);
SETTLE;
ASSERT(_spent1 select 0 > 0, "fuel was spent on a half empty tank");
ASSERT_EQ(_spent1 select 1, 0, "no munitions spent without the rearm flag");
ASSERT_EQ(server getVariable "fuelFIA", 1000 - (_spent1 select 0), "the fuel came out of the reserve");
ASSERT(fuel _veh > 0.99, "the tank is full");

// A full tank costs nothing
private _spent2 = [_veh, true, false, objNull, 0] call A3A_fnc_garageServiceVehicle;
private _want = [0, 0];
ASSERT_EQ(_spent2, _want, "a full tank costs nothing");

// A reserve that is too small gives what it has
server setVariable ["fuelFIA", 5, true];
_veh setFuel 0;
SETTLE;
private _spent3 = [_veh, true, false, objNull, 0] call A3A_fnc_garageServiceVehicle;
SETTLE;
ASSERT_EQ(_spent3 select 0, 5, "a small reserve is spent completely");
ASSERT_EQ(server getVariable "fuelFIA", 0, "the reserve is empty");
ASSERT(fuel _veh > 0 and fuel _veh < 0.5, "the tank got only the 5 litres");

// Unticked: nothing happens
server setVariable ["fuelFIA", 1000, true];
SETTLE;
private _spent4 = [_veh, false, false, objNull, 0] call A3A_fnc_garageServiceVehicle;
ASSERT_EQ(_spent4, _want, "nothing is spent with both flags off");

// Rearm without munitions does nothing
_veh setVehicleAmmo 0.5;
SETTLE;
private _fractionBefore = [_veh] call A3A_fnc_getAmmoFraction;
ASSERT(_fractionBefore < 0.9, "the test vehicle lost ammunition");
private _spent5 = [_veh, false, true, objNull, 0] call A3A_fnc_garageServiceVehicle;
ASSERT_EQ(_spent5, _want, "no munitions, no rearm");

// Rearm from a large reserve
server setVariable ["ammoFIA", 100000, true];
SETTLE;
private _spent6 = [_veh, false, true, objNull, 0] call A3A_fnc_garageServiceVehicle;
SETTLE;
ASSERT(_spent6 select 1 > 0, "munitions were spent on a half empty gun");
ASSERT_EQ(_spent6 select 0, 0, "no fuel spent without the refuel flag");
ASSERT_EQ(server getVariable "ammoFIA", 100000 - (_spent6 select 1), "the munitions came out of the reserve");
private _fractionAfter = [_veh] call A3A_fnc_getAmmoFraction;
ASSERT(_fractionAfter > 0.99, "the gun is full again");

// Restore
deleteVehicle _veh;
server setVariable ["fuelFIA", _oldFuel, true];
server setVariable ["ammoFIA", _oldAmmo, true];

// ---- Balance: a round costs its share of the magazine price, a full HMG rearm is a few hundred munitions
private _veh2 = createVehicle ["I_G_Offroad_01_armed_F", [240, 200, 0], [], 0, "NONE"];
_veh2 allowDamage false;
_veh2 setVehicleAmmo 0;
server setVariable ["ammoFIA", 100000, true];
SETTLE;
private _spentFull = [_veh2, false, true, objNull, 0] call A3A_fnc_garageServiceVehicle;
ASSERT(_spentFull select 1 > 50, "a full rearm costs something");
ASSERT(_spentFull select 1 < 2000, "a full HMG rearm is not priced per magazine");
deleteVehicle _veh2;

// ---- A captured stock goes to the reserves
server setVariable ["fuelFIA", 0, true];
server setVariable ["ammoFIA", 0, true];
SETTLE;
[120, 340] call A3A_fnc_suppliesReward;
SETTLE;
ASSERT_EQ(server getVariable "fuelFIA", 120, "reward fuel added");
ASSERT_EQ(server getVariable "ammoFIA", 340, "reward munitions added");

// ---- A bought fuel drum holds the litres it costs, a fuel truck is capped
private _drumData = A3A_faction_reb get "vehicleFuelDrum";
private _drumLitres = [_drumData select 0] call A3A_fnc_fuelCargoCapacity;
ASSERT_EQ(_drumLitres, _drumData select 1, "the fuel drum holds what it costs");
private _truckLitres = ["C_Van_01_fuel_F"] call A3A_fnc_fuelCargoCapacity;
ASSERT_EQ(_truckLitres, 2000, "a vanilla fuel truck holds 2000 L");

server setVariable ["fuelFIA", _oldFuel, true];
server setVariable ["ammoFIA", _oldAmmo, true];
