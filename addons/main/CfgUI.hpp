class RscText;
class RscListBox;

class GVAR(missionRecapRscText): RscText {
	font = "PuristaMedium";
	shadow = 1;
	sizeEx = 0.035;
	colorText[] = {1, 1, 1, 1};
	colorBackground[] = {0, 0, 0, 0};
};

class GVAR(missionRecapRscListBox): RscListBox {
	font = "PuristaMedium";
	sizeEx = 0.03;
	rowHeight = 0.04;
	colorText[] = {1, 1, 1, 1};
	colorBackground[] = {0.05, 0.05, 0.05, 0.92};
	colorSelectBackground[] = {0.18, 0.18, 0.18, 1};
	colorSelectBackground2[] = {0.18, 0.18, 0.18, 1};
	colorSelect[] = {1, 1, 1, 1};
	colorSelect2[] = {1, 1, 1, 1};
};

class GVAR(missionRecap) {
	idd = MISSION_RECAP_DISPLAY_ID;
	movingEnable = 0;

	class ControlsBackground {
		class Background: GVAR(missionRecapRscText) {
			idc = -1;
			x = "0.02 * safezoneW + safezoneX";
			y = "0.02 * safezoneH + safezoneY";
			w = "0.96 * safezoneW";
			h = "0.96 * safezoneH";
			colorBackground[] = {0.025, 0.025, 0.025, 0.96};
		};
	};

	class Controls {
		class Title: GVAR(missionRecapRscText) {
			idc = 44000;
			text = CSTRING(missionRecap_Title);
			style = 2;
			sizeEx = 0.1;
			x = "0.08 * safezoneW + safezoneX";
			y = "0.045 * safezoneH + safezoneY";
			w = "0.84 * safezoneW";
			h = "0.07 * safezoneH";
		};

		class Countdown: GVAR(missionRecapRscText) {
			idc = 44001;
			style = 0;
			sizeEx = 0.03;
			x = "0.055 * safezoneW + safezoneX";
			y = "0.045 * safezoneH + safezoneY";
			w = "0.22 * safezoneW";
			h = "0.06 * safezoneH";
		};

		class WestHeader: GVAR(missionRecapRscText) {
			idc = 44210;
			style = 2;
			sizeEx = 0.04;
			x = "0.055 * safezoneW + safezoneX";
			y = "0.14 * safezoneH + safezoneY";
			w = "0.27 * safezoneW";
			h = "0.06 * safezoneH";
			colorBackground[] = {0.12, 0.25, 0.5, 0.95};
		};
		class WestScore: WestHeader {
			idc = 44211;
			sizeEx = 0.028;
			y = "0.205 * safezoneH + safezoneY";
			h = "0.055 * safezoneH";
			colorBackground[] = {0.06, 0.06, 0.06, 0.9};
		};
		class WestObjectives: GVAR(missionRecapRscListBox) {
			idc = 44212;
			x = "0.055 * safezoneW + safezoneX";
			y = "0.27 * safezoneH + safezoneY";
			w = "0.27 * safezoneW";
			h = "0.23 * safezoneH";
		};
		class WestSurvivorSummary: WestHeader {
			idc = 44213;
			sizeEx = 0.028;
			y = "0.515 * safezoneH + safezoneY";
			h = "0.05 * safezoneH";
			colorBackground[] = {0.06, 0.06, 0.06, 0.9};
		};
		class WestSurvivors: WestObjectives {
			idc = 44214;
			y = "0.575 * safezoneH + safezoneY";
			h = "0.31 * safezoneH";
		};

		class EastHeader: WestHeader {
			idc = 44220;
			x = "0.365 * safezoneW + safezoneX";
			colorBackground[] = {0.5, 0.12, 0.12, 0.95};
		};
		class EastScore: WestScore {
			idc = 44221;
			x = "0.365 * safezoneW + safezoneX";
		};
		class EastObjectives: WestObjectives {
			idc = 44222;
			x = "0.365 * safezoneW + safezoneX";
		};
		class EastSurvivorSummary: WestSurvivorSummary {
			idc = 44223;
			x = "0.365 * safezoneW + safezoneX";
		};
		class EastSurvivors: WestSurvivors {
			idc = 44224;
			x = "0.365 * safezoneW + safezoneX";
		};

		class GuerHeader: WestHeader {
			idc = 44230;
			x = "0.675 * safezoneW + safezoneX";
			colorBackground[] = {0.12, 0.42, 0.19, 0.95};
		};
		class GuerScore: WestScore {
			idc = 44231;
			x = "0.675 * safezoneW + safezoneX";
		};
		class GuerObjectives: WestObjectives {
			idc = 44232;
			x = "0.675 * safezoneW + safezoneX";
		};
		class GuerSurvivorSummary: WestSurvivorSummary {
			idc = 44233;
			x = "0.675 * safezoneW + safezoneX";
		};
		class GuerSurvivors: WestSurvivors {
			idc = 44234;
			x = "0.675 * safezoneW + safezoneX";
		};
	};
};
