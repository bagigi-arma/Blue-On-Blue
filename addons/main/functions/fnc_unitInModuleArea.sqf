#include "..\script_component.hpp"
/*
 * Returns whether a given PositionATL is in the area defined for a module
 *
 * Arguments:
 * 0: The position to check <ARRAY>
 * 1: The spawn area module <MODULE>
 *
 * Return Value:
 * whether the unit is in the module area
 */

params ["_position", "_logic"];

private _moduleArea = _logic getVariable ["objectArea", nil];

if (isNil "_moduleArea") exitWith {false};

_moduleArea params ["_a", "_b", "_angle", "_isRectangle", ["_c", -1]];
private _area = [getPosATL _logic, _a, _b, getDir _logic, _isRectangle, _c];

_position inArea _area
