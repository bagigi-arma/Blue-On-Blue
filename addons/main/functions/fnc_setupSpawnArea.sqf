#include "..\script_component.hpp"
/*
 * Sets up the relevant event handlers for the player's spawn area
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

private _moduleArea = _logic getVariable ["objectArea", nil];
if (isNil "_moduleArea") exitWith {false};

_moduleArea params ["_a", "_b", "_angle", "_isRectangle"];
private _spawnAreaPos = getPosATL _logic;
private _nearestPlayer = nearestObject [_spawnAreaPos, "CAManBase"];
private _spawnAreaSide = if (!isNull _nearestPlayer) then { side group _nearestPlayer } else { sideUnknown };
if !(_spawnAreaSide in [west, east, independent]) exitWith {false};

// Wait until prep phase end times have been defined globally
waitUntil { !isNil QGVAR(prepPhaseEndTimes) };
private _prepTimeEndSeconds = GVAR(prepPhaseEndTimes) get (str _spawnAreaSide);
private _prepTimeEndFormatted = [_prepTimeEndSeconds / 60] call FUNC(formatRelativeTime);

// Create spawn area markers, only if the module is of the same faction or set up to be visible to everyone
private _visibility = _logic getVariable ["Visibility", 1];
if (
	(_visibility == 2) || 
	{isDedicated && {_visibility > 0}} || 
	{(_visibility == 1) && {_spawnAreaSide == side group player}}
) then {
	private _markerName = format ["spawnArea_%1", ((str _logic) splitString ":") select 1];
	private _markerColor = switch (_spawnAreaSide) do {
		case west: {"ColorWEST"};
		case east: {"ColorEAST"};
		case independent: {"ColorGUER"};
		default {"ColorGrey"};
	};

	private _spawnAreaMarker = createMarkerLocal [_markerName + "_area", _spawnAreaPos];
	_spawnAreaMarker setMarkerShapeLocal (["ELLIPSE", "RECTANGLE"] select _isRectangle);
	_spawnAreaMarker setMarkerSizeLocal [_a, _b];
	_spawnAreaMarker setMarkerDirLocal _angle;
	_spawnAreaMarker setMarkerColorLocal _markerColor;

	private _spawnAreaMarkerIcon = createMarkerLocal [_markerName + "_icon", _spawnAreaPos];
	_spawnAreaMarkerIcon setMarkerTypeLocal "mil_start";
	_spawnAreaMarkerIcon setMarkerTextLocal (format ["%1 %2", LLSTRING(spawnAreaSetup_Module_DisplayName), _prepTimeEndFormatted]);
	_spawnAreaMarkerIcon setMarkerColorLocal _markerColor;

	// Make the area and icon markers grey once the prep time has ended
	[{
		{ _x setMarkerColorLocal "ColorGrey" } forEach _this;
	}, [_spawnAreaMarker, _spawnAreaMarkerIcon], (_prepTimeEndSeconds - CBA_missionTime)] call CBA_fnc_waitAndExecute;
};

if (hasInterface && {([player, _logic] call FUNC(unitInModuleArea))}) then {
	// PFH to force players to remain inside of their spawn area during preptime
	[{
		params ["_args", "_pfhId"];
		_args params ["_prepTimeEndSeconds", "_prepTimeEndFormatted", "_ownSpawnArea"];

		// Remove PFH once the prep time has ended
		if (CBA_missionTime > _prepTimeEndSeconds) then {
			[player] call EFUNC(loadouts,setLoadout); // Reapply the player's assigned loadout, to prevent taking more than their allowed loadout during prep time
			[QGVAR(notificationEvent), [LLSTRING(prepTimeOverHint), false]] call CBA_fnc_localEvent;
			_pfhId call CBA_fnc_removePerFrameHandler;
		};

		// Teleport player back inside the spawn area if they attempt to leave it during prep time
		if !([player, _ownSpawnArea] call FUNC(unitInModuleArea)) then {
			private _playerPos = getPosATL player;
			private _vectorToArea = _playerPos vectorFromTo (getPosATL _ownSpawnArea);
			for "_i" from 1 to 50 step 2 do {
				private _possiblePosWithinArea = _playerPos vectorAdd (_vectorToArea vectorMultiply _i);
				if ([_possiblePosWithinArea, _ownSpawnArea] call FUNC(unitInModuleArea)) then {
					private _unit = player;
					if (!isNull objectParent player) then {
						_unit = objectParent player;
					};
					if (local _unit) then {
						_unit setPosATL _possiblePosWithinArea;
						_unit setVelocity [0, 0, 0];
					};

					if (CBA_missionTime > GVAR(nextOutsideSpawnAreaHintTime)) then {
						[QGVAR(notificationEvent), [format [LLSTRING(cannotLeaveSpawnAreaHint), _prepTimeEndFormatted], true]] call CBA_fnc_localEvent;
						GVAR(nextOutsideSpawnAreaHintTime) = CBA_missionTime + OUTSIDE_SPAWN_AREA_HINT_COOLDOWN;
					};
					break;
				};
			};
		};
	}, 1, [_prepTimeEndSeconds, _prepTimeEndFormatted, _logic]] call CBA_fnc_addPerFrameHandler;
};

true
