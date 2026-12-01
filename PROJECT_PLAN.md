# Project 3 – Step-by-Step Plan

Environment note: project is Unity 6000.6.4f1 + URP 17.6 (assignment tested on 6000.3.17f1; newer versions may show errors – fix as found).

## Step 0 – Setup / rendering health
1. Open `Assets/3DGamekit/Scenes/_TemplateScene.unity` and save a working copy as `Assets/Scenes/Project3.unity`.
2. Confirm URP asset is assigned (Graphics + Quality settings). Fix pink materials (convert/replace shaders with URP equivalents; Edit > Rendering > Materials > Convert).
3. Check console for compile errors from 3D Game Kit under this Unity version.
4. Remove the stray test Cube from SampleScene (not used).

## Step 1 – Skybox (8 pts)
1. Locate `FS002_Night.mat` (Fantasy Skybox Free package). NOT currently in project -> needs importing (Asset Store / My Assets).
2. Assign in Lighting > Environment > Skybox Material; confirm CameraBrain Background Type = Skybox.

## Step 2 – Rotating deadly box (20 pts)
1. Create Cube on Environment layer; small solid collider + larger trigger collider.
2. Keyframe animation clip `BoxSpin` (Y 0->360, loop) + Animator controller with Idle <-> Spin (bool `Spinning`).
3. Script `RotatingBox.cs`: trigger enter near-zone sets Spinning; exit clears. Touch zone calls `PlayerController.Die()` (respawns at Checkpoint).

## Step 3 – Magic ball (16 pts)
1. Sphere with emissive URP Lit material + texture; animate color/emission (animation clip on material or script-driven hue).
2. Global Volume with Bloom override.
3. Script `MagicBall.cs`: OnTriggerEnter -> particle burst + AudioSource sound.

## Step 4 – Combo split (16 pts)
1. Duplicate Ellen.controller (Ctrl+D) as backup.
2. Add int/trigger params `LeftAttack`, `RightAttack`; in MeleeCombatSM add transitions -> Combo1->Combo2 (left) and Combo3->Combo4 (right).
3. Edit `PlayerInput.cs`: left mouse sets left param, right mouse sets right param.

## Step 5 – Lighthouse (20 pts)
1. Build tower from primitives + Spot Light on top, `RotateLight` script (continuous rotation).
2. `Lighthouse.cs`: OnTriggerEnter toggles light.enabled and rotation on/off.

## Step 6 – Polish / deliverables
1. Playtest each feature. 2. Build Windows standalone. 3. Record gameplay + code walkthrough videos (user). 4. Zip Assets/Packages/ProjectSettings only.
