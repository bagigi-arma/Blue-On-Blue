#include "..\script_component.hpp"
/*
 * Sets up the relevant variable entries for intended side leader units synced to the module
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

// Ensure _units is always an array
if !(_units isEqualType []) then {_units = [_units]};

{
	private _sideLeader = _x;

	if (_sideLeader isEqualTo objNull) then {continue;};

	// Set the side leader flag on the unit
	_sideLeader setVariable [QGVAR(isSideLeader), true, true];

	// Set the side leader in the global sideLeaders variable
	waitUntil {!isNil QGVAR(sideLeaders)};
	private _sideLeaderGroup = group _sideLeader;
	private _side = str side _sideLeaderGroup;
	GVAR(sideLeaders) set [_side, _sideLeader];

	// Assign first squad type and loadout to the side leader
	private _sideLeaderSquadType = EGVAR(loadouts,fullList) get _side select 0;
	_sideLeaderGroup setVariable [QEGVAR(loadouts,squadType), _sideLeaderSquadType select 0, true];

	private _loadout = _sideLeaderSquadType select 2 select 0;
	_loadout params ["_loadoutName", "_skills", ""];
	_sideLeader setVariable [QEGVAR(loadouts,assignedLoadout), _loadoutName, true];
	[_sideLeader, _loadoutName] call EFUNC(loadouts,setLoadout);
	[_sideLeader, _skills] call EFUNC(loadouts,setSkills);
} forEach _units;

if (_units isNotEqualTo []) then {
	publicVariable QGVAR(sideLeaders);
};

true
