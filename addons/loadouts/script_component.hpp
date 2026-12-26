#define COMPONENT loadouts
#define COMPONENT_BEAUTIFIED Loadouts
#include "\z\bob\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#ifdef DEBUG_ENABLED_LOADOUTS
	#define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_LOADOUTS
	#define DEBUG_SETTINGS DEBUG_SETTINGS_LOADOUTS
#endif

#include "\z\ace\addons\main\script_macros.hpp"

// Interaction dot icons with custom colors
#define ICON_RED ["", "#FF0000"]
#define ICON_YELLOW ["", "#FFFF00"]
#define ICON_GREEN ["", "#00FF00"]
