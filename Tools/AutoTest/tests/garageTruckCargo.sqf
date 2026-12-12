// @description: Storing a fuel or ammo truck moves its cargo to the faction reserves, taking it out loads it again up to capacity and reserve
// @timeout: 90
// @start: new
// @world: Altis
#include "\x\A3A_autotest\test.hpp"

private _oldFuel = server getVariable ["fuelFIA", 0];
private _oldAmmo = server getVariable ["ammoFIA", 0];
server setVariable ["fuelFIA", 0, true];
server setVariable ["ammoFIA", 0, true];
SETTLE;

// ---- Fuel truck
private _fuelTruck = createVehicle ["C_Van_01_fuel_F", [300, 300, 0], [], 0, "NONE"];
_fuelTruck allowDamage false;
private _fuelCapacity = [_fuelTruck] call A3A_fnc_fuelCargoCapacity;
ASSERT(_fuelCapacity <= 10000, "the fuel cargo capacity is capped");
ASSERT(_fuelCapacity > 0, "the test fuel truck carries fuel");
_fuelTruck setVariable ["A3A_fuelCargo", 0.5 * _fuelCapacity, true];
SETTLE;

private _fuelState = [_fuelTruck] call HR_GRG_fnc_getState;
private _unloadedFuel = [_fuelState, typeOf _fuelTruck] call A3A_fnc_garageUnloadCargo;
SETTLE;
private _want = [floor (0.5 * _fuelCapacity), 0];
ASSERT_EQ(_unloadedFuel, _want, "half a fuel cargo is unloaded");
ASSERT_EQ(server getVariable "fuelFIA", floor (0.5 * _fuelCapacity), "the fuel reached the reserve");
ASSERT_EQ(_fuelState select 0 select 1, 0, "the stored truck has an empty fuel cargo");
private _again = [_fuelState, typeOf _fuelTruck] call A3A_fnc_garageUnloadCargo;
_want = [0, 0];
ASSERT_EQ(_again, _want, "an empty truck unloads nothing");

// Taking it out: the stored state, then the load the player set
[_fuelTruck, _fuelState] call HR_GRG_fnc_setState;
SETTLE;
private _emptyLitres = [_fuelTruck] call A3A_fnc_fuelSourceLitres;
ASSERT(_emptyLitres < 1, "the truck comes out empty");
private _loaded = [_fuelTruck, 100, 0, objNull, 0] call A3A_fnc_garageLoadCargo;
SETTLE;
_want = [100, 0];
ASSERT_EQ(_loaded, _want, "100 litres are loaded");
private _litresAfter = [_fuelTruck] call A3A_fnc_fuelSourceLitres;
ASSERT(abs (_litresAfter - 100) < 1, "the truck carries the 100 litres");
ASSERT_EQ(server getVariable "fuelFIA", floor (0.5 * _fuelCapacity) - 100, "the litres came out of the reserve");

// Asking for more than the reserve holds gives what is there
private _reserveLeft = server getVariable "fuelFIA";
private _loadedAll = [_fuelTruck, 1e9, 0, objNull, 0] call A3A_fnc_garageLoadCargo;
SETTLE;
ASSERT_EQ(_loadedAll select 0, _reserveLeft min (_fuelCapacity - 100), "never more than reserve and room");

// ---- Ammo truck
private _ammoTruck = createVehicle ["B_Truck_01_ammo_F", [330, 300, 0], [], 0, "NONE"];
_ammoTruck allowDamage false;
private _ammoCapacity = [typeOf _ammoTruck, "rearm", false] call A3A_fnc_getResourceCargo;
ASSERT(_ammoCapacity > 0, "the test ammo truck has rearm points");
_ammoTruck setVariable ["A3A_rearmCargo", 600, true];
SETTLE;
private _ammoState = [_ammoTruck] call HR_GRG_fnc_getState;
private _unloadedAmmo = [_ammoState, typeOf _ammoTruck] call A3A_fnc_garageUnloadCargo;
SETTLE;
_want = [0, 600];
ASSERT_EQ(_unloadedAmmo, _want, "the rearm points are unloaded");
ASSERT_EQ(server getVariable "ammoFIA", 600, "the munitions reached the reserve");

[_ammoTruck, _ammoState] call HR_GRG_fnc_setState;
SETTLE;
ASSERT_EQ(_ammoTruck getVariable "A3A_rearmCargo", 0, "the truck comes out without rearm points");
private _loadedAmmo = [_ammoTruck, 250, 0, objNull, 0] call A3A_fnc_garageLoadCargo;
_want = [0, 0];
ASSERT_EQ(_loadedAmmo, _want, "fuel asked for an ammo truck loads nothing");
private _loadedAmmo2 = [_ammoTruck, 0, 250, objNull, 0] call A3A_fnc_garageLoadCargo;
SETTLE;
_want = [0, 250];
ASSERT_EQ(_loadedAmmo2, _want, "250 munitions are loaded");
ASSERT_EQ(_ammoTruck getVariable "A3A_rearmCargo", 250, "the truck carries 250 rearm points");
ASSERT_EQ(server getVariable "ammoFIA", 350, "the munitions came out of the reserve");
private _loadedAmmo3 = [_ammoTruck, 0, 1e9, objNull, 0] call A3A_fnc_garageLoadCargo;
ASSERT_EQ(_loadedAmmo3 select 1, 350 min (_ammoCapacity - 250), "never more than reserve and room");

// A vehicle that carries nothing is left alone
private _car = createVehicle ["I_G_Offroad_01_F", [360, 300, 0], [], 0, "NONE"];
SETTLE;
private _carState = [_car] call HR_GRG_fnc_getState;
private _unloadedCar = [_carState, typeOf _car] call A3A_fnc_garageUnloadCargo;
_want = [0, 0];
ASSERT_EQ(_unloadedCar, _want, "an offroad has nothing to unload");

{ deleteVehicle _x } forEach [_fuelTruck, _ammoTruck, _car];
server setVariable ["fuelFIA", _oldFuel, true];
server setVariable ["ammoFIA", _oldAmmo, true];

// ---- Scales: one rearm point is one munition, a box holds what it costs
private _station = A3A_faction_reb get "vehicleAmmoStation";
private _stationPoints = [_station select 0, "rearm", false] call A3A_fnc_getResourceCargo;
ASSERT_EQ(_stationPoints, _station select 1, "the ammo station holds the munitions it costs");
private _container = A3A_faction_reb get "vehicleAmmoContainer";
private _containerPoints = [_container select 0, "rearm", false] call A3A_fnc_getResourceCargo;
ASSERT_EQ(_containerPoints, _container select 1, "the ammo container holds the munitions it costs");
ASSERT(_ammoCapacity <= 2 * (_container select 1), "an ammo truck is on the scale of the ammo container");

// ---- Vanilla refuelling is off: a vehicle that went through vehicle init has no vanilla fuel cargo, but full litres
private _fuelTruck2 = createVehicle ["C_Van_01_fuel_F", [390, 300, 0], [], 0, "NONE"];
[_fuelTruck2, teamPlayer] call A3A_fnc_AIVEHinit;
SETTLE;
ASSERT_EQ(getFuelCargo _fuelTruck2, 0, "the vanilla fuel cargo is switched off");
private _fullLitres = [_fuelTruck2] call A3A_fnc_fuelSourceLitres;
ASSERT_EQ(_fullLitres, [_fuelTruck2] call A3A_fnc_fuelCargoCapacity, "an untouched fuel truck is full");
private _fraction = [_fuelTruck2] call A3A_fnc_remainingFuel;
ASSERT_EQ(_fraction, 1, "remaining fuel reads the tracked litres");
deleteVehicle _fuelTruck2;

// ---- A fuel or ammo truck bought for money arrives without cargo, a bought fuel drum keeps its litres
private _boughtFuel = createVehicle ["C_Van_01_fuel_F", [420, 300, 0], [], 0, "NONE"];
private _boughtAmmo = createVehicle ["B_Truck_01_ammo_F", [450, 300, 0], [], 0, "NONE"];
private _emptiedFuel = [_boughtFuel] call A3A_fnc_emptyCarrierCargo;
private _emptiedAmmo = [_boughtAmmo] call A3A_fnc_emptyCarrierCargo;
SETTLE;
ASSERT(_emptiedFuel, "the bought fuel truck was emptied");
ASSERT(_emptiedAmmo, "the bought ammo truck was emptied");
private _boughtLitres = [_boughtFuel] call A3A_fnc_fuelSourceLitres;
ASSERT_EQ(_boughtLitres, 0, "a bought fuel truck carries no fuel");
ASSERT_EQ(_boughtAmmo getVariable "A3A_rearmCargo", 0, "a bought ammo truck carries no rearm points");
private _drumClass2 = (A3A_faction_reb get "vehicleFuelDrum") select 0;
private _drum2 = createVehicle [_drumClass2, [480, 300, 0], [], 0, "NONE"];
private _emptiedDrum = [_drum2] call A3A_fnc_emptyCarrierCargo;
ASSERT(!_emptiedDrum, "a fuel drum bought with fuel is left alone");
private _plain = createVehicle ["I_G_Offroad_01_F", [510, 300, 0], [], 0, "NONE"];
private _emptiedPlain = [_plain] call A3A_fnc_emptyCarrierCargo;
ASSERT(!_emptiedPlain, "an ordinary car has nothing to empty");
{ deleteVehicle _x } forEach [_boughtFuel, _boughtAmmo, _drum2, _plain];
