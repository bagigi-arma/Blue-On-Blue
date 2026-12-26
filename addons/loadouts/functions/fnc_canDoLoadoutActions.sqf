#include "..\script_component.hpp"
/*
 * Determines whether a player can perform loadout actions, depending on his role and timing of the mission
 *
 * Arguments:
 * 0: The target of the action <OBJECT>
 * 1: The player performing the action <OBJECT>
 * 2: Action parameters <ARRAY> (optional)
 *
 * Return Value:
 * Whether the player can perform loadout actions <BOOL>
 *
 * Example:
 * [objNull, player] call bob_loadouts_fnc_canDoLoadoutActions
 */

params ["_target", "_player", ["_actionParams", []]];

// Always allow for admins
if (call BIS_fnc_admin != 0) exitWith {true};

// Allow during the preparation phase for all players on themselves, for side leaders on anyone, or for squad leaders but only on their own squad members
(!isNil QEGVAR(main,prepPhaseEndTimes)) && 
{CBA_missionTime < (EGVAR(main,prepPhaseEndTimes) get (str side _player))} && 
{
	(_player getVariable [QEGVAR(main,isSideLeader), false]) || 
	{!(_target isKindOf "CAManBase")} || 
	{private _leader = leader _player; (_player isEqualTo _leader) && {_leader isEqualTo (leader _target)}}
}
