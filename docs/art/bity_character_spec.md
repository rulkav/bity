# B.I.T.Y. Character Production Specification

This pack now contains REAL non-empty reference images.

Important status:
- The PNG reference sheets are concept/reference assets generated for design alignment.
- They are NOT yet a final separated vector rig.
- `bity.riv` cannot be truthfully fabricated from a flat reference sheet; it must be created in Rive after the character is separated/rigged.
- `bity_animation_source.svg` is therefore intentionally NOT included as a fake file.

## Runtime target
Final production runtime asset:
`assets/characters/bity/rive/bity.riv`

## Required semantic states
- idle
- curious
- thinking
- scanning
- confused
- success
- excited
- warning
- damaged
- wakeUp
- connectionEstablished
- moduleInstall
- moduleActivated

## Suggested rig layers
BITY_ROOT
- body
- torso_shell
- chest_core
- backpack
- head
- head_shell
- face_screen
- eye_left
- eye_right
- antenna_base
- antenna_tip
- arm_left
- forearm_left
- hand_left
- arm_right
- forearm_right
- hand_right
- leg_left
- foot_left
- leg_right
- foot_right
- upgrade_visuals

## Upgrade attachment anchors
- head_left_sensor
- head_right_sensor
- antenna_top
- antenna_base
- chest_core
- chest_left
- chest_right
- back_module
- wrist_left
- wrist_right

## Rule
Generated concept art is the visual reference. Gameplay code must use a semantic character controller so the reference/placeholder can later be replaced by the final Rive asset without changing educational gameplay code.
