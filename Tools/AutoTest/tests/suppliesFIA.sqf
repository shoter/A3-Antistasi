// @description: Faction fuel and munitions start with the starting reserves, add up, round to whole numbers and never drop below zero
// @timeout: 60
// @start: new
// @world: Altis
#include "\x\A3A_autotest\test.hpp"

private _oldFuel = server getVariable ["fuelFIA", -1];
private _oldAmmo = server getVariable ["ammoFIA", -1];
ASSERT_EQ(_oldFuel, 300, "a new campaign starts with 300 L of fuel");
ASSERT_EQ(_oldAmmo, 1500, "a new campaign starts with 1500 munitions");
// The rest counts from empty reserves
server setVariable ["fuelFIA", 0, true];
server setVariable ["ammoFIA", 0, true];
SETTLE;

private _added = [500, 40] call A3A_fnc_suppliesFIA;
private _want = [500, 40];
ASSERT_EQ(_added, _want, "adding returns the new reserves");
SETTLE;
ASSERT_EQ(server getVariable "fuelFIA", 500, "fuel added");
ASSERT_EQ(server getVariable "ammoFIA", 40, "munitions added");

// One reserve at a time, fractions round to whole numbers
private _spent = [-120.4, 0] call A3A_fnc_suppliesFIA;
_want = [380, 40];
ASSERT_EQ(_spent, _want, "spending fuel leaves the munitions alone");
SETTLE;
ASSERT_EQ(server getVariable "fuelFIA", 380, "fuel spent");

// Spending more than there is stops at zero
private _drained = [-1000, -1000] call A3A_fnc_suppliesFIA;
_want = [0, 0];
ASSERT_EQ(_drained, _want, "reserves stop at zero");
SETTLE;
ASSERT_EQ(server getVariable "fuelFIA", 0, "fuel not negative");
ASSERT_EQ(server getVariable "ammoFIA", 0, "munitions not negative");

// Restore
server setVariable ["fuelFIA", _oldFuel max 0, true];
server setVariable ["ammoFIA", _oldAmmo max 0, true];

// Display text: whole number below 10 000, then k, then m from 10 000 000
private _t0 = [0] call A3A_fnc_suppliesFormat;
ASSERT_EQ(_t0, "0", "format 0");
private _t1 = [9999] call A3A_fnc_suppliesFormat;
ASSERT_EQ(_t1, "9999", "format 9999");
private _t2 = [10000] call A3A_fnc_suppliesFormat;
ASSERT_EQ(_t2, "10k", "format 10000");
private _t3 = [12500] call A3A_fnc_suppliesFormat;
ASSERT_EQ(_t3, "12.5k", "format 12500");
private _t4 = [12999] call A3A_fnc_suppliesFormat;
ASSERT_EQ(_t4, "12.9k", "format 12999");
private _t5 = [9999999] call A3A_fnc_suppliesFormat;
ASSERT_EQ(_t5, "9999.9k", "format 9999999");
private _t6 = [10000000] call A3A_fnc_suppliesFormat;
ASSERT_EQ(_t6, "10m", "format 10000000");
private _t7 = [12340000] call A3A_fnc_suppliesFormat;
ASSERT_EQ(_t7, "12.3m", "format 12340000");
