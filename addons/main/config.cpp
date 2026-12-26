#include "script_component.hpp"

class CfgPatches {
	class ADDON {
		name = COMPONENT_NAME;
		author = CSTRING(Author);
		requiredVersion = REQUIRED_VERSION;
		requiredAddons[] = {};
		units[] = {QGVAR(sideLeaderSetup), QGVAR(spawnAreaSetup), QGVAR(missionTimeSetup)};
		weapons[] = {};
	};
};

#include "CfgEventHandlers.hpp"
#include "CfgModules.hpp"
#include "CfgUI.hpp"
