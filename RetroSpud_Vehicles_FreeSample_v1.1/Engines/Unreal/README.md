# Retro Spud Vehicles in Unreal Engine

These notes are written from the model data, not from a test inside Unreal. If a step does not match what you see in
your engine version, write to us and we will correct the notes.

## Import

Unreal 5 reads both formats. To keep the moving parts as separate components with their pivots, import the whole
scene, not a single static mesh:

1. **File > Import Into Level...** and pick a file from `GLB/` (or `FBX/` with its PNG textures beside it).
2. Keep the scene hierarchy (do not combine meshes). You get one actor or Blueprint with a component for the body
   and one for each joint: `hinge_door_l`, `hinge_hood`, `pivot_steer_fl`, `wheel_fl` and so on.
3. The models are in metres; Unreal converts to centimetres on import. Imported size should match `size_m` in
   `Data/vehicles.json` (times 100).

A plain static-mesh import with "Combine Meshes" merges the vehicle into one rigid object: fine for parked scenery,
but nothing will open or turn.

## Textures

Open `<Name>_Atlas` and `<Name>_Lights` and set:

- **Filter: Nearest**
- **Mip Gen Settings: NoMipmaps**
- **Compression Settings: UserInterface2D (RGBA)** (or any uncompressed setting)
- sRGB on for both

or assign the texture group **2D Pixels (unfiltered)**.

## Materials

| Material | Blend Mode | Notes |
|---|---|---|
| `<Name>_Body` | Opaque | |
| `<Name>_Cutout` | Masked | Opacity Mask from the texture alpha, clip value 0.5 |
| `<Name>_Glass` | Translucent | Opacity from the texture alpha |
| `<Name>_Light_<group>` | Opaque | Emissive = `<Name>_Lights` texture x a scalar parameter (0 = off) |

Two Sided is not needed: glass and grilles have real back faces.

## Moving parts

Each joint component rotates about the axis given in `Data/vehicles.json` (`axis`, in the joint's own space, glTF
axes: +Y up, +Z nose, +X left) by up to `open` degrees. Unreal's axes differ from glTF (Z up, left-handed), so check
the direction on one door first: if it swings inward, negate the angle. Sliding doors move `out` first, then
`travel` metres along `axis`.
