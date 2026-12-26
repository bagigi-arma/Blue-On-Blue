#include "script_component.hpp"

class CfgPatches {
	class ADDON {
		name = COMPONENT_NAME;
		author = ECSTRING(Main,Author);
		requiredVersion = REQUIRED_VERSION;
		requiredAddons[] = {};
		units[] = {};
		weapons[] = {};
	};
};

#include "CfgEventHandlers.hpp"
#include "CfgVehicles.hpp"
