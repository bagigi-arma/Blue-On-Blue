class CfgFactionClasses {
	class NO_CATEGORY;
	class GVAR(objectives): NO_CATEGORY {
		displayName = CSTRING(ModuleCategory);
	};
};

class CfgVehicles {
	class Module_F {
		class ModuleDescription;
	};

	// Modules for mission objectives
	class GVAR(objectiveCapture): Module_F {
		scope = 2;
		displayName = CSTRING(objectiveCapture_Module_DisplayName);
		author = ECSTRING(main,Author);
		category = QGVAR(objectives);
		icon = "\a3\Modules_F_Curator\Data\portraitObjectiveMove_ca.paa";

		function = QFUNC(setupObjCapture);
		functionPriority = 1;
		isGlobal = 0;
		isTriggerActivated = 0;

		// Set area dimensions for where to bring the target
		canSetArea = 1;
		canSetAreaShape = 1;
		canSetAreaHeight = 1;
		class AttributeValues {
			size3[] = {10, 10, 10}; // X radius, Y radius, Z depth (-1 ignores height)
			isRectangle = 0;        // 0 for Ellipse, 1 for Rectangle
		};

		// Module arguments
		class Arguments {
			// Task Title
			class TaskTitle {
				displayName = CSTRING(objectiveCommon_TaskTitle_DisplayName);
				typeName = "STRING";
				defaultValue = CSTRING(objectiveCapture_Module_DisplayName);
			};
			// Task Description
			class TaskDescription {
				displayName = CSTRING(objectiveCommon_TaskDescription_DisplayName);
				control = "EditMulti3";
				typeName = "STRING";
				defaultValue = CSTRING(objectiveCapture_TaskDescription_Default);
			};
			// Time allowed to accomplish the objective
			class Time {
				displayName = CSTRING(objectiveCommon_Time_DisplayName);
				description = CSTRING(objectiveCommon_Time_Description);
				typeName = "NUMBER";
				defaultValue = 60;
			};
			// Points awarded for having returned the target to the module's area when the time runs out
			class PointsAwarded {
				displayName = CSTRING(objectiveCommon_PointsAwarded_DisplayName);
				description = CSTRING(objectiveCommon_PointsAwarded_Description);
				typeName = "NUMBER";
				defaultValue = 3;
			};
			// Side that needs to accomplish the objective
			class ObjectiveSide {
				displayName = CSTRING(objectiveCommon_ObjectiveSide_DisplayName);
				description = CSTRING(objectiveCommon_ObjectiveSide_Description);
				typeName = "NUMBER";
				defaultValue = 1;
				class Values {
					class EAST {
						name = "$STR_EAST";
						value = 0;
					};
					class WEST {
						name = "$STR_WEST";
						value = 1;
					};
					class GUER {
						name = "$STR_GUERRILA";
						value = 2;
					};
				};
			};
			// How much information the task's position gives about the target's location
			class TaskPosition {
				displayName = CSTRING(objectiveCommon_TaskPosition_DisplayName);
				description = CSTRING(objectiveCommon_TaskPosition_Description);
				typeName = "NUMBER";
				defaultValue = 1;
				class Values {
					class PositionUnknown {
						name = CSTRING(objectiveCommon_TaskPosition_Unknown);
						value = 0;
					};
					class InitialPosition {
						name = CSTRING(objectiveCommon_TaskPosition_InitialPosition);
						value = 1;
					};
					class FollowsTarget {
						name = CSTRING(objectiveCommon_TaskPosition_FollowsTarget);
						value = 2;
					};
				};
			};
			// Whether markers are created for the capture area
			class MarkCaptureArea {
				displayName = CSTRING(objectiveCapture_MarkArea_DisplayName);
				description = CSTRING(objectiveCapture_MarkArea_Description);
				typeName = "BOOL";
				defaultValue = 1;
			};
		};

		class ModuleDescription: ModuleDescription {
			description = CSTRING(objectiveCapture_Module_Description);
			sync[] = {"LocationArea_F"};
		};
	};

	class GVAR(objectiveConquest): Module_F {
		scope = 2;
		displayName = CSTRING(objectiveConquest_Module_DisplayName);
		author = ECSTRING(main,Author);
		category = QGVAR(objectives);
		icon = "\a3\Modules_F_Curator\Data\portraitObjectiveAttackDefend_ca.paa";

		function = QFUNC(setupObjConquest);
		functionPriority = 1;
		isGlobal = 0;
		isTriggerActivated = 0;

		// Set conquest area dimensions
		canSetArea = 1;
		canSetAreaShape = 1;
		canSetAreaHeight = 1;
		class AttributeValues {
			size3[] = {50, 50, 30}; // X radius, Y radius, Z depth (-1 ignores height)
			isRectangle = 0;        // 0 for Ellipse, 1 for Rectangle
		};

		// Module arguments
		class Arguments {
			// Task Title
			class TaskTitle {
				displayName = CSTRING(objectiveCommon_TaskTitle_DisplayName);
				typeName = "STRING";
				defaultValue = CSTRING(objectiveConquest_Module_DisplayName);
			};
			// Task Description
			class TaskDescription {
				displayName = CSTRING(objectiveCommon_TaskDescription_DisplayName);
				control = "EditMulti3";
				typeName = "STRING";
				defaultValue = CSTRING(objectiveConquest_TaskDescription_Default);
			};
			// Time allowed to accomplish the objective
			class Time {
				displayName = CSTRING(objectiveCommon_Time_DisplayName);
				description = CSTRING(objectiveCommon_Time_Description);
				typeName = "NUMBER";
				defaultValue = 60;
			};
			// Points awarded
			class PointsAwarded {
				displayName = CSTRING(objectiveCommon_PointsAwarded_DisplayName);
				description = CSTRING(objectiveCommon_PointsAwarded_Description);
				typeName = "NUMBER";
				defaultValue = 3;
			};
			// Whether another side will get points even just for keeping other sides out of the area
			class ControllingSide {
				displayName = CSTRING(objectiveConquest_ControllingSide_DisplayName);
				description = CSTRING(objectiveConquest_ControllingSide_Description);
				typeName = "NUMBER";
				defaultValue = -1;
				class Values {
					class NONE {
						name = "$STR_Nobody";
						value = -1;
					};
					class EAST {
						name = "$STR_EAST";
						value = 0;
					};
					class WEST {
						name = "$STR_WEST";
						value = 1;
					};
					class GUER {
						name = "$STR_GUERRILA";
						value = 2;
					};
				};
			};
		};

		class ModuleDescription: ModuleDescription {
			description = CSTRING(objectiveConquest_Module_Description);
			sync[] = {};
		};
	};

	class GVAR(objectiveDestroy): Module_F {
		scope = 2;
		displayName = CSTRING(objectiveDestroy_Module_DisplayName);
		author = ECSTRING(main,Author);
		category = QGVAR(objectives);
		icon = "\a3\Modules_F_Curator\Data\portraitObjectiveNeutralize_ca.paa";

		function = QFUNC(setupObjDestroy);
		functionPriority = 1;
		isGlobal = 0;
		isTriggerActivated = 0;

		// Module arguments
		class Arguments {
			// Task Title
			class TaskTitle {
				displayName = CSTRING(objectiveCommon_TaskTitle_DisplayName);
				typeName = "STRING";
				defaultValue = CSTRING(objectiveDestroy_Module_DisplayName);
			};
			// Task Description
			class TaskDescription {
				displayName = CSTRING(objectiveCommon_TaskDescription_DisplayName);
				control = "EditMulti3";
				typeName = "STRING";
				defaultValue = CSTRING(objectiveDestroy_TaskDescription_Default);
			};
			// Time allowed to accomplish the objective
			class Time {
				displayName = CSTRING(objectiveCommon_Time_DisplayName);
				description = CSTRING(objectiveCommon_Time_Description);
				typeName = "NUMBER";
				defaultValue = 60;
			};
			// Side that needs to accomplish the objective
			class ObjectiveSide {
				displayName = CSTRING(objectiveCommon_ObjectiveSide_DisplayName);
				description = CSTRING(objectiveCommon_ObjectiveSide_Description);
				typeName = "NUMBER";
				defaultValue = 1;
				class Values {
					class EAST {
						name = "$STR_EAST";
						value = 0;
					};
					class WEST {
						name = "$STR_WEST";
						value = 1;
					};
					class GUER {
						name = "$STR_GUERRILA";
						value = 2;
					};
				};
			};
			// Points awarded
			class PointsAwarded {
				displayName = CSTRING(objectiveCommon_PointsAwarded_DisplayName);
				description = CSTRING(objectiveCommon_PointsAwarded_Description);
				typeName = "NUMBER";
				defaultValue = 3;
			};
			// How much information the task's position gives about the target's location
			class TaskPosition {
				displayName = CSTRING(objectiveCommon_TaskPosition_DisplayName);
				description = CSTRING(objectiveCommon_TaskPosition_Description);
				typeName = "NUMBER";
				defaultValue = 1;
				class Values {
					class PositionUnknown {
						name = CSTRING(objectiveCommon_TaskPosition_Unknown);
						value = 0;
					};
					class ModulePosition {
						name = CSTRING(objectiveCommon_TaskPosition_ModulePosition);
						value = 1;
					};
					class FollowsTarget {
						name = CSTRING(objectiveCommon_TaskPosition_FollowsTarget);
						value = 2;
					};
				};
			};
			// Side that needs to protect the target
			class ObjectiveSideProtect {
				displayName = CSTRING(objectiveDestroy_ObjectiveSideProtect_DisplayName);
				description = CSTRING(objectiveDestroy_ObjectiveSideProtect_Description);
				typeName = "NUMBER";
				defaultValue = 0;
				class Values {
					class NONE {
						name = "$STR_Nobody";
						value = -1;
					};
					class EAST {
						name = "$STR_EAST";
						value = 0;
					};
					class WEST {
						name = "$STR_WEST";
						value = 1;
					};
					class GUER {
						name = "$STR_GUERRILA";
						value = 2;
					};
				};
			};
			// Protecting Task Title
			class TaskTitleProtect {
				displayName = CSTRING(objectiveCommon_TaskTitle_DisplayName);
				typeName = "STRING";
				defaultValue = CSTRING(objectiveDestroy_TaskTitleProtect_DisplayName);
			};
			// Protecting Task Description
			class TaskDescriptionProtect {
				displayName = CSTRING(objectiveCommon_TaskDescription_DisplayName);
				control = "EditMulti3";
				typeName = "STRING";
				defaultValue = CSTRING(objectiveDestroy_TaskDescriptionProtect_Default);
			};
			// Points awarded to the protecting side
			class PointsAwardedProtect {
				displayName = CSTRING(objectiveDestroy_PointsAwardedProtect_DisplayName);
				description = CSTRING(objectiveDestroy_PointsAwardedProtect_Description);
				typeName = "NUMBER";
				defaultValue = 3;
			};
		};

		class ModuleDescription: ModuleDescription {
			description = CSTRING(objectiveDestroy_Module_Description);
			sync[] = {};
		};
	};
};
