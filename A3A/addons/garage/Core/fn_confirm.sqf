/*
    Author: [Håkon]
    [Description]
        intermidiary between dialog EH and confim placement
        gathers and formats data used in vehicle placement

    Arguments: <nil>

    Return Value: <nil>

    Scope: Clients
    Environment: Any
    Public: No
    Dependencies:

    Example: [] call HR_GRG_fnc_confirm;

    License: APL-ND
*/
HR_GRG_SelectedVehicles params ["_catIndex", "_vehUID", "_class"];
if (_vehUID isEqualTo -1) exitWith {["STR_HR_GRG_Feedback_confirm_NullSelection"] call HR_GRG_fnc_Hint};

// Placement callback function
private _fnc_placed = {
    params ["_veh"];

    if (!isNull _veh && !HR_GRG_ServiceDisabled_Refuel) then {
        [_veh] remoteExecCall ["HR_GRG_fnc_refuelVehicleFromSources", 2];
    };
    // Antistasi: top up from the faction fuel and munitions reserves when the garage checkboxes are ticked.
    // Runs on the server after the refuel from garaged fuel sources above
    private _refuel = missionNamespace getVariable ["HR_GRG_serviceRefuel", false];
    private _rearm = missionNamespace getVariable ["HR_GRG_serviceRearm", false];
    if (!isNull _veh && {_refuel || _rearm} && {!isNil "A3A_fnc_garageServiceVehicle"}) then {
        [_veh, _refuel, _rearm, player] remoteExec ["A3A_fnc_garageServiceVehicle", 2];
    };
    // Antistasi: a fuel truck or ammo truck is stored empty, load what the player set with the garage sliders
    private _loadFuel = missionNamespace getVariable ["HR_GRG_loadFuel", 0];
    private _loadAmmo = missionNamespace getVariable ["HR_GRG_loadAmmo", 0];
    if (!isNull _veh && {_loadFuel > 0 || _loadAmmo > 0} && {!isNil "A3A_fnc_garageLoadCargo"}) then {
        [_veh, _loadFuel, _loadAmmo, player] remoteExec ["A3A_fnc_garageLoadCargo", 2];
    };
    _veh call HR_GRG_fnc_vehInit;

    private _fnc = if (!isNull _veh) then {"HR_GRG_fnc_removeFromPool"} else {"HR_GRG_fnc_releaseAllVehicles"};
    [clientOwner, player, _fnc] remoteExecCall ["HR_GRG_fnc_execForGarageUsers", 2]; //run code on server as HR_GRG_Users is maintained ONLY on the server
};

//get mounts state
HR_GRG_Mounts apply {
    private _static = (HR_GRG_Vehicles#HR_GRG_STATICINDEX) get (_x#1);
    _x pushBack (_static#4);
    _x
};

[
    _class
    , _fnc_placed
    , {[false]}
    , []
    , HR_GRG_Mounts
    , if (
            HR_GRG_Pylons_Enabled //Pylon editing enabled
            && { HR_GRG_hasAmmoSource } //or ammo source registered
    ) then {HR_GRG_Pylons} else {nil}
    , HR_GRG_previewVehState
] call HR_GRG_fnc_confirmPlacement;
closeDialog 2;
