/*
Maintainer: Shoter
    Short display text for a faction fuel or munitions amount.
    Below 10 000 the whole number, from 10 000 in thousands with "k", from 10 000 000 in millions with "m".
    Thousands and millions keep one decimal, cut off (not rounded up), and drop it when it is zero.

Arguments:
    <NUMBER> Amount

Return Value:
    <STRING> For example "9999", "10k", "12.5k", "9999.9k", "10m", "12.3m"

Scope: Any
Environment: Any
Public: Yes

Example:
    [server getVariable ["fuelFIA", 0]] call A3A_fnc_suppliesFormat;
*/
params [["_amount", 0, [0]]];

if (_amount < 1e4) exitWith { (round _amount) toFixed 0 };

private _divisor = [1e3, 1e6] select (_amount >= 1e7);
private _tenths = floor (_amount / _divisor * 10);
private _text = if (_tenths % 10 == 0) then { (_tenths / 10) toFixed 0 } else { (_tenths / 10) toFixed 1 };
_text + (["k", "m"] select (_amount >= 1e7))
