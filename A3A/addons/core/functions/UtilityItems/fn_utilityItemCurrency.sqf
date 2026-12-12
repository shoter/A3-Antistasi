/*
Maintainer: Shoter
    What a buyable item is paid with: "money" (the default), "fuel" or "ammo".
    Fuel and munitions come from the faction reserves (A3A_fnc_suppliesFIA).

Arguments:
    <STRING> Item classname

Return Value:
    <STRING> "money", "fuel" or "ammo"

Scope: Any
Environment: Any
Public: No
Dependencies:
    <HASHMAP> A3A_utilityItemHM

Example:
    private _currency = [typeOf _item] call A3A_fnc_utilityItemCurrency;
*/
params [["_class", "", [""]]];

(A3A_utilityItemHM getOrDefault [_class, []]) param [5, "money"];
