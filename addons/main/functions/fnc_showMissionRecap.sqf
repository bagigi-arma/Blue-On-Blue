#include "..\script_component.hpp"
#include "\a3\ui_f\hpp\defineDIKCodes.inc"
/*
 * Builds the mission recap on the local client from the published faction scores
 * and the client's current allPlayers snapshot.
 *
 * Arguments:
 * 0: Time in seconds before the recap is closed <NUMBER>
 *
 * Return Value:
 * None
 */

params [["_duration", MISSION_RECAP_DURATION, [0]]];

if (!hasInterface) exitWith {};

player enableSimulation false;

[_duration] spawn {
	params ["_duration"];

	private _waitStarted = CBA_missionTime;
	waitUntil {
		uiSleep 0.1;
		!isNil QGVAR(factionPoints) || {CBA_missionTime - _waitStarted > 10}
	};

	if (!createDialog QGVAR(missionRecap)) exitWith {
		WARNING("Could not create mission recap dialog");
	};

	private _display = findDisplay MISSION_RECAP_DISPLAY_ID;
	if (isNull _display) exitWith {};

	// Intercept ESC key to prevent closing the dialog prematurely
	_display displayAddEventHandler ["KeyDown", {
		_this select 1 == DIK_ESCAPE
	}];

	private _columns = [
		["WEST", 44210, 44211, 44212, 44213, 44214, localize "$STR_WEST"],
		["EAST", 44220, 44221, 44222, 44223, 44224, localize "$STR_EAST"],
		["GUER", 44230, 44231, 44232, 44233, 44234, localize "$STR_GUERRILA"]
	];

	private _factionPoints = GVAR(factionPoints);

	// Create hashmap of surviving players for each faction
	private _survivors = createHashMapFromArray [["WEST", []], ["EAST", []], ["GUER", []]];
	{
		if (alive _x) then {
			private _survivorSide = str side group _x;
			(_survivors get _survivorSide) pushBack (name _x);
		};
	} forEach allPlayers;

	{
		_x params ["_side", "_headerIdc", "_scoreIdc", "_objectivesIdc", "_survivorSummaryIdc", "_survivorsIdc", "_displayName"];

		private _scoreList = _factionPoints getOrDefault [_side, []];
		private _points = 0;
		{ _points = _points + (_x select 1); } forEach _scoreList;

		(_display displayCtrl _headerIdc) ctrlSetText _displayName;
		(_display displayCtrl _scoreIdc) ctrlSetText (format [LLSTRING(missionRecap_ObjectiveScore), _points]);

		private _objectivesControl = _display displayCtrl _objectivesIdc;
		lbClear _objectivesControl;
		{
			_x params ["_taskName", "_pointsMade", "_pointsTotal"];
			_objectivesControl lbAdd (format ["%1 (%2/%3)", _taskName, _pointsMade, _pointsTotal]);
		} forEach _scoreList;

		private _survivorNames = _survivors get _side;
		_survivorNames = _survivorNames call BIS_fnc_sortAlphabetically;
		(_display displayCtrl _survivorSummaryIdc) ctrlSetText format [LLSTRING(missionRecap_Survivors), count _survivorNames];

		private _survivorsControl = _display displayCtrl _survivorsIdc;
		lbClear _survivorsControl;
		{ _survivorsControl lbAdd _x; } forEach _survivorNames;
	} forEach _columns;

	// Set up PFH to keep updating the countdown until endMission is called
	private _recapEndTime = CBA_missionTime + _duration;
	[{
		params ["_args", "_pfhId"];
		_args params ["_display", "_endTime"];

		if (isNull _display) exitWith {
			_pfhId call CBA_fnc_removePerFrameHandler;
		};

		private _remaining = 0 max (ceil (_endTime - CBA_missionTime));
		private _minutes = floor (_remaining / 60);
		private _seconds = _remaining % 60;

		(_display displayCtrl 44001) ctrlSetText format [
			LLSTRING(missionRecap_EndMissionCountdown),
			[_minutes, 2] call CBA_fnc_formatNumber,
			[_seconds, 2] call CBA_fnc_formatNumber
		];
	}, 0.05, [_display, _recapEndTime]] call CBA_fnc_addPerFrameHandler;

	[{
		params ["_display"];
		if (!isNull _display) then {
			_display closeDisplay 2;
		};
	}, [_display], _duration] call CBA_fnc_waitAndExecute;
};
