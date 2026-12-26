# Bagigi's Blue-On-Blue TvT Framework

This is a framework to easily edit TvT missions for Arma 3, by the [https://units.arma3.com/unit/bagigi](Bagigi Arma 3 Community).

## Features

It provides "setup" modules to configure:
- The duration of the entire mission and preparation phases for each faction;
- 3D spawn areas, which players spawned within cannot leave before their prep phase is over;
- Which units are "Side Leaders";

As well as "objective" modules, which create Task that can be viewed by players on their maps. Currently supported objective types are:
- Capture Unit, where the selected faction must move a unit/object into the module's area before the time runs out;
- Conquer Area, where any faction needs to have more players than the other 2 factions in the module's area to win the points (also supports setting a "controlling faction" which will win the objective even just by keeping other factions out of it);
- Destroy Unit, where the selected faction must kill/destroy the synced unit/object within the specified time (also supports setting a "protecting faction" which will receive the inverse task);

It also provides a system for the mission editor to limit available loadouts, by defining:
- The "squad types" available for each faction and how many of each can be selected, via a data structure in `init.sqf`;
- The loadouts available to each squad type (referencing ACE Default loadouts saved in the mission) and how many can of each can be taken;
During the prep phase, the designated Side Leader can then use ACE Interactions to assign squad types to the existing Squads of his faction, followed by the Squad Leaders being able to assign the available loadouts to their subordinates, or the suborinates assigning their own loadout themselves from a box.
