class CfgFactionClasses {
	class NO_CATEGORY;
	class GVAR(mission_setup): NO_CATEGORY {
		displayName = CSTRING(ModuleCategory_MissionSetup);
	};
};

class CfgVehicles {
	class Module_F {
		class AttributesBase {
			class ModuleDescription;
		};
		class ModuleDescription;
	};

	// Module to define a single synced unit as the side leader for its faction
	class GVAR(sideLeaderSetup): Module_F {
		scope = 2;
		displayName = CSTRING(sideLeaderSetup_Module_DisplayName);
		author = CSTRING(Author);
		category = QGVAR(mission_setup);
		icon = "\A3\modules_f\data\iconStrategicMapORBAT_ca.paa";

		function = QFUNC(setupSideLeader);
		functionPriority = 1;
		isGlobal = 0; // Server-only
		isTriggerActivated = 0;

		class Attributes: AttributesBase {
			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = CSTRING(sideLeaderSetup_Module_Description);
			sync[] = {"LocationArea_F"};
		};
	};

	// Module to set the spawn area of a certain faction, which they cannot leave before their prep time is over
	class GVAR(spawnAreaSetup): Module_F {
		scope = 2;
		displayName = CSTRING(spawnAreaSetup_Module_DisplayName);
		author = CSTRING(Author);
		category = QGVAR(mission_setup);
		icon = "A3\Modules_F_Tacops\Data\CivilianPresenceUnit\icon32_ca.paa";

		function = QFUNC(setupSpawnArea);
		functionPriority = 1;
		isGlobal = 1;
		isTriggerActivated = 0;

		// Set spawn area dimensions
		canSetArea = 1;
		canSetAreaShape = 1;
		canSetAreaHeight = 1;
		class AttributeValues {
			size3[] = {40, 40, 20}; // X radius, Y radius, Z depth (-1 ignores height)
			isRectangle = 1;        // 0 for Ellipse, 1 for Rectangle
		};

		// Module arguments
		class Arguments {
			// Visibility of the spawn area as a map marker
			class Visibility {
				displayName = CSTRING(spawnAreaSetup_Visibility_DisplayName);
				typeName = "NUMBER";
				defaultValue = 1;
				class Values {
					class Nobody {
						name = CSTRING(spawnAreaSetup_Visibility_Nobody);
						value = 0;
					};
					class Friendlies {
						name = CSTRING(spawnAreaSetup_Visibility_Friendlies);
						value = 1;
					};
					class Everyone {
						name = CSTRING(spawnAreaSetup_Visibility_Everyone);
						value = 2;
					};
				};
			};
		};

		class ModuleDescription: ModuleDescription {
			description = CSTRING(spawnAreaSetup_Module_Description);
			sync[] = {};
		};
	};

	// Module to set the mission time, including prep time and total mission duration
	class GVAR(missionTimeSetup): Module_F {
		scope = 2;
		displayName = CSTRING(missionTimeSetup_Module_DisplayName);
		author = CSTRING(Author);
		category = QGVAR(mission_setup);
		icon = "\a3\Modules_F_Curator\Data\portraitCountdown_ca.paa";

		function = QFUNC(initMissionDuration);
		functionPriority = 1;
		isGlobal = 1;
		isTriggerActivated = 0;

		// Module arguments
		class Arguments {
			class WEST {
				displayName = "$STR_WEST";
				description = CSTRING(missionTimeSetup_PrepTime_Description);
				typeName = "NUMBER";
				defaultValue = DEFAULT_PREP_TIME;
			};
			class EAST {
				displayName = "$STR_EAST";
				description = CSTRING(missionTimeSetup_PrepTime_Description);
				typeName = "NUMBER";
				defaultValue = DEFAULT_PREP_TIME;
			};
			class GUER {
				displayName = "$STR_GUERRILA";
				description = CSTRING(missionTimeSetup_PrepTime_Description);
				typeName = "NUMBER";
				defaultValue = DEFAULT_PREP_TIME;
			};
			class MissionDuration {
				displayName = CSTRING(missionTimeSetup_MissionDuration_DisplayName);
				description = CSTRING(missionTimeSetup_MissionDuration_Description);
				typeName = "NUMBER";
				defaultValue = DEFAULT_MISSION_DURATION;
			};
		};

		class ModuleDescription: ModuleDescription {
			description = CSTRING(missionTimeSetup_Module_Description);
			sync[] = {};
		};
	};
};
