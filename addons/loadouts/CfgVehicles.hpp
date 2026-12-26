class CfgVehicles {
	// Loadout actions on players
	class Man;
	class CAManBase: Man {
		// Self-Action for Side Leader to assign squad types
		class ACE_SelfActions {
			class GVAR(squadTypesSelector) {
				displayName = CSTRING(squadTypeSelectorBaseAction_DisplayName);
				condition = QUOTE([ARR_2(_target,_player)] call FUNC(canDoSquadTypeActions));
				statement = "";
				icon = QPATHTOEF(main,data\bagigi.paa);
				insertChildren = QUOTE([ARR_2(_target,_player)] call FUNC(squadTypeSelectorChildrenActions));
				exceptions[] = {"isNotInside"};
			};
		};
		// Main-Action for leaders to assign loadouts to their subordinates
		class ACE_Actions {
			class ACE_MainActions {
				class GVAR(loadoutSelector) {
					displayName = CSTRING(loadoutBaseAction_DisplayName);
					condition = QUOTE([ARR_2(_target,_player)] call FUNC(canDoLoadoutActions));
					statement = "";
					icon = QPATHTOEF(main,data\bagigi.paa);
					insertChildren = QUOTE([ARR_2(_target,_player)] call FUNC(loadoutChildrenActions));
					exceptions[] = {"isNotInside"};
				};
			};
		};
	};

	// Custom BoB loadout crate
	#define LOADOUT_BOX_ACTIONS class ACE_Actions { \
		class ACE_MainActions { \
			condition = QUOTE(true); \
			displayName = "Interactions"; \
			distance = 5; \
			selection = ""; \
			class GVAR(modBaseAction) { \
				displayName = "Blue On Blue"; \
				condition = QUOTE(true); \
				statement = ""; \
				icon = QPATHTOEF(main,data\bagigi.paa); \
				exceptions[] = {"isNotInside"}; \
				class GVAR(squadTypesSelector) { \
					displayName = CSTRING(squadTypeSelectorBaseAction_DisplayName); \
					condition = QUOTE([ARR_2(_target,_player)] call FUNC(canDoSquadTypeActions)); \
					statement = ""; \
					icon = ""; \
					insertChildren = QUOTE([ARR_2(_target,_player)] call FUNC(squadTypeSelectorChildrenActions)); \
					exceptions[] = {"isNotInside"}; \
				}; \
				class GVAR(loadoutSelector) { \
					displayName = CSTRING(loadoutBaseAction_DisplayName); \
					condition = QUOTE([ARR_2(_target,_player)] call FUNC(canDoLoadoutActions)); \
					statement = ""; \
					icon = ""; \
					insertChildren = QUOTE([ARR_2(_target,_player)] call FUNC(loadoutChildrenActions)); \
					exceptions[] = {"isNotInside"}; \
				}; \
			}; \
		}; \
	}

	class B_supplyCrate_F;
	class GVAR(loadoutBoxBig): B_supplyCrate_F {
		displayName = CSTRING(loadoutBoxBig_DisplayName);
		author = ECSTRING(main,Author);

		LOADOUT_BOX_ACTIONS;

		class TransportWeapons {};
		class TransportMagazines {};
		class TransportItems {};
		class TransportBackpacks {};
	};
	class Box_NATO_Support_F;
	class GVAR(loadoutBoxSmall): Box_NATO_Support_F {
		displayName = CSTRING(loadoutBoxSmall_DisplayName);
		author = ECSTRING(main,Author);

		LOADOUT_BOX_ACTIONS;

		class TransportWeapons {};
		class TransportMagazines {};
		class TransportItems {};
		class TransportBackpacks {};
	};
};
