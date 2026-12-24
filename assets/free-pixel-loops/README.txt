FREE PIXEL LOOPS
20 looping pixel art fires, smoke columns and magic auras for 2D games

What's in here
  flames/   7 fire loops: fire at 32, 48 and 64 px, and blue (frost),
            green (toxic), violet (arcane) and gold at 48 px
  smoke/    6 smoke loops: gray at 32, 48 and 64 px, and dust, green
            (toxic) and steam at 48 px
  auras/    7 aura loops (a glowing ring on the ground with motes rising):
            arcane at 32, 48 and 64 px, and gold, green, frost and fire
            at 48 px
  demo/     a Godot 4 scene: all 20 playing, and a campfire, chimney
            smoke and an aura placed with the Offsets below (F6)

32 px loops have 12 frames, 48 and 64 px have 16, all at 12 fps. They
loop with no jump: the last frame leads straight back into the first.
Set them to loop.

Every effect is a PNG sprite sheet (one row, transparent background)
with a JSON file and a Godot SpriteFrames file (.tres) of the same name
next to it. The JSON has the frame size, frame count, fps, each frame's
x/y, the palette, "loop": true and "origin" (see Where they stand).
File names say the size: flame-fire-64.png is 64 x 64 per frame.

Which to use
  A campfire, brazier or torch: flames/flame-fire-*. A chimney or a
  smoking ruin: smoke/smoke-gray-*. Dust on a road: smoke-dust-48.
  A power-up, a buff or a save point underfoot: auras/aura-*.

Where they stand
  preview.png shows all 20. Each JSON has an "origin": the pixel to put
  on the spot. Flames and smoke stand on their lowest painted row (a
  campfire's logs, a chimney top); an aura's origin is the middle of
  its ring, where the hero's feet go. In Godot, set the sprite's
  Offset y to the number below (frame_height / 2 - origin.y) and its
  position is that spot:

    aura-arcane-32      32 px   origin y 22   offset y   -6
    aura-arcane-48      48 px   origin y 34   offset y  -10
    aura-arcane-64      64 px   origin y 45   offset y  -13
    aura-fire-48        48 px   origin y 34   offset y  -10
    aura-frost-48       48 px   origin y 34   offset y  -10
    aura-gold-48        48 px   origin y 34   offset y  -10
    aura-toxic-48       48 px   origin y 34   offset y  -10
    flame-arcane-48     48 px   origin y 46   offset y  -22
    flame-fire-32       32 px   origin y 30   offset y  -14
    flame-fire-48       48 px   origin y 46   offset y  -22
    flame-fire-64       64 px   origin y 61   offset y  -29
    flame-frost-48      48 px   origin y 46   offset y  -22
    flame-gold-48       48 px   origin y 46   offset y  -22
    flame-toxic-48      48 px   origin y 46   offset y  -22
    smoke-dust-48       48 px   origin y 44   offset y  -20
    smoke-gray-32       32 px   origin y 29   offset y  -13
    smoke-gray-48       48 px   origin y 44   offset y  -20
    smoke-gray-64       64 px   origin y 59   offset y  -27
    smoke-toxic-48      48 px   origin y 44   offset y  -20
    steam-48            48 px   origin y 44   offset y  -20

Godot 4
  Copy the folder into your project, add an AnimatedSprite2D, drag a
  .tres onto its Sprite Frames, and turn on Autoplay (or call play()).
  The .tres already loops at the right speed; its animation is called
  "default". Keep each .tres next to its PNG: it points at the PNG by
  a relative path, which Godot resolves. Set Texture Filter to Nearest
  or they'll look blurry (Project Settings > Rendering > Textures >
  Canvas Textures > Default Texture Filter does it for the whole
  project). Tested in Godot 4.3 to 4.7.
  To see them moving, open demo/demo.tscn and press F6 (Run Current
  Scene). The left side shows all 20, one at a time, with the file
  name; Space or a click shows the next one. The right side has a
  campfire on its logs, smoke on a chimney top and an aura under a
  hero's feet (drawn behind them with show_behind_parent), each placed
  with the Offset from the table. The demo was tested in Godot 4.6.
  Delete demo/ if you don't want it.
  From code, a campfire at a save point:

    var fire := AnimatedSprite2D.new()
    fire.sprite_frames = load("res://free-pixel-loops/flames/flame-fire-48.tres")
    fire.offset.y = -22      # from the table: it stands on fire.position
    fire.position = save_point.position
    add_child(fire)
    fire.play()

  An aura that follows the hero: make it the hero's child, drawn
  behind them, standing on their feet:

    var aura := AnimatedSprite2D.new()
    aura.sprite_frames = load("res://free-pixel-loops/auras/aura-arcane-48.tres")
    aura.offset.y = -10      # from the table
    aura.show_behind_parent = true
    hero.add_child(aura)     # position (0, 0) is the hero's origin; put it at the feet
    aura.play()

Unity
  Import the PNG, Texture Type: Sprite, Sprite Mode: Multiple,
  Filter Mode: Point, Compression: None. Sprite Editor > Slice >
  Grid By Cell Size, using frame_width and frame_height from the JSON.
  Drag the slices into the scene to make a looping animation.

GameMaker
  Create Sprite > Import Strip Image, number of frames = frame_count,
  and set the sprite's speed to the fps from the JSON. GameMaker loops
  sprites already. Set the sprite's origin to the JSON's origin: x is
  the middle (16, 24 or 32 for the 32, 48 and 64 px sizes) and y is in
  the table above. Untick Interpolate colours between pixels in Game
  Options > Graphics or they'll blur.

Defold
  Make a Tile Source from the PNG with Tile Width and Tile Height set
  to the frame size, add an animation with Start Tile 1, End Tile =
  frame_count, Playback: Loop Forward, and the fps from the JSON.

License
  CC0. Use them in anything, commercial included, and change them as
  you like. No credit needed. See LICENSE.txt.

How they were made
  Drawn by code with Puff, my pixel effect generator. No generative AI
  made the pictures.

Your own colors, sizes or frame counts
  Puff, the tool that drew these, makes them in any palette you paste,
  16 to 256 px, 4 to 48 frames. It's free in the browser (GIF export);
  the $5 version exports sheets with the same JSON and Godot files:
  https://cs5475.itch.io/puff

Free pack with 30 one-shot explosions, hit sparks and magic:
  https://cs5475.itch.io/free-pixel-effects
