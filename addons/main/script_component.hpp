#define COMPONENT main
#define COMPONENT_BEAUTIFIED Main
#include "script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#ifdef DEBUG_ENABLED_MAIN
	#define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_MAIN
	#define DEBUG_SETTINGS DEBUG_SETTINGS_MAIN
#endif

#include "\z\ace\addons\main\script_macros.hpp"

// Default mission duration values
#define DEFAULT_PREP_TIME 10
#define DEFAULT_MISSION_DURATION 60

// Cooldown for notifying players when they leave the spawn area
#define OUTSIDE_SPAWN_AREA_HINT_COOLDOWN 3

// Time the mission recap remains visible before the mission ends.
#define MISSION_RECAP_DURATION 60
#define MISSION_RECAP_DISPLAY_ID 44200
