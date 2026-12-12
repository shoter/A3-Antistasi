// @description: A resource site set to fuel or munitions fills the reserve by its level and adds no cash, cash stays the default
// @timeout: 60
// @start: new
// @world: Altis
#include "\x\A3A_autotest\test.hpp"

private _res = resourcesX select { !(_x in destroyedSites) } select 0;
private _oldSide = sidesX getVariable [_res, sideUnknown];
private _oldLevel = [_res, false] call A3A_fnc_siteLevel;
private _oldFuel = server getVariable ["fuelFIA", 0];
private _oldAmmo = server getVariable ["ammoFIA", 0];
private _rebelBefore = { sidesX getVariable [_x, sideUnknown] == teamPlayer } count resourcesX;
ASSERT_EQ(_rebelBefore, 0, "no rebel resource site on a new campaign");

// Not broadcast: only the server reads it here, and a broadcast would echo (see SETTLE in the README)
sidesX setVariable [_res, teamPlayer];
[_res, 0, false] call A3A_fnc_siteLevelSet;

// Cash is the default and pays into the income
private _mode0 = [_res] call A3A_fnc_resourceProduction;
ASSERT_EQ(_mode0, "cash", "a site produces cash by default");
private _cashIncome = ([] call A3A_fnc_siteUpgradeIncome) select 0;
ASSERT_EQ(_cashIncome, A3A_rebelCashResMult, "a cash site pays its part of the income");
private _tick0 = [] call A3A_fnc_resourceProductionTick;
private _want = [0, 0];
ASSERT_EQ(_tick0, _want, "a cash site makes no fuel or munitions");

// Fuel: the level's amount, and no cash
A3A_resourceProduction set [_res, "fuel"];
private _fuelIncome = ([] call A3A_fnc_siteUpgradeIncome) select 0;
ASSERT_EQ(_fuelIncome, 0, "a fuel site pays no cash");
private _tick1 = [] call A3A_fnc_resourceProductionTick;
_want = [A3A_resourceFuelPerLevel select 0, 0];
ASSERT_EQ(_tick1, _want, "a level 0 fuel site makes the level 0 amount");
SETTLE;
ASSERT_EQ(server getVariable "fuelFIA", _oldFuel + (A3A_resourceFuelPerLevel select 0), "fuel reached the reserve");

[_res, 3, false] call A3A_fnc_siteLevelSet;
private _tick2 = [] call A3A_fnc_resourceProductionTick;
_want = [A3A_resourceFuelPerLevel select 3, 0];
ASSERT_EQ(_tick2, _want, "a level 3 fuel site makes the level 3 amount");

// Munitions
A3A_resourceProduction set [_res, "ammo"];
private _tick3 = [] call A3A_fnc_resourceProductionTick;
_want = [0, A3A_resourceAmmoPerLevel select 3];
ASSERT_EQ(_tick3, _want, "a level 3 munitions site makes the level 3 amount");

// A destroyed site makes nothing
destroyedSites pushBack _res;
private _tick4 = [] call A3A_fnc_resourceProductionTick;
_want = [0, 0];
ASSERT_EQ(_tick4, _want, "a destroyed site makes nothing");
destroyedSites deleteAt (destroyedSites find _res);

// Output table and the cash formula
private _cash2 = ["cash", 2] call A3A_fnc_resourceOutput;
ASSERT_EQ(_cash2, round (A3A_rebelCashResMult * 1.2), "cash output at level 2");
ASSERT_EQ(count A3A_resourceFuelPerLevel, A3A_siteUpgradeMaxLevel + 1, "fuel table has every level");
ASSERT_EQ(count A3A_resourceAmmoPerLevel, A3A_siteUpgradeMaxLevel + 1, "munitions table has every level");

// Only the commander may change a site, there is none on the test server
private _set = [_res, "fuel", objNull] call A3A_fnc_resourceProductionSet;
ASSERT(!_set, "a change without the commander is refused");
private _modeAfter = [_res] call A3A_fnc_resourceProduction;
ASSERT_EQ(_modeAfter, "ammo", "a refused change leaves the site alone");

// Income report line
private _report = [1, 100, 0, 0, 0, false, "", 0, 170, 17] call A3A_fnc_incomeReportText;
private _line = format [localize "STR_A3A_fn_resourceProduction_report", "170", "17"];
ASSERT(_line in _report, "the income report names the fuel and munitions made");
private _plain = [1, 100, 0, 0, 0, false, "", 0] call A3A_fnc_incomeReportText;
ASSERT(!("170" in _plain), "no production line without production");

// Restore
A3A_resourceProduction deleteAt _res;
publicVariable "A3A_resourceProduction";
[_res, _oldLevel, false] call A3A_fnc_siteLevelSet;
sidesX setVariable [_res, _oldSide];
SETTLE;
server setVariable ["fuelFIA", _oldFuel, true];
server setVariable ["ammoFIA", _oldAmmo, true];
