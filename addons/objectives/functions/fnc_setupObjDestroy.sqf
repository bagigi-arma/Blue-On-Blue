#include "..\script_component.hpp"
/*
 * Sets up the destroy object/unit objective.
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

// Get all module parameters
private _taskTitle = _logic getVariable ["TaskTitle", ""];
private _taskDescription = [
	LSTRING(objectiveCommon_TaskDescriptionWrapper),
	_logic getVariable ["TaskDescription", ""]
];
private _objectiveTime = (_logic getVariable ["Time", 60]) * 60;
private _objectiveSide = (_logic getVariable ["ObjectiveSide", 1]) call BIS_fnc_sideType;
private _pointsAwarded = _logic getVariable ["PointsAwarded", 3];
private _taskPositionOption = _logic getVariable ["TaskPosition", 1];

private _objectiveSideProtect = _logic getVariable ["ObjectiveSideProtect", 0];
private _taskTitleProtect = _logic getVariable ["TaskTitleProtect", ""];
private _taskDescriptionProtect = [
	LSTRING(objectiveCommon_TaskDescriptionWrapper),
	_logic getVariable ["TaskDescriptionProtect", ""]
];
private _pointsAwardedProtect = _logic getVariable ["PointsAwardedProtect", 3];

// Add points and time information to the task description
private _taskDescriptionPointsTimeSuffix = [
	"<font color='#D09B43'>" + (str _pointsAwarded) + "</font>",
	"<font color='#D09B43'>" + ([_objectiveTime / 60] call EFUNC(main,formatRelativeTime)) + "</font>"
];
_taskDescription append _taskDescriptionPointsTimeSuffix;
_taskDescriptionProtect append _taskDescriptionPointsTimeSuffix;

// Create a task for each synced unit
private _baseTaskId = "obj" + (((str _logic) splitString ":") select 1);
{
	private _unit = _x;
	private _taskId = format ["%1_%2", _baseTaskId, _forEachIndex];
	private _taskPosition = switch (_taskPositionOption) do {
		case 0: { objNull }; // Unknown
		case 1: { position _logic }; // ModulePosition
		case 2: { [_unit, true] }; // FollowsTarget
	};
	private _taskIcon = ["destroy", "kill"] select (_unit isKindOf "CAManBase");

	// Create Task
	[_objectiveSide, _taskId, [_taskDescription, _taskTitle, ""], _taskPosition, "CREATED", -1, false, _taskIcon] call BIS_fnc_taskCreate;

	// Wait until the objective time is reached and then check if the unit is alive or destroyed
	[{
		params ["_taskId", "_taskTitle", "_unit", "_objectiveTime", "_objectiveSide", "_pointsAwarded"];
		private _pointsRecord = EGVAR(main,factionPoints) get (str _objectiveSide);
		if !(alive _unit) then {
			[_taskId, "SUCCEEDED"] call BIS_fnc_taskSetState;
			_pointsRecord pushBack [_taskTitle, _pointsAwarded, _pointsAwarded];
		} else {
			[_taskId, "FAILED"] call BIS_fnc_taskSetState;
			_pointsRecord pushBack [_taskTitle, 0, _pointsAwarded];
		};
		publicVariable QEGVAR(main,factionPoints);
	}, [_taskId, _taskTitle, _unit, _objectiveTime, _objectiveSide, _pointsAwarded], (_objectiveTime - CBA_missionTime)] call CBA_fnc_waitAndExecute;

	// If a protecting side is specified, generate an inverse task for it on the same target
	if ((_objectiveSideProtect != -1) && {_objectiveSideProtect != [_objectiveSide] call BIS_fnc_sideID}) then {
		private _taskIdProtect = _taskId + "_p";
		_objectiveSideProtect = _objectiveSideProtect call BIS_fnc_sideType;

		// Create Inverse protection Task
		[_objectiveSideProtect, _taskIdProtect, [_taskDescriptionProtect, _taskTitleProtect, ""], _taskPosition, "CREATED", -1, false, "defend"] call BIS_fnc_taskCreate;

		[{
			params ["_taskId", "_taskTitle", "_unit", "_objectiveTime", "_objectiveSide", "_pointsAwarded"];
			private _pointsRecord = EGVAR(main,factionPoints) get (str _objectiveSide);
			if (alive _unit) then {
				[_taskId, "SUCCEEDED"] call BIS_fnc_taskSetState;
				_pointsRecord pushBack [_taskTitle, _pointsAwarded, _pointsAwarded];
			} else {
				[_taskId, "FAILED"] call BIS_fnc_taskSetState;
				_pointsRecord pushBack [_taskTitle, 0, _pointsAwarded];
			};
			publicVariable QEGVAR(main,factionPoints);
		}, [_taskIdProtect, _taskTitleProtect, _unit, _objectiveTime, _objectiveSideProtect, _pointsAwarded], (_objectiveTime - CBA_missionTime)] call CBA_fnc_waitAndExecute;
	};
} forEach _units;

true
