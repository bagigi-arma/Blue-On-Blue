#include "..\script_component.hpp"
/*
 * Sets up the conquest objective.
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
	LSTRING(objectiveCommon_TaskDescriptionWrapper),
	_logic getVariable ["TaskDescription", ""]
];
private _objectiveTime = (_logic getVariable ["Time", 60]) * 60;
private _pointsAwarded = _logic getVariable ["PointsAwarded", 3];

private _controllingSide = _logic getVariable ["ControllingSide", -1];
if (_controllingSide != -1) then {
	_controllingSide = _controllingSide call BIS_fnc_sideType;
	_taskDescription set [0, LSTRING(objectiveConquest_TaskDescriptionWrapper_WithControllingSide)];
	private _controllingSideStr = switch (_controllingSide) do {
		case west: {"$STR_WEST"};
		case east: {"$STR_EAST"};
		case independent: {"$STR_GUERRILA"};
	};
	_taskDescription pushBack ("<font color='#D09B43'>" + localize _controllingSideStr + "</font>");
} else {
	_controllingSide = sideUnknown;
};

// Add points and time information to the task description
_taskDescription append [
	"<font color='#D09B43'>" + (str _pointsAwarded) + "</font>",
	"<font color='#D09B43'>" + ([_objectiveTime / 60] call EFUNC(main,formatRelativeTime)) + "</font>"
];

// Get module area dimension
private _moduleArea = _logic getVariable ["objectArea", nil];
_moduleArea params ["_a", "_b", "_angle", "_isRectangle"];
private _areaPos = getPosATL _logic;

private _areaMarker = createMarkerLocal [format ["taskArea_%1", _moduleNumberStr], _areaPos];
_areaMarker setMarkerShapeLocal (["ELLIPSE", "RECTANGLE"] select _isRectangle);
_areaMarker setMarkerSizeLocal [_a, _b];
_areaMarker setMarkerDirLocal _angle;
// Color the marker based on controlling side, otherwise use a side-neutral color
private _markerColor = switch (_controllingSide) do {
	case west: {"ColorWEST"};
	case east: {"ColorEAST"};
	case independent: {"ColorGUER"};
	default {"ColorOrange"};
};
_areaMarker setMarkerColor _markerColor; // not local to efficiently broadcast

// Add conquest task to each side
private _baseTaskId = "obj" + _moduleNumberStr;
{
	private _taskSide = _x;

	private _taskId = _baseTaskId + "_" + ((str _taskSide) select [0, 1]);
	private _taskIcon = "attack";

	if (_taskSide == _controllingSide) then {
		_taskIcon = "defend";
	};

	[_taskSide, _taskId, [_taskDescription, _taskTitle, ""], _areaPos, "CREATED", -1, false, _taskIcon] call BIS_fnc_taskCreate;
} forEach [west, east, independent];

// Wait until the objective time is reached and then determine the winning side
private _areaParams = [_areaPos];
_areaParams append _moduleArea;
[{
	// Start a PFH to be able to delay the winner determination, in the case of there being an even amount of players of 2 factions in the objective area
	[{
		params ["_args", "_pfhId"];
		_args params ["_baseTaskId", "_taskTitle", "_areaParams", "_pointsAwarded", "_controllingSide", "_areaMarker"];

		// Get all players within the objective area and count them by side
		private _playersInArea = allPlayers inAreaArray _areaParams;
		private _playerCountBySide = [0, 0, 0]; // [west, east, independent]
		{
			if (!alive _x) then {continue;};
			private _index = switch (side group _x) do {
				case west: {0};
				case east: {1};
				case independent: {2};
			};
			_playerCountBySide set [_index, (_playerCountBySide select _index) + 1];
		} forEach _playersInArea;

		// If nobody is in the area and there is a controlling side, increase its count
		if (_controllingSide != sideUnknown && {_playerCountBySide isEqualTo [0, 0, 0]}) then {
			private _controllingSideIndex = switch (_controllingSide) do {
				case west: {0};
				case east: {1};
				case independent: {2};
			};
			_playerCountBySide set [_controllingSideIndex, 1];
		};

		// Determine the faction with the greatest number of players in the area
		private _greatestCountIdx = 1;
		if (_playerCountBySide select 0 > _playerCountBySide select 1) then { _greatestCountIdx = 0; };
		if (_playerCountBySide select 2 > _playerCountBySide select _greatestCountIdx) then { _greatestCountIdx = 2; };

		// If there is a tie, exit loop early to defer winner determination 
		if (
			(_playerCountBySide select _greatestCountIdx == _playerCountBySide select (_greatestCountIdx + 1)) || 
			{_playerCountBySide select _greatestCountIdx == _playerCountBySide select (_greatestCountIdx - 1)}
		) exitWith {};

		// Process win
		{
			private _side = _x;
			private _taskId = _baseTaskId + "_" + ((str _side) select [0, 1]);
			private _pointsRecord = EGVAR(main,factionPoints) get (str _side);
			if (_forEachIndex == _greatestCountIdx) then {
				[_taskId, "SUCCEEDED"] call BIS_fnc_taskSetState;
				_pointsRecord pushBack [_taskTitle, _pointsAwarded, _pointsAwarded];
				// Change the area marker color to indicate control by the winning side
				_areaMarker setMarkerColor (switch (_side) do {
					case west: {"ColorWEST"};
					case east: {"ColorEAST"};
					case independent: {"ColorGUER"};
					default {"ColorGrey"};
				});
			} else {
				[_taskId, "FAILED"] call BIS_fnc_taskSetState;
				_pointsRecord pushBack [_taskTitle, 0, _pointsAwarded];
			};
		} forEach [west, east, independent];
		publicVariable QEGVAR(main,factionPoints);

		[_pfhId] call CBA_fnc_removePerFrameHandler;
	}, 1, _this] call CBA_fnc_addPerFrameHandler;
}, [_baseTaskId, _taskTitle, _areaParams, _pointsAwarded, _controllingSide, _areaMarker], (_objectiveTime - CBA_missionTime)] call CBA_fnc_waitAndExecute;

true
