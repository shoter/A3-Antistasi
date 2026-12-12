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
#define A3A_FUEL_CARGO_CAP 2000
// The same with ACE refuel, where vehicle tanks are about three times larger and fuel trucks carry 10000 L and more
#define A3A_FUEL_CARGO_CAP_ACE 6000

// ---- Fuel and munitions balance. For scale: a car tank is 10-30 L, a helicopter 250-1400 L, a plane 1000 L.
// A full rearm is about 300 munitions for an HMG car, 3000 for a tank or APC, 6000-9000 for an attack aircraft.
// Site output per income tick is in fn_initSiteUpgrades.sqf
// A new campaign starts with these reserves
#define A3A_START_FUEL 300
#define A3A_START_AMMO 1500
// Stocks found in a captured enemy site: [fuel, munitions]
#define A3A_CAPTURE_SUPPLIES_AIRPORT [600, 2000]
#define A3A_CAPTURE_SUPPLIES_OUTPOST [150, 500]
#define A3A_CAPTURE_SUPPLIES_SEAPORT [400, 300]
#define A3A_CAPTURE_SUPPLIES_SITE [100, 200]
// Mission rewards, multiplied by the mission bonus
#define A3A_REWARD_AMMO_TRUCK 1500
#define A3A_REWARD_AMMO_CONVOY 2000
#define A3A_REWARD_ARMOR_CONVOY_FUEL 300
#define A3A_REWARD_SALVAGE_FUEL 300

// Rearm points held by vehicle ammo sources, see A3A_resourceVehValues in fn_initVarServer.sqf.
// One rearm point is one munition of the faction reserve: a truck stored in the garage unloads its points 1:1, and
// the ammo station and ammo container carry exactly the munitions they cost (their template price).
// An ammo truck holds two ammo stations, about two tank rearms
#define A3A_REARM_POINTS_AMMO_TRUCK 6000
#define A3A_REARM_POINTS_DEFAULT 6000
