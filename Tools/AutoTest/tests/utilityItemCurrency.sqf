// @description: Ammo station and ammo container cost munitions, the fuel drum and fuel tank cost fuel, everything else money
// @timeout: 30
// @start: new
// @world: Altis
#include "\x\A3A_autotest\test.hpp"

private _drum = (A3A_faction_reb get "vehicleFuelDrum") select 0;
private _tank = (A3A_faction_reb get "vehicleFuelTank") select 0;
private _station = (A3A_faction_reb get "vehicleAmmoStation") select 0;
private _container = (A3A_faction_reb get "vehicleAmmoContainer") select 0;

private _drumCurrency = [_drum] call A3A_fnc_utilityItemCurrency;
ASSERT_EQ(_drumCurrency, "fuel", "the fuel drum costs fuel");
private _stationCurrency = [_station] call A3A_fnc_utilityItemCurrency;
ASSERT_EQ(_stationCurrency, "ammo", "the ammo station costs munitions");
private _containerCurrency = [_container] call A3A_fnc_utilityItemCurrency;
ASSERT_EQ(_containerCurrency, "ammo", "the ammo container costs munitions");
private _tankCurrency = [_tank] call A3A_fnc_utilityItemCurrency;
ASSERT_EQ(_tankCurrency, "fuel", "the fuel tank costs fuel");
private _unknownCurrency = ["NoSuchClass"] call A3A_fnc_utilityItemCurrency;
ASSERT_EQ(_unknownCurrency, "money", "an unknown class falls back to money");

private _stationPrice = (A3A_utilityItemHM get _station) select 1;
ASSERT_EQ(_stationPrice, 3000, "the ammo station costs 3000 munitions");
private _containerPrice = (A3A_utilityItemHM get _container) select 1;
ASSERT_EQ(_containerPrice, 12000, "the ammo container costs 12000 munitions");

// Every other buyable item is paid with money
private _others = A3A_utilityItemList - [_drum, _tank, _station, _container];
private _notMoney = _others select { [_x] call A3A_fnc_utilityItemCurrency != "money" };
private _none = [];
ASSERT_EQ(_notMoney, _none, "no other item is priced in fuel or munitions");
