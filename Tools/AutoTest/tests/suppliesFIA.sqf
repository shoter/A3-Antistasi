// @description: Faction fuel and munitions start at zero, add up, round to whole numbers and never drop below zero
// @timeout: 60
// @start: new
// @world: Altis
#include "\x\A3A_autotest\test.hpp"

private _oldFuel = server getVariable ["fuelFIA", -1];
private _oldAmmo = server getVariable ["ammoFIA", -1];
ASSERT_EQ(_oldFuel, 0, "fuel starts at 0 on a new campaign");
ASSERT_EQ(_oldAmmo, 0, "munitions start at 0 on a new campaign");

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
