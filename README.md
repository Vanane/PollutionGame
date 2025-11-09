# Pollution Simulator

## Synopsis

You're a bunch of underpaid workers of Black Dyson Society of Miners, sent from planets to planets to install facilities, collect precious mineral and extract them from the planets.

BDSM is specialized in blitz actions. Their unmatched facility power allows for extremely quick installation and collection, at the expense of ruining the local ecosystems completely, rendering the planet inhabitable for a few thousands years.

But you're just not paid enough to care.

## Gameplay

### Description

2D side-view mining game. The players are equipped with a multitool to dig, mine, and build facilities. The objective is to match the production goals, then safely extract all the materials, then if possible, the workers.

Those facilities allow for energy production, resource transformation and assembly, and autodefence.
They are also extremely dirty, and will pollute the surrounding ground over time, as well as the air.

The planet the players land on is inhabited by a species of very territorial insects, on which the pollution has strange and unpredictable effects.
As the players collect resources, builds factories, and extract minerals, they will reach their mission goals, while increasing the level of pollution.

Once their first set ofgoals have been reached, they can decide to leave the planet aboard their ship, or they can keep going. in that case, the company will provide them access to more factories to dig deeper and extract more resources. New objectives are rolled, and they can either reach them again or extract from the planet at any time.

### Main loop

```mermaid
---
config:
    flowchart:
        curve: basis
---
graph TD
Start((("Start"))) --> SelectLoadout

    subgraph Lobby
    SelectLoadout("Select Loadout")
    SelectPlanet("Select Planet")
    StartMission("Start Mission")

    SelectLoadout --> SelectLoadout
    SelectLoadout --> SelectPlanet
    end

	subgraph Mission Engine
	SelectPlanet --> StartMissionEngine
	
	StartMissionEngine("Start Mission Engine")
	StartPeriodicEvents("Start Periodic Events")
	CreatePlanet("Create Planet")
	SpawnFlora("Spawn Flora")
	SpawnFauna("Spawn Fauna")
	
	StartMissionEngine -.New Thread.-> StartPeriodicEvents
	StartMissionEngine --> CreatePlanet --> SpawnFlora --> SpawnFauna --> StartMission
	end
	
    subgraph Mission
    StartMission --> MissionLoop
    MissionLoop{{"Mission Loop"}}
    CollectResources("Collect Resources")
    InstallFacility("Install Facility")
    ExploreMap("Explore Map")
    FightFauna("Fight Fauna")
    ExtractTeam("Extract Team")
    ContinueWithNewObjectives("Continue With New Objectives")

    MissionLoop --> CollectResources
    MissionLoop --"If resources allow it"--> InstallFacility
    MissionLoop --> ExploreMap
    MissionLoop --if objectives reached --> ExtractTeam
    MissionLoop --if objectives reached ---> ContinueWithNewObjectives
    CollectResources & ExploreMap --> FightFauna
    CollectResources & InstallFacility & ExploreMap & FightFauna & ContinueWithNewObjectives --> MissionLoop
    end

End((("End")))
ExtractTeam --> End
```

#### Events

| Name           | Descriptions                                        |
| -------------- | --------------------------------------------------- |
| Fauna outburst | Fauna rushes into facilities to try and attack them |
|                |                                                     |
|                |                                                     |

#### Pollution

All facilities and some weapons produce pollution. 

When the workers first land on the planet, there is basically no hostility from the fauna. But as they start building machinery, the fauna will get startled by the noise, the vibrations and the increasing pollution.

There are several thresholds of pollution, each unlocking stronger enemies.



### Weapons

| Name            | Description |
| --------------- | ----------- |
| Handgun         |             |
| Laser           |             |
| Flamethrower    | Uses fuel   |
| Minigun         |             |
| Rocket Launcher |             |
|                 |             |

### Tools

| Name      | Description                                                  |
| --------- | ------------------------------------------------------------ |
| Multitool | used for digging, mining, choping, welding...And a bit of damage. |
|           |                                                              |
|           |                                                              |



### Facilities

Several facilities can be built across the surface and underground.

Power facilities generate power, their output must be plugged to the power line through power poles.

Production facilities use power and input materials, and output a refined material of a product.

#### Connecting inputs and outputs

Connecting things is done with the multitool. The first click selects an output, the second click selects an input, and if both are compatible, they will be connected.

Visually, this takes the form of either a pipe, a hanging cable, or a conveyor belt in the background or in the foreground.



#### Power

| Name      | Description                                                  |      |
| --------- | ------------------------------------------------------------ | ---- |
| Spaceship | The ship comes with a workbench, an infinite basic power generator, and two basic turrets with infinite ammo |      |
| Burner    | Burns fuel, biomass, anything that can be burnt for heat     |      |
|           |                                                              |      |
|           |                                                              |      |

#### Production

| Name       | Description                                                  |      |
| ---------- | ------------------------------------------------------------ | ---- |
| Workbench  | Manual crafting : ammo, heal, etc.                           |      |
| Drill      | Digs into the ground straight down                           |      |
| Furnace    | Turns metals into ingots                                     |      |
| Fabricator | Automated crafting, some crafts can only be done with fabricators |      |
|            |                                                              |      |
|            |                                                              |      |
|            |                                                              |      |

#### Defence

| Name    | Description                          |
| ------- | ------------------------------------ |
| Wall    | Concrete wall, with or without doors |
| Gatling | Movable manual gatling gun           |
| Turrets | Bullets, rockets, lasers...          |
|         |                                      |



### Resources

| Name                              | Description                            |
| --------------------------------- | -------------------------------------- |
| Fuel : Biomass                    | Wood, grass, wool, meat...             |
| Fuel : Coal                       | More efficient than biomass when burnt |
| Mineral : Rocks                   | Mostly used to make concrete           |
| Mineral : Dirt                    | Useless                                |
| Mineral : Iron                    | Main compound for sturdy frames        |
| Mineral : Copper                  | Conducts electricity very well         |
| Compound (Rocks, Iron) : Concrete | Used for solid ground and walls        |
|                                   |                                        |



## Questions

