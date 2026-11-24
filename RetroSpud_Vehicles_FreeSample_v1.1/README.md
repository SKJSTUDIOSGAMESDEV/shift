# Retro Spud Vehicles: free sample (v1.1)

One vehicle from the 100-vehicle pack, free: the **Muscle Fastback**. It is the same file as in the full pack, so what
you see here is what the other 99 are like: doors, hood and trunk open, the front wheels steer, all wheels spin, the
lamps are separate light groups, there is an interior and an engine under the hood, and it comes with its 14 rim
styles and can be repainted.

- 26,220 triangles, one 2048x1024 colour texture, 8 materials
- 4.85 m long, 2.22 m wide, 1.36 m high
- joints: hinge_door_l, hinge_door_r, hinge_hood, hinge_trunk, pivot_steer_fl, wheel_fl, wheel_rl, pivot_steer_fr, wheel_fr, wheel_rr, steering
- light groups: head, interior, reverse, tail, turn_l, turn_r

The full pack: https://retro-spud.itch.io/pixel-motors-vehicle-pack

## Folder layout

```
GLB/Muscle_Fastback.glb                 textures embedded, nearest-neighbour sampler and joint data stored in the file
GLB/Rims/, FBX/Rims/                 the 14 rim styles          GLB/Paint/, FBX/Paint/   the paint mask
FBX/Muscle_Fastback.fbx                 the same model; Muscle_Fastback_Atlas.png and Muscle_Fastback_Lights.png sit next to it
Data/vehicles.json                   the joints (kind, axis, limits), size and materials - for your own tools
Engines/Unity/                       RetroSpud_Vehicles_Sample_Muscle_Fastback.unitypackage: prefab, materials, VehicleRig script
Engines/Godot/addons/                import script + RetroSpudVehicle rig script
Engines/Unreal/README.md             import settings
```

Use **one** of the two model folders: `GLB/` for Godot, the web and Blender; `FBX/` for Unity and Unreal (both also
read GLB through their glTF importers).

## How a vehicle is built

```
<Name>                    root: on the ground, under the middle of the vehicle
  body                    the fixed shell (and everything bolted to it)
    hinge_door_l / _r     front doors            hinge_door2_l / _r   rear or side doors (some slide)
    hinge_hood            hood                   hinge_trunk ...      trunk lid, tailgate, rear doors, ramps
    pivot_steer_fl / _fr  steering pivots   ->   wheel_fl / wheel_fr  front wheels (children of the pivots)
    wheel_rl / wheel_rr   rear wheels            wheel_r2l / _r2r     second rear axle on the big trucks
    steering              the steering wheel     hinge_lamp_l / _r    pop-up headlamps (two sports cars)
```

- Each joint is a node with its pivot in the right place (hinge line, axle centre, kingpin), and one mesh.
- **Units are metres. +Y is up, +Z is the nose, +X is the vehicle's left** in the GLB (glTF is right-handed). Unity
  and Unreal convert this on import; the nose still points along their forward axis as described in each engine note.
- Joint data: `kind` (`hinge`, `slide`, `steer`, `spin`, `steer_wheel`, `popup`, `slew`, `body`), `axis` in the
  joint's own space, `open` (the fully open angle in degrees), `min` / `max`, and for sliding doors `travel` (metres)
  and `out` (the sideways step before the door runs along the body). In the GLB it is in each node's `extras`; for
  FBX use `Data/vehicles.json`. The Unity and Godot kits read it for you.
- Angle signs (GLB frame): positive opens a hinge; `steer` positive turns the wheels to the vehicle's left; `spin`
  positive rolls forward; `steer_wheel` positive turns the rim clockwise as the driver sees it.
- Work equipment has joints too: the dump bed and its ram, crane boom and slewing ring, bucket-truck boom, snow plow,
  tow deck, mixer drum, sweeper brooms, tool lockers. This sample has none of those; they are on the work trucks of the full pack.

## Materials and lights

Every vehicle has at most four kinds of material, all on the same texture:

| Material | Use | Engine setting |
|---|---|---|
| `<Name>_Body` | everything opaque | opaque |
| `<Name>_Cutout` | grilles, mesh, racks | alpha test at 0.5 |
| `<Name>_Glass` | windows | alpha blend |
| `<Name>_Light_<group>` | lamp lenses, one per group | opaque, emissive map `<Name>_Lights.png` |

Light groups: `head`, `tail`, `turn_l`, `turn_r`, `reverse`, `marker`, `interior`, and on service vehicles
`beacon_a`, `beacon_b`, `aux` and `sign`. Not every vehicle has every group; `CONTENTS.csv` lists them. They ship **switched off** (emissive strength 0). Raise the emissive strength of a
group's material to switch it on; blink the turn signals and beacons from your own code.

No material is double sided: faces that are seen from both sides (glass, grilles) have real back faces, so the stock
materials of every engine work.

## Rims and paint

**Rims.** `<Name>_Rims` holds one mesh per wheel and style, named `<wheel joint>__<style>` (`wheel_fl__mag5`). Each mesh
is in the space of that wheel joint, so swapping a rim is replacing the mesh on the joint node; nothing has to be
moved. Wheels that are identical are stored once: `rim_map` in `Data/vehicles.json` (and in the GLB root node's
`extras`) says which stored mesh each wheel joint uses, e.g. `wheel_rl -> wheel_fl`. Dual rear wheels are one mesh.
Styles: `beadlock`, `deep_dish`, `five_spoke`, `full_cover`, `mag5`, `mesh`, `moon`, `rally`, `slot_mag`, `steel_cap`, `steelie`, `turbine`, `wagon`, `wire`. The rims use their own small texture (`<Name>_Rims_Atlas.png`) and one or two materials
(`<Name>_Rims_Body`, `<Name>_Rims_Cutout`).

**Paint.** A paint is five colours from dark to light (`Data/paints.json`, 37 of them). `<Name>_Paint.png` has
the same size as the colour texture and marks the body paint: value `25 * k`, where `k` 1-5 is the step of the main
colour and 6-10 the step of the second colour (roof, stripes, two-tone lower body); 0 is not paint. To repaint, copy
the colour texture and write `paints[colour][k - 1]` (or `[k - 6]`) into every marked texel. Each vehicle's own
colours are `paint` and `paint2` in `Data/vehicles.json`. The Unity and Godot kits do all of this for you:
`SetRims("mag5")` / `SetPaint("navy", "cream")` in Unity, `set_rims("mag5")` / `set_paint("navy", "cream")` in Godot,
and an empty name goes back to the original.

## Texture settings (important)

These are pixel-art textures. In any engine set **filtering to Point / Nearest**, **no mipmaps**, **no compression**
(or a lossless format) and **no resizing**. With bilinear filtering or compression the models look blurry and the
edges of colour blocks bleed. The Unity and Godot kits do this for you.

## Using it in your engine

**Unity** (built and checked with Unity 6, version 6000.4, built-in render pipeline): import `Engines/Unity/RetroSpud_Vehicles_Sample_Muscle_Fastback.unitypackage` and drag `RetroSpud/Vehicles/Prefabs/Muscle_Fastback` into a scene. The prefab has a `VehicleRig` component with sliders for doors, hood, trunk and steering, `Roll(metres)` for the wheels and `SetLight("head", true)` for the lamps, `SetRims("mag5")` and `SetPaint("navy")`. On URP or HDRP run Unity's material converter on the `Materials` folder. (The full pack also has a demo scene with all 100 vehicles.)

**Godot** (checked with 4.7; needs a version that imports glTF `extras`, 4.4 or newer): copy `Engines/Godot/addons/retro_spud_vehicles` into your project's `addons` folder and the
GLBs anywhere. Set the import script once (Project Settings > Import Defaults > Scene > Import Script > Path:
`res://addons/retro_spud_vehicles/vehicle_post_import.gd`) and reimport. Every vehicle scene then has the
`RetroSpudVehicle` script on its root: `doors`, `hood`, `trunk`, `steer`, `roll(metres)`, `set_light("head", true)`,
`set_rims("mag5")`, `set_paint("navy")`. Keep the `Rims` and `Paint` folders next to the GLBs: the script looks for
`Rims/<Name>_Rims.glb` and `Paint/<Name>_Paint.png` beside the vehicle's file.

**Unreal**: see `Engines/Unreal/README.md`.

**Anything else**: load the GLB. Rotate a joint node about its `axis` (joint space) by up to `open` degrees.

## Not included

- No colliders, LODs or physics setup. Wheel radius is in the joint data (`radius_m`) for your own vehicle physics.
- The driver shown in store pictures is a separate character and is not in this download.

## Licence and contact

See `LICENCE.txt`. Questions and support: retrospud3d@gmail.com
