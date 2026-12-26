#include "script_component.hpp"

// Custom CBA Events
[QGVAR(notificationEvent), {
	params ["_text", ["_skippable", false]];
	[[_text, 1, [1, 1, 1, 1]], _skippable] call CBA_fnc_notify;
}] call CBA_fnc_addEventHandler;
[QGVAR(showMissionRecap), LINKFUNC(showMissionRecap)] call CBA_fnc_addEventHandler;

if (hasInterface) then {
	// Set up global variables for players
	GVAR(nextOutsideSpawnAreaHintTime) = 0;
	// TODO: Set up tracking of errors in mission file, to give out a clear list of missing things to the editor loading the scenario
	//GVAR(missingThings) = [];
};

if (isServer) then {
	GVAR(factionPoints) = createHashMapFromArray [
		// Each faction lists an array of tasks that were assigned to it, in the format ["taskName", pointsMade, pointsTotal]
		["WEST", []],
		["EAST", []],
		["GUER", []]
	];
	GVAR(sideLeaders) = createHashMapFromArray [
		["WEST", objNull],
		["EAST", objNull],
		["GUER", objNull]
	];
};
