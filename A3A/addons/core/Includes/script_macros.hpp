#include "script_macros_common.hpp"

#undef PREP
#undef PREPSUB
#define PREP(fncName) FUNC(fncName) = compile preprocessFileLineNumbers QPATHTOF(functions\DOUBLES(fn,fncName).sqf)
#define PREPSUB(folder,fncName) FUNC(fncName) = compile preprocessFileLineNumbers QPATHTOF(folder\DOUBLES(fn,fncName).sqf)

#undef VARDEF
#define VARDEF(Var, Def) (if (isNil #Var) then {Def} else {Var})

#define ADDONLOADED(addon) EADDONLOADED(A3A,addon)
#define EADDONLOADED(prefix,addon)(isClass (configFile/QUOTE(CfgPatches)/QDOUBLES(prefix,addon)))

// Ammo points charged per magazine price for vehicle rearming, shared by the rearm dialog and the garrison resupply trucks
#define A3A_REARM_PRICE_MUL 0.2
// A vehicle this close to the HQ can be rearmed and refuelled from the faction reserves (A3A_fnc_serviceSupplySource)
#define A3A_HQ_SERVICE_RANGE 100
// Most litres a fuel carrier holds without ACE, vanilla fuel trucks have a practically endless cargo (A3A_fnc_fuelCargoCapacity)
#define A3A_FUEL_CARGO_CAP 10000

// Rearm points held by vehicle ammo sources, see A3A_resourceVehValues in fn_initVarServer.sqf.
// One rearm point is one munition of the faction reserve: a truck stored in the garage unloads its points 1:1, and
// the ammo station and ammo container carry exactly the munitions they cost (their template price).
// Truck values are placeholders on the scale of the ammo container (12000)
#define A3A_REARM_POINTS_AMMO_TRUCK 24000
#define A3A_REARM_POINTS_DEFAULT 12000
