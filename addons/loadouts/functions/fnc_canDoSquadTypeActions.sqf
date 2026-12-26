#include "..\script_component.hpp"
/*
 * Determines whether a player can assign squad types via ACE actions, depending on his role and timing of the mission
 *
 * Arguments:
 * 0: The target of the action <OBJECT>
 * 1: The player performing the action <OBJECT>
 * 2: Action parameters <ARRAY> (optional)
 *
 * Return Value:
 * Whether the player can perform squad type actions <BOOL>
 *
 * Example:
 * [objNull, player] call bob_loadouts_fnc_canDoSquadTypeActions
 */

params ["_target", "_player", ["_actionParams", []]];

// Always allow for admins
if (call BIS_fnc_admin != 0) exitWith {true};

// Allow during the preparation phase for side leaders
(!isNil QEGVAR(main,prepPhaseEndTimes)) && 
{_player getVariable [QEGVAR(main,isSideLeader), false]} && 
{CBA_missionTime < (EGVAR(main,prepPhaseEndTimes) get (str side _player))}
