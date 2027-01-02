extends RefCounted
class_name SmokeWorld

static func run(t: Node) -> void:
		# --- Menu scene ---
		var menu_packed := load("res://scenes/menus/main_menu.tscn") as PackedScene
		t._check(menu_packed != null, "main menu scene loads")
		var menu_inst := menu_packed.instantiate() if menu_packed != null else null
		t._check(menu_inst != null, "main menu instantiates")
		if menu_inst != null:
			t.add_child(menu_inst)
			await t.get_tree().process_frame
			await t.get_tree().process_frame
			menu_inst.queue_free()
			await t.get_tree().process_frame

		# --- World scene ---
		var world_packed := load("res://scenes/world/main_world.tscn") as PackedScene
		t._check(world_packed != null, "world scene loads")
		var world := world_packed.instantiate() if world_packed != null else null
		t._check(world != null, "world instantiates")
		if world != null:
			t.add_child(world)
			await t.get_tree().process_frame
			await t.get_tree().process_frame
			await t.get_tree().process_frame
			await t.get_tree().process_frame
			await t.get_tree().process_frame
			var terrain := world.get_node_or_null("Terrain")
			t._check(terrain != null, "world has Terrain node")
			var player := world.get_node_or_null("Player") as LanternBearer
			t._check(player != null, "world has Player (LanternBearer)")
			if player != null:
				# Player stands on the terrain at the spawn rise.
				t._check(player.is_on_floor(), "player rests on the terrain", "y=%.2f" % player.global_position.y)
				var expected_y: float = WorldLayout.spawn_point().y
				t._check(absf(player.global_position.y - expected_y) < 1.2, "player spawns at the spawn rise", "y=%.2f expected~%.2f" % [player.global_position.y, expected_y])
				t._check(player.anim != null, "character animation player found", "anim=%s" % str(player._current_state))
				t._check(player.lantern_light != null, "lantern light exists")

				# Movement: forward (W) moves the player north (-Z) in camera space.
				var start_pos: Vector3 = player.global_position
				Input.action_press(&"move_forward")
				await t._wait_physics(55)
				Input.action_release(&"move_forward")
				await t._wait_physics(4)
				var moved: Vector3 = player.global_position - start_pos
				t._check(moved.length() > 1.5, "WASD forward moves the player", "moved %.2f m" % moved.length())
				t._check(moved.z < -1.0, "forward movement follows the camera yaw (north)", "dz=%.2f dx=%.2f" % [moved.z, moved.x])
				var anim_after_move: String = player._current_state
				t._check(anim_after_move == "Move" or anim_after_move == "Idle", "walk animation state is valid", anim_after_move)

				# Strafe right (D).
				start_pos = player.global_position
				Input.action_press(&"move_right")
				await t._wait_physics(40)
				Input.action_release(&"move_right")
				await t._wait_physics(3)
				moved = player.global_position - start_pos
				t._check(moved.x > 1.0, "D strafes right", "dx=%.2f" % moved.x)

				# Sprint (Shift + W) is faster than walking.
				start_pos = player.global_position
				Input.action_press(&"move_forward")
				Input.action_press(&"sprint")
				await t._wait_physics(30)
				Input.action_release(&"move_forward")
				Input.action_release(&"sprint")
				await t._wait_physics(3)
				var sprint_moved: float = (player.global_position - start_pos).length()
				# Walk the same distance for comparison.
				start_pos = player.global_position
				Input.action_press(&"move_forward")
				await t._wait_physics(30)
				Input.action_release(&"move_forward")
				await t._wait_physics(3)
				var walk_moved: float = (player.global_position - start_pos).length()
				t._check(sprint_moved > walk_moved, "sprint is faster than walk", "sprint=%.2f walk=%.2f" % [sprint_moved, walk_moved])

				# Jump.
				var y_before: float = player.global_position.y
				Input.action_press(&"jump")
				await t._wait_physics(1)
				Input.action_release(&"jump")
				await t._wait_physics(15)
				var y_peak: float = player.global_position.y
				t._check(y_peak > y_before + 0.8, "jump raises the player", "dy=%.2f" % (y_peak - y_before))
				# Land.
				await t._wait_physics(40)
				t._check(player.is_on_floor(), "player lands after jump", "on_floor=%s" % str(player.is_on_floor()))

				# Spring arm and collision.
				t._check(player.camera_rig != null, "camera rig exists")
				if player.camera_rig != null:
					var arm_len: float = player.camera_rig.spring_arm.spring_length
					t._check(arm_len > 0.5 and arm_len < 6.0, "spring arm length sane", "len=%.2f" % arm_len)

				# Beacon interaction.
				var beacon := world.get_node_or_null("Beacon") as VeyraBeacon
				t._check(beacon != null, "world has Beacon")
				if beacon != null:
					var flame_before: float = beacon.glow
					# Teleport player to beacon range.
					player.global_position = beacon.global_position + Vector3(0, 1, 4)
					await t._wait_frames(8)
					var in_range: bool = beacon.is_player_in_range(player.global_position)
					t._check(in_range, "player in beacon interact range", "dist=%.2f" % player.global_position.distance_to(beacon.global_position))
					# Kindle directly (headless has no real input events).
					beacon.kindle()
					await t._wait_frames(15)
					t._check(beacon.lit, "beacon can be kindled", "lit=%s" % str(beacon.lit))
					t._check(beacon.glow > flame_before, "beacon glow increases after kindle", "before=%.2f after=%.2f" % [flame_before, beacon.glow])
					t._check(world.beacons_lit >= 1, "world tracks kindled beacons", "lit=%d" % world.beacons_lit)
					var light := beacon.get_node_or_null("Light") as OmniLight3D
					if light != null:
						t._check(light.visible or light.light_energy > 0.0, "beacon light on after kindle")
					var beam := beacon.get_node_or_null("Beam") as MeshInstance3D
					if beam != null:
						t._check(beam.visible, "beacon sky beam visible")
					var sparks := beacon.get_node_or_null("Sparks") as GPUParticles3D
					if sparks != null:
						t._check(sparks.emitting, "beacon sparks emitting")

				# HUD.
				var hud := world.get_node_or_null("HUD") as VeyraHud
				t._check(hud != null, "world has HUD")
				if hud != null:
					t._check(hud.beacons_label != null, "HUD has beacons counter")

				# Day/night.
				if world.day_night != null:
					t._check(world.day_night.sun != null, "day/night has sun")
					t._check(world.day_night.moon != null, "day/night has moon")
					t._check(world.day_night.sky_mat != null, "day/night has sky")
					t._check(world.day_night.stars_material != null or world.day_night.stars_path != null, "day/night has stars")

				# Pause.
				if hud != null:
					hud.set_paused(true)
					await t._wait_frames(4)
					t._check(hud.is_paused, "pause toggles on")
					hud.set_paused(false)
					await t._wait_frames(4)
					t._check(not hud.is_paused, "pause toggles off")

			# Settings.
			var settings := GameSettings
			t._check(settings != null, "GameSettings singleton")
			settings.camera_shake = false
			t._check(not settings.camera_shake, "settings writes camera_shake")
			settings.camera_shake = true

			world.queue_free()
