#include "..\script_component.hpp"
/*
 * Generates self-sub-actions to allow a Side Leader or 2iC to set the type of each of their current squads, restricting them to specific loadouts.
 *
 * Arguments:
 * 0: The target of the action <OBJECT>
 * 1: The player performing the action <OBJECT>
 * 2: Action parameters <ARRAY> (optional)
 *
 * Return Value:
 * The generated squad type sub-actions <ARRAY>
 *
 * Example:
 * [ammoCrate, player] call bob_loadouts_fnc_squadTypeSelectorChildrenActions
 */

params ["_target", "_player", ["_actionParams", []]];

private _actions = [];

if (isNil QGVAR(fullList)) exitWith {_actions};

// Fetch squad categories for the player's side
private _playerSide = side group _player;
private _availableSquadTypes = GVAR(fullList) get (str _playerSide);
if (isNil "_availableSquadTypes") exitWith {_actions};

// Fetch current squad list for the player's side
private _squads = allGroups select {side _x == _playerSide};
_squads = [_squads, [], {groupId _x}] call BIS_fnc_sortBy;

private _isAdmin = (call BIS_fnc_admin != 0); // Can assign squad types regardless of number limits

{ // Add one action for each squad, listing the available squad types that can be assigned to it
	private _group = _x;
	private _leader = leader _x;

	private _squadAction = [format ["squad_%1", _forEachIndex], format ["%1 - %2", groupId _group, _group getVariable [QGVAR(squadType), "None"]], "", {}, {true}] call ace_interact_menu_fnc_createAction;

	private _actionChildren = [];
	{ // Add category children actions to each squad
		_x params ["_squadTypeName", "_maxNumOfSquads", ""];

		// Format squad type name and icon based on how many squads of this type are already assigned
		private _assignedSquadTypes = count (_squads select {(_x getVariable [QGVAR(squadType), ""]) == _squadTypeName});
		private _actionStr = format ["%1 (%2/%3)", _squadTypeName, _assignedSquadTypes, _maxNumOfSquads];
		private _icon = [ICON_RED, ICON_GREEN] select (_isAdmin || {_assignedSquadTypes < _maxNumOfSquads});

		private _squadTypeAction = [format ["type_%1", _forEachIndex], _actionStr, _icon, {
			(_this select 2) params ["_targetGroup", "_squadTypeIdx", "_squadTypeName", "_assignedSquadTypes", "_maxNumOfSquads"];
			// Assign the squad type to the group only if the number of assigned squad types is < maximum
			if (_assignedSquadTypes < _maxNumOfSquads) then {
				_targetGroup setVariable [QGVAR(squadType), _squadTypeName, true];
				// Assign the squad leader the first loadout of the new squad type
				private _leader = leader _targetGroup;
				private _loadout = GVAR(fullList) get (str side _leader) select _squadTypeIdx select 2 select 0;
				_loadout params ["_loadoutName", "_skills", ""];
				_leader setVariable [QGVAR(assignedLoadout), _loadoutName, true];
				[_leader, _loadoutName] call FUNC(setLoadout);
				[_leader, _skills] call FUNC(setSkills);
				// Notify both interactee and all target squad members that the squad type was assigned
				private _targetGroupUnits = units _targetGroup;
				if !(_player in _targetGroupUnits) then {
					[QEGVAR(main,notificationEvent), [format [LLSTRING(squadTypeAssignedNotification), _squadTypeName], true]] call CBA_fnc_localEvent;
				};
				[QEGVAR(main,notificationEvent), [format [LLSTRING(squadTypeAssignedNotification), _squadTypeName], true], _targetGroupUnits] call CBA_fnc_targetEvent;
			} else {
				// Notify interactee that the squad type could not be assigned
				[QEGVAR(main,notificationEvent), [format [LLSTRING(squadTypeAssignmentFailedNotification), _squadTypeName], true]] call CBA_fnc_localEvent;
			};
		}, {true}, {}, [_group, _forEachIndex, _squadTypeName, _assignedSquadTypes, _maxNumOfSquads]] call ace_interact_menu_fnc_createAction;

		_actionChildren pushBack [_squadTypeAction, [], _target];
	} forEach _availableSquadTypes;

	_actions pushBack [_squadAction, _actionChildren, _target];
} forEach _squads;

_actions
