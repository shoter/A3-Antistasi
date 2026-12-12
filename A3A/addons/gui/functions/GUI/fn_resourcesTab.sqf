/*
Maintainer: Shoter
    Handles the Resources subtab of the Commander tab in the Battle Menu (main dialog), opened by its Resources button.

    One view: a row per rebel-held resource site with its level, what it makes per income tick, and three buttons
    (Cash, Fuel, Munitions) that set what it produces. The button of the current product is the disabled, highlighted one.
    Under the rows: the totals of one income tick, and the table of what a site makes at each level.
    Without a rebel-held resource site ResourcesEmpty replaces the rows.

    A click changes the local copy of A3A_resourceProduction right away and asks the server, which broadcasts the
    hashmap again whether it accepts or refuses, so the page redraws once more a moment later.

Arguments:
    <STRING> Mode: "update", "setMode" or "back"
    <ARRAY<ANY>> Params, "setMode" takes [<STRING> resource marker, <STRING> "cash", "fuel" or "ammo"]

Return Value:
    Nothing

Scope: Clients, Local Arguments, Local Effect
Environment: Unscheduled
Public: No
Dependencies:
    A3A_resourceProduction, A3A_resourceProductionModes, A3A_siteUpgradeMaxLevel,
    A3A_fnc_resourceProduction, A3A_fnc_resourceOutput, A3A_fnc_resourceProductionSet, A3A_fnc_siteLevel,
    A3A_fnc_siteName, A3A_fnc_suppliesFormat

Example:
    ["update"] call A3A_GUI_fnc_resourcesTab;

License: APL-ND
*/

#include "..\..\dialogues\ids.inc"
#include "..\..\dialogues\defines.hpp"
#include "..\..\dialogues\textures.inc"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_mode", "update"], ["_params", []]];

private _display = findDisplay A3A_IDD_MAINDIALOG;
if (isNull _display) exitWith {};
private _tab = _display displayCtrl A3A_IDC_RESOURCESTAB;
private _rowsGroup = _display displayCtrl A3A_IDC_RESOURCESROWSGROUP;
private _listEmpty = _display displayCtrl A3A_IDC_RESOURCESEMPTY;
private _totalsText = _display displayCtrl A3A_IDC_RESOURCESTOTALS;
private _tableGroup = _display displayCtrl A3A_IDC_RESOURCESTABLEGROUP;

// "Fuel +170 L", "Munitions +17", "Cash +1250"
private _fnc_outputText = {
    params ["_productMode", "_amount"];
    format [localize format ["STR_antistasi_dialogs_main_resources_output_%1", _productMode], [_amount] call A3A_fnc_suppliesFormat];
};

switch (_mode) do
{
    case ("update"):
    {
        // Rows and table cells are rebuilt every time, the old ones are deleted first
        { ctrlDelete _x } forEach (_rowsGroup getVariable ["rowControls", []]);
        { ctrlDelete _x } forEach (_tableGroup getVariable ["cellControls", []]);
        private _rowControls = [];
        private _cellControls = [];

        private _sites = resourcesX select { sidesX getVariable [_x, sideUnknown] == teamPlayer };
        _sites = _sites apply { [[_x] call A3A_fnc_siteName, _x] };
        _sites sort true;

        _rowsGroup ctrlShow (_sites isNotEqualTo []);
        _listEmpty ctrlShow (_sites isEqualTo []);
        _listEmpty ctrlSetStructuredText parseText format ["<t size='0.9'>%1</t>", localize "STR_antistasi_dialogs_main_resources_empty"];

        private _isBoss = player isEqualTo theBoss;
        private _totals = createHashMapFromArray [["cash", 0], ["fuel", 0], ["ammo", 0]];
        {
            _x params ["_siteName", "_marker"];
            private _level = [_marker, false] call A3A_fnc_siteLevel;
            private _destroyed = _marker in destroyedSites;
            private _current = [_marker] call A3A_fnc_resourceProduction;
            private _amount = [_current, _level] call A3A_fnc_resourceOutput;
            if (!_destroyed) then { _totals set [_current, (_totals get _current) + _amount] };

            // Row: 140 x 8 inside ResourcesRowsGroup, 9 apart. Offsets match the captions of ResourcesTab
            private _row = _display ctrlCreate ["A3A_ControlsGroupNoScrollbars", -1, _rowsGroup];
            _row ctrlSetPosition [0, _forEachIndex * 9 * GRID_H, 140 * GRID_W, 8 * GRID_H];
            _row ctrlCommit 0;
            _rowControls pushBack _row;

            private _background = _display ctrlCreate ["A3A_Background", -1, _row];
            _background ctrlSetPosition [0, 0, 140 * GRID_W, 8 * GRID_H];
            _background ctrlCommit 0;

            private _nameText = _display ctrlCreate ["A3A_Text", -1, _row];
            _nameText ctrlSetPosition [1 * GRID_W, 0, 44 * GRID_W, 8 * GRID_H];
            _nameText ctrlSetText _siteName;
            _nameText ctrlCommit 0;

            private _levelText = _display ctrlCreate ["A3A_Text", -1, _row];
            _levelText ctrlSetPosition [46 * GRID_W, 0, 12 * GRID_W, 8 * GRID_H];
            _levelText ctrlSetText format ["%1 / %2", _level, A3A_siteUpgradeMaxLevel];
            _levelText ctrlCommit 0;

            // A destroyed site makes nothing until it is rebuilt
            private _outputText = _display ctrlCreate ["A3A_Text", -1, _row];
            _outputText ctrlSetPosition [58 * GRID_W, 0, 29 * GRID_W, 8 * GRID_H];
            _outputText ctrlSetText ([[_current, _amount] call _fnc_outputText, localize "STR_antistasi_dialogs_main_resources_destroyed"] select _destroyed);
            if (_destroyed) then { _outputText ctrlSetTextColor A3A_COLOR_TEXT_DARKER_SQF };
            _outputText ctrlCommit 0;

            // Product buttons, x 88, 105 and 122 of the row. A3A_ButtonRadio: the disabled one is the current product
            {
                private _productMode = _x;
                private _button = _display ctrlCreate ["A3A_ButtonRadio", -1, _row];
                _button ctrlSetPosition [(88 + 17 * _forEachIndex) * GRID_W, 1 * GRID_H, 16 * GRID_W, 6 * GRID_H];
                _button ctrlSetText localize format ["STR_antistasi_dialogs_main_resources_mode_%1", _productMode];
                _button setVariable ["marker", _marker];
                _button setVariable ["productMode", _productMode];
                _button ctrlAddEventHandler ["ButtonClick", {
                    params ["_control"];
                    ["setMode", [_control getVariable ["marker", ""], _control getVariable ["productMode", "cash"]]] call FUNC(resourcesTab);
                }];
                // Sub-commanders can look at the page, only the commander's buttons work
                _button ctrlEnable (_isBoss and {_productMode != _current});
                _button ctrlSetTooltip (if (_productMode == _current) then {
                    localize "STR_antistasi_dialogs_main_resources_current_tooltip"
                } else {
                    format [localize "STR_antistasi_dialogs_main_resources_switch_tooltip", _siteName, [_productMode, [_productMode, _level] call A3A_fnc_resourceOutput] call _fnc_outputText]
                });
                // Not the current product and not clickable (sub-commander): dimmed like any disabled button
                if (!_isBoss and {_productMode != _current}) then { _button ctrlSetFade 0.6 };
                _button ctrlCommit 0;
            } forEach A3A_resourceProductionModes;
        } forEach _sites;
        _rowsGroup setVariable ["rowControls", _rowControls];

        _totalsText ctrlSetStructuredText parseText format [
            localize "STR_antistasi_dialogs_main_resources_totals",
            [_totals get "cash"] call A3A_fnc_suppliesFormat,
            [_totals get "fuel"] call A3A_fnc_suppliesFormat,
            [_totals get "ammo"] call A3A_fnc_suppliesFormat
        ];

        // Output table: a caption column 30 wide, then one column 12 wide per level. Rows 3.4 apart
        private _fnc_cell = {
            params ["_column", "_line", "_text"];
            private _cell = _display ctrlCreate ["A3A_Text_Small", -1, _tableGroup];
            private _left = if (_column < 0) then { 1 } else { 31 + 12 * _column };
            _cell ctrlSetPosition [_left * GRID_W, _line * 3.4 * GRID_H, ([12, 30] select (_column < 0)) * GRID_W, 3.4 * GRID_H];
            _cell ctrlSetText _text;
            _cell ctrlCommit 0;
            _cellControls pushBack _cell;
        };
        [-1, 0, localize "STR_antistasi_dialogs_main_resources_table_level"] call _fnc_cell;
        for "_level" from 0 to A3A_siteUpgradeMaxLevel do { [_level, 0, str _level] call _fnc_cell };
        {
            private _productMode = _x;
            private _line = _forEachIndex + 1;
            [-1, _line, localize format ["STR_antistasi_dialogs_main_resources_table_%1", _productMode]] call _fnc_cell;
            for "_level" from 0 to A3A_siteUpgradeMaxLevel do {
                [_level, _line, [[_productMode, _level] call A3A_fnc_resourceOutput] call A3A_fnc_suppliesFormat] call _fnc_cell;
            };
        } forEach A3A_resourceProductionModes;
        _tableGroup setVariable ["cellControls", _cellControls];
    };

    case ("setMode"):
    {
        _params params [["_marker", "", [""]], ["_productMode", "cash", [""]]];
        if (_marker == "" or {player isNotEqualTo theBoss}) exitWith {};
        // Local copy first so the page answers at once, the server's broadcast replaces it
        if (_productMode == "cash") then { A3A_resourceProduction deleteAt _marker } else { A3A_resourceProduction set [_marker, _productMode] };
        [_marker, _productMode, player] remoteExecCall ["A3A_fnc_resourceProductionSet", 2];
        ["update"] call FUNC(resourcesTab);
        [] spawn {
            sleep 1;
            private _display = findDisplay A3A_IDD_MAINDIALOG;
            if (isNull _display) exitWith {};
            if !(ctrlShown (_display displayCtrl A3A_IDC_RESOURCESTAB)) exitWith {};
            ["update"] call FUNC(resourcesTab);
        };
    };

    case ("back"):
    {
        ["switchTab", ["commander"]] call FUNC(mainDialog);
    };

    default
    {
        // Log error if attempting to call a mode that doesn't exist
        Error_1("Resources tab mode does not exist: %1", _mode);
    };
};
