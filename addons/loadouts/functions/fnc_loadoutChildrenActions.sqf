#include "..\script_component.hpp"
/*
 * Generates loadout sub-actions for ammo crates and players, depending on the available loadouts, the player's role and timing of the mission.
 *
 * Arguments:
 * 0: The target of the action <OBJECT>
 * 1: The player performing the action <OBJECT>
 * 2: Action parameters <ARRAY> (optional)
 *
 * Return Value:
 * The generated loadout sub-actions <ARRAY>
 *
 * Example:
 * [ammoCrate, player] call bob_loadouts_fnc_loadoutChildrenActions
 */

params ["_target", "_player", ["_actionParams", []]];

private _actions = [];

if (isNil QGVAR(fullList)) exitWith {_actions};

// Fetch loadout categories for the player's side
private _categories = GVAR(fullList) get (str side group _player);
if (isNil "_categories") exitWith {_actions};

private _unit = [_player, _target] select (_target isKindOf "CAManBase");
private _isSideLeader = _player getVariable [QEGVAR(main,isSideLeader), false];
private _isAdmin = (call BIS_fnc_admin != 0); // Can assign loadouts regardless of number limits

{ // Add squad loadout categories
	_x params ["_categoryName", "_maxNumOfSquads", "_loadouts"];

	// Skip category if player is not the side leader and should only see their own squad type's loadout category
	if (!_isSideLeader && {_categoryName != (group _player) getVariable [QGVAR(squadType), ""]}) then {continue};

	private _categoryAction = [format ["category_%1", _forEachIndex], _categoryName, "", {}, {true}] call ace_interact_menu_fnc_createAction;

	private _actionChildren = [];
	{ // Add loadout children actions to each category
		_x params ["_loadoutName", "_skills", "_maxNumOfLoadouts"];

		// Format loadout name and icon based on how many loadouts of this type are already assigned in the squad
		private _assignedLoadoutsInSquad = count ((units _unit) select {(_x getVariable [QGVAR(assignedLoadout), ""]) == _loadoutName});
		private _actionStr = format ["%1 (%2/%3)", _loadoutName, _assignedLoadoutsInSquad, _maxNumOfLoadouts];
		private _icon = [ICON_RED, ICON_GREEN] select (_isAdmin || {_assignedLoadoutsInSquad < _maxNumOfLoadouts});

		private _loadoutAction = [format ["loadout_%1", _forEachIndex], _actionStr, _icon, {
			(_this select 2) params ["_unit", "_loadoutName", "_skills", "_assignedLoadoutsInSquad", "_maxNumOfLoadouts"];
			// Assign the loadout to the player only if the number of assigned loadouts in squad is < maximum
			if (_assignedLoadoutsInSquad < _maxNumOfLoadouts) then {
				_unit setVariable [QGVAR(assignedLoadout), _loadoutName, true];
				[_unit, _loadoutName] call FUNC(setLoadout);
				[_unit, _skills] call FUNC(setSkills);
				// Notify both interactee and target unit that the loadout was assigned
				[QEGVAR(main,notificationEvent), [format [LLSTRING(loadoutAssignedNotification), _loadoutName], true]] call CBA_fnc_localEvent;
				if (_unit != _player) then {
					[QEGVAR(main,notificationEvent), [format [LLSTRING(loadoutAssignedNotification), _loadoutName], true], _unit] call CBA_fnc_targetEvent;
				};
			} else {
				// Notify interactee that the loadout could not be assigned
				[QEGVAR(main,notificationEvent), [format [LLSTRING(loadoutAssignmentFailedNotification), _loadoutName], true]] call CBA_fnc_localEvent;
			};
		}, {true}, {}, [_unit, _loadoutName, _skills, _assignedLoadoutsInSquad, _maxNumOfLoadouts]] call ace_interact_menu_fnc_createAction;

		_actionChildren pushBack [_loadoutAction, [], _target];
	} forEach _loadouts;

	_actions pushBack [_categoryAction, _actionChildren, _target];
} forEach _categories;

_actions
