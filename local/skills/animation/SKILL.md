---
name: animation
description: The twelve principles of animation applied to 2D sprites and 3D rigid rigs, with review checks. Use when planning, generating, reviewing, or tuning character animation.
---

# Animation

The twelve principles from Thomas and Johnston's _The Illusion of Life_. Each principle names its meaning, how it is expressed in 2D sprites, how it is expressed in 3D rigid rigs, and what to check in review.

A 3D rigid rig is a rig of rigid parts on joints, such as Roblox R6. Its parts never deform, so a principle that 2D expresses by changing the drawing is expressed in 3D through pose, spacing, timing, the camera, and effects. Never port a 2D technique to a rigid rig.

For Roblox R6 keyframe data, read `references/r6.md`.

Animate by posing the rig. Pose it for each key pose, look at the pose on the rig, and adjust it until it reads; the clip is those poses. Add a breakdown pose only where the motion between two keys reads wrong.

Apply every principle to every clip and run its check before delivering. Treat a review note as a symptom of a principle and fix that principle everywhere it applies.

## Posing rigid rigs

- Write each part's rotation about the character's own axes, pitch first, then yaw about the vertical, then roll. Yawing after pitching turns a leaning torso; the other order tips it sideways. Write moves along the same axes.
- Convert to a joint's frame by conjugating with the joint's rest rotation `J`: rotation `J⁻¹ · R · J`, move `J⁻¹ · m`.
- Mirror a pose by reflecting it across the character's side-to-side axis and swapping left and right.
- When one block stands for a two-segment limb, it reads as the forearm or the shin, with the upper arm or thigh implied. Place it with rotation and move together where the joint can move. A block that only swings from its joint reads as a stiff whole limb, which suits few motions.

## Squash and stretch

- Meaning: shapes compress on impact and elongate with speed, keeping their volume, which shows weight and flexibility.
- 2D: deform the drawing. Squash on landing and impact, stretch on fast motion. Smears are its extreme: an elongated in-between, multiples of the moving part along its path, or a filled arc of its sweep, shown for one or two drawings in the fastest part of the motion.
- 3D rigid: parts cannot deform. Push the extreme poses further (full extension, deep crouch), widen the spacing between keys on fast frames, and convey impact with the camera. Smears become trails or beams on the moving part, afterimage copies of a part held for a frame, and held extreme poses.
- Check: fast motion reads as fast at game speed; nothing looks like a slide between two still poses.

## Anticipation

- Meaning: a preparatory move in the opposite direction before the main action.
- 2D: the striking limb pulls back, the body coils or drops, and the first startup drawing already differs clearly from the resting pose.
- 3D rigid: the same wind-up in the pose, keyed before the strike.
- Check: no startup drawing or key looks like the resting pose; every strike has a visible wind-up.

## Staging

- Meaning: present one idea at a time so it reads unmistakably.
- 2D: the silhouette reads at the size the sprite is shown; the striking limb stays clear of the body and never tangles across the torso.
- 3D rigid: the silhouette reads from the camera angle the game uses; the strike side is kept clear of the body.
- Check: each frame or key reads as a silhouette alone.

## Straight ahead and pose to pose

- Meaning: straight ahead draws every frame in order; pose to pose sets the key poses first and fills between them.
- 2D: plan the keys (anticipation, contact, end of recovery) before breakdowns and in-betweens, so the move keeps its shape and length.
- 3D rigid: block the key poses first, then breakdowns, then polish.
- Check: the keys alone already tell the move.

## Follow through and overlapping action

- Meaning: parts keep moving after the body stops, and parts move at different rates.
- 2D: hair, clothing, and loose items trail the motion and settle after it; the body leads and the limb follows.
- 3D rigid: offset the keys between parts (torso, then arm, then accessories settling); anything that can swing settles after the stop.
- Check: nothing stops dead on the same frame as everything else.

## Slow in and slow out

- Meaning: motion eases out of and into poses.
- 2D: more drawings near the key poses and fewer in the fast middle, which is where smears go.
- 3D rigid: an easing style on each key that matches the motion.
- Check: holds sit near the keys, and the fast middle is fast.

## Arcs

- Meaning: natural motion follows curved paths.
- 2D: a fist or foot travels on a curve between drawings, never on a straight line.
- 3D rigid: rotation around a joint already makes arcs; check that the path of a part through space is curved where it should be.
- Check: trace the leading point across frames; it curves.

## Secondary action

- Meaning: supporting actions that add to the main action without competing with it.
- 2D: the off arm guards, the face reacts.
- 3D rigid: the off arm guards, the head and torso react.
- Check: the secondary action never hides or contradicts the main one.

## Timing

- Meaning: the number of frames for an action sets its weight and speed.
- 2D: hold each drawing for the frames that fit the motion; a combat move's contact pose shows exactly while it can hit.
- 3D rigid: the spacing between keys sets the timing; a combat move's contact key lands on its active frames.
- Check: timing is counted in frames, and the contact pose matches the frames where the move can hit.

## Exaggeration

- Meaning: push poses and motion past realism so they read clearly.
- 2D: poses past realistic, smears larger than the body.
- 3D rigid: overshoot past the end pose and settle back, pause on hits, shake the camera.
- Check: the motion still reads when shown small and fast.

## Solid drawing

- Meaning: forms keep their volume, weight, and anatomy from every angle.
- 2D: consistent proportions and clothing across drawings; every limb leaves its own shoulder or hip with the joint visible; nothing appears, vanishes, or doubles.
- 3D rigid: parts stay attached at their joints and never pass through each other.
- Check: count the limbs in every frame; check where each one attaches.

## Appeal

- Meaning: the character is pleasing and readable, and has personality.
- 2D: on-model in every drawing, with clear shapes and an expressive face.
- 3D rigid: clear, characterful poses and motion.
- Check: every frame is on-model and readable.
