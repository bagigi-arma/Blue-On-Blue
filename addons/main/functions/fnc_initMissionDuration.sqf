#include "..\script_component.hpp"
/*
 * Sets up the relevant event handlers for a faction's spawn area object and the total mission duration
 *
 * Arguments:
 * 0: The spawn area module <MODULE>
 * 1: Units synced to the module <ARRAY>
 * 2: Whether the module is active (when trigger-activated) <BOOLEAN>
 *
 * Return Value:
 * TRUE as a best practice
 */

params [
	["_logic", objNull, [objNull]],
	["_units", [], [[]]],
	["_activated", true, [true]]
];
TRACE_1("params",_this);

if (isServer) then {
	// Set prep times as CBA_missionTime values in seconds
	GVAR(prepPhaseEndTimes) = createHashMapFromArray [
		["WEST", (_logic getVariable ["WEST", DEFAULT_PREP_TIME]) * 60],
		["EAST", (_logic getVariable ["EAST", DEFAULT_PREP_TIME]) * 60],
		["GUER", (_logic getVariable ["GUER", DEFAULT_PREP_TIME]) * 60]
	];
	publicVariable QGVAR(prepPhaseEndTimes);

	// Set mission end time as CBA_missionTime value in seconds
	GVAR(missionEndTime) = (_logic getVariable ["MissionDuration", DEFAULT_MISSION_DURATION]) * 60;
	publicVariable QGVAR(missionEndTime);

	// Create event handlers for ending the mission, adds a small buffer to ensure all objective tasks and points were processed and synced across clients
	[LINKFUNC(endMission), [], GVAR(missionEndTime) + 5] call CBA_fnc_waitAndExecute;
};

if (hasInterface) then {
	// Create Diary Entry listing mission timings, once the server has defined those values globally
	[{!isNil QGVAR(missionEndTime) && {!isNil QGVAR(prepPhaseEndTimes)}}, {
		player createDiaryRecord ["Diary", [
			LLSTRING(missionTimeSetup_DiaryEntry_Title),
			format [
				LLSTRING(missionTimeSetup_DiaryEntry_Text),
				"<font color='#D09B43'>" + ([0] call FUNC(formatRelativeTime)) + "</font>",
				"<font color='#D09B43'>" + ([(GVAR(prepPhaseEndTimes) get "WEST") / 60] call FUNC(formatRelativeTime)) + "</font>",
				"<font color='#D09B43'>" + ([(GVAR(prepPhaseEndTimes) get "EAST") / 60] call FUNC(formatRelativeTime)) + "</font>",
				"<font color='#D09B43'>" + ([(GVAR(prepPhaseEndTimes) get "GUER") / 60] call FUNC(formatRelativeTime)) + "</font>",
				"<font color='#D09B43'>" + ([GVAR(missionEndTime) / 60] call FUNC(formatRelativeTime)) + "</font>"
			]
		]];
	}] call CBA_fnc_waitUntilAndExecute;
};

true
