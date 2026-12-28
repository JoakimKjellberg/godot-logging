# Logging

## About

This is a physics-based vehicle simulation game I've been working on for some
time. It lets you drive cars and trucks, tow trailers, and handle various types
of cargo.

The project started as a way to experiment with multi-link trailer combinations,
allowing several trailers to be connected in a single setup. It has since grown
to include features such as vehicle-mounted cranes, which can be used to load
and unload materials onto trucks.

## License

This project is proprietary and all rights are reserved. You are welcome to
explore and study the source code, but copying, modifying, redistributing, or
publishing derivative works is not permitted.

See the [LICENSE](LICENSE.md) file for full licensing terms.

## Notes to self

### Importing models

- Models can be found on www.sketchfab.com. and www.turbosquid.com.
- .gltf can be imported in Blender. The model won't show the textures, but they
  will be visible in Godot.
- Instructions for Godot can be added as a prefix in the objects' name, such as
  "-noimp", "-vehicle" and "-wheel".
- Divide the models' parts into separate objects like so:
  - Select the object and switch from "Object Mode" to "Edit Mode" (Tab).
  - Select all vertices that make up the part (a few is enough and the rest can
    be merged later).
  - Press "P" (Separate) and choose "Selection". In "Object Mode" it can be seen
    that these were now broken out to a separate object.
  - If one part was broken out to many objects (always easy to miss some
    vertices), select the object (in Object Mode!) and, with the mouse hovering
    in the 3D space (important!), press Ctrl+J to join/merge them into one.
  - Save and switch to Godot. Godot will detect the change and update the
    models.
  - To properly see all the sub-components of the model in Godot, right-click
    the .gltf file and choose "New Inherited Scene".
- Sometimes, the scale of the object is off. Even though the scales (Object
  Mode, press N) are all set to 1.0, they sometimes need to be aligned.
  - Select all objects and press Ctrl+A to open the Apply menu and select
    "Scale".
  - Save and check that Godot now gets the correct size of the model.
- Make the wheel a sub-object of the vehicle to make Godot do the same.
  - In one model, the wheel wouldn't properly become a direct child of the
    vehicle body in Godot even though that was the case in Blender. I had to
    click the object's icon with the 7 dots and remove it from a certain
    "vertex group". That allowed Godot to separate them properly.
  - This time, I managed to select the mesh group and *then* the vehicle and (in
    Object Mode) click Ctrl+P and choose "Object (keep transform)". This moves
    the objects into the last one.
- To get the VehicleWheel3D in Godot to line up with the wheel's mesh, the
  origin has to be moved.
  - Go to Edit Mode and move the 3d cursor. This can be done by selecting
    vertices around the center and press Shift+S -> Cursor to Selected.
  - In Object Mode, select Object -> Set Origin -> Origin to 3D Cursor.
  - If the wheel object in Blender has some sub-node "Modifiers -> Armature",
    right-click the armature and delete it. One model I edited had scale
    applied to the object's location because of this armature.
- **TODO**: I have not yet solved the issue where the root node is imported as
  a Node3D instead of a VehicleBody3D. What I have done is to make the scene no
  longer inherit from the model (Make Local), but the problem is that updates to
  the model aren't automatically added to the scene in Godot.
