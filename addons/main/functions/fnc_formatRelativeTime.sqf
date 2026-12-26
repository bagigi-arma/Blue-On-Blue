#include "..\script_component.hpp"
/*
 * Formats given daytime + offset as a correct daytime string
 *
 * Arguments:
 * 0: Offset in minutes <NUMBER>
 * 1: Reference Daytime <NUMBER>
 * 2: Include seconds in formatted string <BOOLEAN>
 *
 * Return Value:
 * Resulting daytime string <STRING>
 */

params ["_offset", ["_reference", dayTime], ["_includeSeconds", false]];

private _resultTime = _reference + (_offset / 60);

private _format = ["HH:MM", "HH:MM:SS"] select _includeSeconds;

[_resultTime, _format] call BIS_fnc_timeToString
