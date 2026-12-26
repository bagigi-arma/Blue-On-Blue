#include "..\script_component.hpp"
/*
 * Applies the loadout to a player that was assigned to him previously.
 *
 * Arguments:
 * 0: The target of the assignment <OBJECT>
 * 1: Name of the loadout to be applied <STRING> (optional)
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "US Grenadier"] call bob_loadouts_fnc_setLoadout
 */

params ["_unit", ["_loadoutName", ""]];

if (_loadoutName == "") then {
	_loadoutName = _unit getVariable [QGVAR(assignedLoadout), ""];
	if (_loadoutName == "") exitWith {};
};

// Retrieve loadout from ACE Default Loadouts, specified by the missione Editor
private _loadout = (ace_arsenal_defaultLoadoutsList select (ace_arsenal_defaultLoadoutsList findIf {(_x select 0) == _loadoutName})) select 1;

if (!isNil "_loadout") then {
	[_unit, _loadout] call CBA_fnc_setLoadout;
	_unit setVariable [QGVAR(assignedLoadout), _loadoutName, true];
};
