///|
/// A video node whose provider yields one 2x1 frame per pull.
fn video_node(
  s : @scene.Scene,
  tex : Int32,
  pulls : Ref[Int32],
) -> @scene.NodeId {
  let video = @scene.VideoSource(
    @arena.Handle::from_raw(tex),
    () => {
      pulls.val += 1
      Some((2, 1, b"\xff\x00\x00\xff\x00\xff\x00\xff"))
    },
    size=@math.Size(64, 32),
  )
  s.spawn(visual=Video(video), pos=v(0, 0))
}

///|
test "video visual emits a texture update and a textured quad per draw" {
  let s = @scene.Scene::new()
  let pulls : Ref[Int32] = Ref(0)
  let node = video_node(s, 3, pulls)
  // Spawn defaults follow sprites: display size, centered anchor.
  debug_inspect(
    (s.node(node).size(), s.node(node).anchor()),
    content=(
      #|({ width: 64, height: 32 }, { x: 0.5, y: 0.5 })
    ),
  )
  let cmds = s.draw_commands()
  inspect(pulls.val, content="1")
  debug_inspect(
    cmds.map(c => {
      match c {
        UpdateTexture(_) => "update"
        Quad(m, _) =>
          match m.texture {
            Some(h) => "quad \{h}"
            None => "quad solid"
          }
        _ => "other"
      }
    }),
    content=(
      #|["update", "quad #3"]
    ),
  )
  // The update rides the render plan to the host submit.
  let plan = s.render(@render.Camera2D(@math.Size(100, 100)))
  debug_inspect(
    plan.texture_updates.map(u => (u.texture, u.width, u.height)),
    content=(
      #|[(#3, 2, 1)]
    ),
  )
  inspect(
    plan.summary(),
    content=(
      #|verts=4 indices=6
      #|update tex=#3 2x1
      #|draw tex=#3 Normal Linear tris=2
    ),
  )
}

///|
test "video visual with no frame draws and updates nothing" {
  let s = @scene.Scene::new()
  let video = @scene.VideoSource(
    @arena.Handle::from_raw(5),
    () => None,
    size=@math.Size(16, 16),
  )
  let _ = s.spawn(visual=Video(video))
  inspect(s.draw_commands().length(), content="0")
  let plan = s.render(@render.Camera2D(@math.Size(100, 100)))
  inspect(plan.texture_updates.length(), content="0")
}

///|
test "hidden video nodes are not pulled" {
  let s = @scene.Scene::new()
  let pulls : Ref[Int32] = Ref(0)
  let node = video_node(s, 7, pulls)
  ignore(s.draw_commands())
  inspect(pulls.val, content="1")
  s.node(node).set_visible(false)
  inspect(s.draw_commands().length(), content="0")
  inspect(pulls.val, content="1")
}
