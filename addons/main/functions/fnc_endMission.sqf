#include "..\script_component.hpp"
/*
 * Called by waitAndExecute when the mission end time is reached. Publishes the final scores, asks clients to build their local recap, and ends the mission after the configured recap duration.
 *
 * Return Value:
 * None
 */

if (!isServer) exitWith {};

publicVariable QGVAR(factionPoints);
[QGVAR(showMissionRecap), [MISSION_RECAP_DURATION]] call CBA_fnc_globalEvent;

[{
	["end1", true, 0] remoteExecCall ["BIS_fnc_endMission", 0];
}, [], MISSION_RECAP_DURATION] call CBA_fnc_waitAndExecute;
