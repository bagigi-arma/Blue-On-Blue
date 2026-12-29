#include "..\script_component.hpp"
/*
 * Sets up the relevant event handlers for the capture objective.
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

private _moduleNumberStr = ((str _logic) splitString ":") select 1;

// Get all module parameters
private _taskTitle = _logic getVariable ["TaskTitle", ""];
private _taskDescription = [
	LSTRING(objectiveCapture_TaskDescriptionWrapper_ParentTask),
	_logic getVariable ["TaskDescription", ""]
];
private _objectiveTime = (_logic getVariable ["Time", 60]) * 60;
private _objectiveSide = (_logic getVariable ["ObjectiveSide", 1]) call BIS_fnc_sideType;
private _pointsAwarded = _logic getVariable ["PointsAwarded", 3];
private _taskPositionOption = _logic getVariable ["TaskPosition", 1];

// Add points and time information to the task description
_taskDescription append [
	"<font color='#D09B43'>" + (str _pointsAwarded) + "</font>",
	"<font color='#D09B43'>" + ([_objectiveTime / 60] call EFUNC(main,formatRelativeTime)) + "</font>"
];

private _areaPos = getPosATL _logic;

// Create capture area marker
if (_logic getVariable ["MarkCaptureArea", true]) then {
	private _moduleArea = _logic getVariable ["objectArea", nil];
	_moduleArea params ["_a", "_b", "_angle", "_isRectangle"];
	private _markerBaseName = format ["taskArea_%1", _moduleNumberStr];
	private _areaMarker = createMarkerLocal [_markerBaseName + "_area", _areaPos];
	_areaMarker setMarkerShapeLocal (["ELLIPSE", "RECTANGLE"] select _isRectangle);
	_areaMarker setMarkerSizeLocal [_a, _b];
	_areaMarker setMarkerDirLocal _angle;
	// Color the marker based on objective side, otherwise use a side-neutral color
	private _markerColor = switch (_objectiveSide) do {
		case west: {"ColorWEST"};
		case east: {"ColorEAST"};
		case independent: {"ColorGUER"};
		default {"ColorCIV"};
	};
	_areaMarker setMarkerColor _markerColor; // not local to efficiently broadcast

	private _areaMarkerIcon = createMarkerLocal [_markerBaseName + "_icon", _areaPos];
	_areaMarkerIcon setMarkerTypeLocal "mil_end";
	_areaMarkerIcon setMarkerTextLocal (format ["%1 %2", LLSTRING(objectiveCapture_Module_DisplayName), [_objectiveTime / 60] call EFUNC(main,formatRelativeTime)]);
	_areaMarkerIcon setMarkerColor _markerColor; // not local to efficiently broadcast

	// Change marker colors to grey once the objective times out
	[{
		{ _x setMarkerColor "ColorGrey" } forEach _this;
	}, [_areaMarker, _areaMarkerIcon], (_objectiveTime - CBA_missionTime)] call CBA_fnc_waitAndExecute;
};

// Create parent task defining the capture zone position
private _baseTaskId = "obj" + _moduleNumberStr;
private _parentTaskId = _baseTaskId + "_area";
private _taskIcon = "move";
[_objectiveSide, _parentTaskId, [_taskDescription, _taskTitle, ""], _areaPos, "CREATED", -1, false, _taskIcon] call BIS_fnc_taskCreate;

// Cancel parent task once all child tasks have timed out
[{
	[_this select 0, "CANCELED"] call BIS_fnc_taskSetState;
}, [_parentTaskId], (_objectiveTime - CBA_missionTime + 0.5)] call CBA_fnc_waitAndExecute;

// Create a child task for each synced unit
_taskDescription set [0, LSTRING(objectiveCapture_TaskDescriptionWrapper_TargetTask)];
{
	private _unit = _x;
	private _taskId = format ["%1_%2", _baseTaskId, _forEachIndex];
	private _taskPosition = switch (_taskPositionOption) do {
		case 0: { objNull }; // Unknown
		case 1: { position _unit }; // InitialPosition
		case 2: { [_unit, true] }; // FollowsTarget
	};
	if (_forEachIndex < 5) then {
		_taskIcon = format ["move%1", _forEachIndex + 1];
	} else {
		_taskIcon = "move";
	};

	// Create child task
	[_objectiveSide, [_taskId, _parentTaskId], [_taskDescription, _taskTitle, ""], _taskPosition, "CREATED", -1, false, _taskIcon] call BIS_fnc_taskCreate;

	// Wait until the objective time is reached and then check if every unit is alive and inside the area
	[{
		params ["_taskId", "_taskTitle", "_unit", "_logic", "_objectiveTime", "_objectiveSide", "_pointsAwarded"];
		private _pointsRecord = EGVAR(main,factionPoints) get (str _objectiveSide);
		if ((alive _unit) && {[_unit, _logic] call EFUNC(main,unitInModuleArea)}) then {
			[_taskId, "SUCCEEDED"] call BIS_fnc_taskSetState;
			_pointsRecord pushBack [_taskTitle, _pointsAwarded, _pointsAwarded];
		} else {
			[_taskId, "FAILED"] call BIS_fnc_taskSetState;
			_pointsRecord pushBack [_taskTitle, 0, _pointsAwarded];
		};
		publicVariable QEGVAR(main,factionPoints);
	}, [_taskId, _taskTitle, _unit, _logic, _objectiveTime, _objectiveSide, _pointsAwarded], (_objectiveTime - CBA_missionTime)] call CBA_fnc_waitAndExecute;
} forEach _units;

true
