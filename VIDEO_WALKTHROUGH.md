# Project 3 – Code Walkthrough Video Script

**Limit: 10:00. Planned: 8:30**, leaving 1:30 of buffer.
Narrate in your own voice and your own words. The assignment gives no credit for only reading code aloud, so use the **Say** text as talking points and explain *why*.

## Before recording

- Open these tabs in your code editor, in this order: `RotatingBox.cs`, `BoxProximity.cs`, `MagicBall.cs`, `LighthouseToggle.cs`, `PlayerInput.cs`, `PlayerController.cs`, `QualitySettingCheck.cs`, `NVWaterShaders.cs`, `PostProcessingFactory.cs`, `Project3Water.shader`.
- In Unity: open `Assets/Scenes/Project3.unity`, the **Animator** window (`Ellen.controller`, MeleeCombatSM), the **Animation** window and the **Game** view.
- Turn on line numbers and zoom the editor font.
- Test left and right clicks first.
- Also test a right click right after spawning, while Ellen is still idle.

## Timeline

| Time | Section | Length |
|---|---|---|
| 0:00 | Intro | 0:30 |
| 0:30 | Deadly box | 1:15 |
| 1:45 | Magic ball | 0:50 |
| 2:35 | Lighthouse | 0:40 |
| 3:15 | PlayerInput | 0:35 |
| 3:50 | PlayerController | 1:05 |
| 4:55 | Compatibility fixes and water shader | 0:50 |
| 5:45 | **Full interaction: right mouse button** | 2:30 |
| 8:15 | Wrap-up | 0:15 |

---

## 0:00 – Intro (Game view)

**Say:** "This is my Project 3 adventure game, built on the 3D Game Kit in URP. It has a night skybox, a spinning box that kills Ellen, a magic ball, a lighthouse, and separate left and right click combos. I used AI tools to help write code, and I'll explain how it works."

## 0:30 – Deadly box

**Show `BoxProximity.cs` lines 9–19.**
**Say:** "This sits on a large invisible sphere trigger around the box. Unity calls `OnTriggerEnter` when something enters and `OnTriggerExit` when it leaves. I check for a `PlayerController` so only Ellen counts, then call `SetNear` with true or false."

**Show `RotatingBox.cs` lines 12–15.**
**Say:** "`SetNear` doesn't rotate anything itself. It sets the Animator bool `Spinning`."

**Show in Unity (select DeadlyBox):** the `BoxSpin` clip in the Animation window and `BoxController` with Idle ⇄ Spin.
**Say:** "The rotation is a keyframe animation: Y goes from 0 to 360 degrees in two seconds and loops. The bool switches between Idle and Spin."

**Show `RotatingBox.cs` lines 18–29.**
**Say:** "The box also has a slightly larger trigger for touching. Line 26 returns early if Ellen is already invulnerable, meaning dying or respawning. Without it, `Die` could fire again and restart the death animation forever. Line 28 calls `Die`, which plays EllenDeath and respawns her."

## 1:45 – Magic ball

**Show `MagicBall.cs` lines 18–22.**
**Say:** "`Awake` takes a copy of the material, so I don't change the asset on disk, and turns on emission."

**Lines 24–29.**
**Say:** "Every frame, time times `hueSpeed`, wrapped between 0 and 1, picks a hue. I apply it to the base color and, multiplied by an intensity, to the emission. Values above 1 are what the Bloom effect in the URP Volume turns into a glow."

**Lines 31–36.**
**Say:** "When Ellen enters the trigger, it plays the particle burst and the sound."

**Show:** the Bloom Volume in the Inspector for a few seconds.

## 2:35 – Lighthouse

**Show `LighthouseToggle.cs` lines 11–17.**
**Say:** "`m_On` stores the state. While it's true, `Update` rotates the lamp around the world Y axis. Multiplying by `deltaTime` keeps the speed the same at any frame rate."

**Lines 20–25.**
**Say:** "When Ellen touches the tower's trigger, line 23 flips `m_On`. Line 24 enables or disables the spotlight. The rotation stops because the `if` in `Update` is now false. Touching again flips it back."

**Show:** the two capsule colliders on Lighthouse. "The smaller one is solid, the larger one is the trigger."

## 3:15 – PlayerInput (modified)

**Show `PlayerInput.cs` lines 23 and 58–61.**
**Say:** "I added a flag for the right button and a property that returns false when input is blocked, like the existing left attack."

**Lines 100–106 and 120–127.**
**Say:** "`GetMouseButtonDown(1)` is the right button. A coroutine holds the flag true for 0.03 seconds. Input is read in `Update`, but the controller reads it in `FixedUpdate`, so this short window makes sure the click isn't missed."

I also set **Active Input Handling** to **Both** in Project Settings, because keyboard and mouse weren't reaching the game with the old setting.

## 3:50 – PlayerController (modified)

**Show line 82.** "A hash for my new trigger, `MeleeAttackRight`."

**Lines 190–199.**
**Say:** "Each physics step stores how far through the current animation we are in `StateTime`, clears both attack triggers so old clicks don't pile up, then sets the trigger for whichever button was pressed."

**Lines 684–691, then 576–626.**
**Say:** "`Die` sets the Death trigger and makes Ellen invulnerable. The Animator plays EllenDeath and moves to the BeginResapwn state, where a state machine behaviour calls `Respawn`. The coroutine fades out, moves Ellen to the checkpoint, sets the Respawn trigger and fades in."

**Line 479.**
**Say:** "Right click also counts as input here. Without it, Ellen stayed stuck in her long idle when I right-clicked. In the Animator I also moved my transition above IdleSM's unconditional one, because Unity takes the first transition that matches."

**Lines 605–608.**
**Say:** "My change: the CharacterController is disabled during the teleport, otherwise it can override the new position."

*(I also removed an unused `using UnityEngine.XR.WSA;` line that no longer compiled.)*

## 4:55 – Compatibility fixes and water

**`QualitySettingCheck.cs` lines 41–48.** "This skips missing references. I removed the water's mirror script, which errored in URP, and the empty reference then broke my build."

**`NVWaterShaders.cs` lines 196 and 201.** "The imported asset used `GetInstanceID`, which is an error in my Unity version. It only builds object names, so I replaced it with `GetHashCode`."

**`PostProcessingFactory.cs`.** "An unused example editor script that didn't compile, so I disabled it with `#if false`."

**`Project3Water.shader`** (show the `frag` function).
**Say:** "The water shader scrolls two normal maps in different directions to make ripples, reflects the sky more at shallow viewing angles, which is the fresnel effect, and adds a highlight from the main light."

## 5:45 – Full interaction: right mouse button

### Step 1 – Click (`PlayerInput.cs` line 100)
**Say:** "I press the right mouse button. In `Update`, this line detects it."

### Step 2 – Flag (lines 105, 120–127, then 60)
**Say:** "It starts `AttackRightWait`, which sets `m_AttackRight` true for a moment. The `AttackRight` property exposes it if input isn't blocked."

### Step 3 – Trigger (`PlayerController.cs` lines 198–199)
**Say:** "In the next physics step, if `AttackRight` is true and Ellen can attack, the controller sets the `MeleeAttackRight` trigger. This is where the code hands over to the Animator."

### Step 4 – Leave locomotion (Animator window)
**Show:** LocomotionSM, then the base layer.
**Say:** "In LocomotionSM, my exit transitions from Idle and Locomotion use `MeleeAttackRight`. On the base layer, a transition with the same condition goes straight to EllenCombo3, skipping Combo1."

If Ellen is in the long idle (IdleSM) instead, line 479 sets `InputDetected`, the idle state exits, and the IdleSM → EllenCombo3 transition is taken.

### Step 5 – Combo3 to Combo4 (inside MeleeCombatSM, click the arrow)
**Say:** "Combo3 goes to Combo4 only if I right-click again while `StateTime` is between 0.45 and 1. Otherwise it exits when the animation finishes, or earlier if I'm moving."

### Step 6 – Contrast with left click
**Show:** the Combo1 → Combo2 arrow, then point out there is no Combo2 → Combo3 arrow.
**Say:** "Left click uses `MeleeAttack` for Combo1 to Combo2. I removed the link from Combo2 to Combo3, so the two buttons have separate combos."

### Step 7 – Show it running
Keep the Animator visible beside the Game view. Move a step, right-click twice with the second click late in the first swing, and point at the highlighted states. Then left-click twice.

## 8:15 – Wrap-up

**Say:** "So input is detected in `PlayerInput`, `PlayerController` turns it into an Animator trigger, and the transitions decide which clips play. Thanks for watching."

---

## If you run long
Cut in this order: water shader, compatibility fixes (one sentence each), Bloom and collider views. Keep every script you changed on screen and keep the full interaction.

## Check you can answer
- Why does Ellen need trigger colliders? She uses a CharacterController with no Rigidbody, so I detect touches with `OnTriggerEnter`.
- Trigger or bool parameter? A trigger fires once and is consumed; a bool (`Spinning`) stays until changed.
- Why `Time.deltaTime`? It makes rotation speed independent of frame rate.
