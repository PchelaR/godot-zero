class_name Metro
extends Node2D

enum Phase { APPROACH, DESCEND, WAIT, BOARD, RIDE, LEAVE_TRAIN, EXIT }

const TRAIN_LENGTH: float = 216.0
const TRAIN_WIDTH: float = 48.0
const DOOR_WIDTH: float = CityBuilder.DOORWAY
const STAIR_LENGTH: float = 40.0
const MAX_STAIR_OFFSET: float = 250.0
const PLATFORM_LENGTH: float = 300.0
const PLATFORM_WIDTH: float = 108.0
const TRACK_CLEARANCE: float = 10.0
const PLATFORM_EDGE: float = TRAIN_WIDTH * 0.5 + CityBuilder.WALL + TRACK_CLEARANCE
const MAX_COMMUTERS: int = 12
const CROSSING_CLEARANCE: float = 145.0
const STOP_DURATION: float = 6.0
const TRAIN_SPEED: float = 310.0


class Station:
	var line_index: int
	var distance: float
	var entrance: Vector2
	var stair_top: Vector2
	var landing: Vector2
	var entrance_direction: Vector2
	var partition: Rect2
	var side: Vector2
	var boarding: Vector2
	var platform: Rect2
	var platform_door: Vector2
	var street_door: Vector2
	var doorway: Rect2


class Line:
	var body: Node2D
	var bridge: Polygon2D
	var closed_doors: Array[StaticBody2D] = []
	var motion: Vector2
	var origin: Vector2
	var along: Vector2
	var length: float
	var crossing: float
	var distance: float
	var stops: Array[Station] = []
	var stop_index: int = 0
	var direction: int = 1
	var dwell: float = STOP_DURATION

	func at_station(station: Station) -> bool:
		return dwell > 0.0 and stops[stop_index] == station


class Journey:
	var station: Station
	var destination: Station
	var phase: Phase = Phase.APPROACH
	var approach_time: float = 38.0
	var platform_offset: float


var player: Player
var street: Node2D
var riders: Node2D
var stations: Array[Station] = []
var lines: Array[Line] = []
var journeys: Dictionary[Citizen, Journey] = {}
var station_cursor: int = 0
var recruit_timer: float = 0.5
var player_station: Station
var player_train: Line
var locked_door: Station
var transfer_stations: Array[Station] = []
var transfer_halls: Array[Rect2] = []


func setup(builder: CityBuilder, hero: Player, world: Node2D) -> void:
	player = hero
	street = world
	riders = Node2D.new()
	add_child(riders)
	player.moved.connect(_on_player_moved)
	var occupied: Array[int] = []
	var entrances: Dictionary[int, Vector2] = {}
	for along: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
		var line: Line = Line.new()
		line.along = along
		line.length = builder.roads.size.dot(along)
		line.crossing = builder.rail_crossing.dot(along)
		line.origin = builder.rail_crossing - along * line.crossing
		var station_rooms: Array[int] = []
		var transfer_fraction: float = 0.50 if along == Vector2.RIGHT else 0.22
		var transfer_room: int = _station_room(builder, occupied, line, transfer_fraction, INF, true)
		if transfer_room >= 0:
			station_rooms.append(transfer_room)
			line.stops.append(_place_station(builder, transfer_room, line))
		for offset_limit: float in [MAX_STAIR_OFFSET, INF]:
			if line.stops.size() >= 2:
				break
			for fraction: float in [0.22, 0.50, 0.79]:
				if line.stops.size() >= 3:
					break
				var room: int = _station_room(builder, occupied + station_rooms, line, fraction, offset_limit)
				if room >= 0:
					station_rooms.append(room)
					line.stops.append(_place_station(builder, room, line))
		if line.stops.size() < 2:
			continue
		for index: int in station_rooms.size():
			entrances[station_rooms[index]] = line.stops[index].entrance
		for station: Station in line.stops:
			_draw_station(builder, station)
		occupied.append_array(station_rooms)
		line.stops.sort_custom(func(a: Station, b: Station) -> bool: return a.distance < b.distance)
		stations.append_array(line.stops)
		lines.append(line)
		line.distance = line.stops[0].distance
		_build_train(builder, line)
	_build_transfer(builder)
	_build_station_walls(builder)
	builder.finish_rooms(entrances)
	for station: Station in stations:
		_draw_door_marks(builder, station)


func _station_room(
	builder: CityBuilder, used: Array[int], line: Line, fraction: float, offset_limit: float, northwest: bool = false
) -> int:
	var best: int = -1
	var best_score: float = INF
	for index: int in builder.room_entries.size():
		if index in used:
			continue
		var spot: Vector2 = _stairs_landing(builder, index, line)
		if northwest and (spot.x >= builder.rail_crossing.x or spot.y >= builder.rail_crossing.y):
			continue
		var distance: float = spot.dot(line.along)
		if absf(distance - line.crossing) < CROSSING_CLEARANCE + 35.0:
			continue
		if line.stops.any(func(station: Station) -> bool: return absf(station.distance - distance) < 370.0):
			continue
		var across: float = absf((spot - line.origin).dot(line.along.orthogonal()))
		if across < 42.0 or across > offset_limit:
			continue
		var score: float = absf(distance - fraction * line.length) + across * 2.5
		if score < best_score:
			best_score = score
			best = index
	return best


func _stairs_landing(builder: CityBuilder, room: int, line: Line) -> Vector2:
	var outside: Vector2 = builder.room_doors[room]
	var side: Vector2 = outside.orthogonal()
	var entrance: Vector2 = builder.room_entries[room]
	var across: Vector2 = line.along.orthogonal()
	if (entrance - line.origin).dot(across) * side.dot(across) < 0.0:
		side = -side
	var room_width: float = builder.rooms[room].size.dot(side.abs())
	var offset: float = room_width * 0.5 - CityBuilder.WALL - DOOR_WIDTH * 0.5
	return entrance + side * offset + outside * 5.0


func _place_station(builder: CityBuilder, room: int, line: Line) -> Station:
	var station: Station = Station.new()
	var outside: Vector2 = builder.room_doors[room]
	station.line_index = lines.size()
	var main_entry: Vector2 = builder.room_entries[room]
	station.entrance_direction = outside
	station.landing = _stairs_landing(builder, room, line)
	station.stair_top = station.landing - outside * STAIR_LENGTH
	var divider_side: Vector2 = outside.orthogonal() * signf((station.landing - main_entry).dot(outside.orthogonal()))
	var divider: float = (station.landing - main_entry).dot(divider_side) - (DOOR_WIDTH + CityBuilder.WALL) * 0.5
	var street_offset: float = minf(0.0, divider - (DOOR_WIDTH + CityBuilder.WALL) * 0.5)
	station.entrance = main_entry + divider_side * street_offset
	var wall_start: Vector2 = main_entry + outside * 18.0 + divider_side * divider
	var wall_length: float = builder.rooms[room].size.dot(outside.abs()) - 2.5 * CityBuilder.WALL - DOOR_WIDTH
	station.partition = Rect2(wall_start, -outside * wall_length).abs().grow(CityBuilder.WALL * 0.5)
	station.distance = station.landing.dot(line.along)
	var rail: Vector2 = line.origin + station.distance * line.along
	var across: Vector2 = line.along.orthogonal()
	if across.dot(station.landing - rail) < 0.0:
		across = -across
	station.side = across
	var center: Vector2 = rail + across * (PLATFORM_EDGE + PLATFORM_WIDTH * 0.5)
	var half: Vector2 = (line.along * PLATFORM_LENGTH * 0.5 + across * PLATFORM_WIDTH * 0.5).abs()
	station.platform = Rect2(center - half, half * 2.0)
	station.boarding = rail + across * (PLATFORM_EDGE + 17.0)
	station.platform_door = rail + across * PLATFORM_EDGE
	station.street_door = station.platform_door + across * PLATFORM_WIDTH
	var door_depth: float = PLATFORM_EDGE
	var door_half: Vector2 = (line.along * (DOOR_WIDTH / 2.0 - 7.0) + across * door_depth * 0.5).abs()
	station.doorway = Rect2(rail + across * (16.0 + door_depth * 0.5) - door_half, door_half * 2.0)
	return station


func _draw_station(builder: CityBuilder, station: Station) -> void:
	builder.rect(station.platform, Palette.PAPER, self)
	builder.solid(station.partition, Palette.MUTED)


func _draw_door_marks(builder: CityBuilder, station: Station) -> void:
	var outside: Vector2 = station.entrance_direction
	var top: Vector2 = station.landing + outside * 17.0
	builder.strip(top, outside.orthogonal(), DOOR_WIDTH, CityBuilder.WALL, Palette.ACCENT, street)
	var across: Vector2 = station.side
	var lower: Vector2 = station.street_door + across * CityBuilder.WALL * 0.5
	builder.strip(lower, across.orthogonal(), DOOR_WIDTH, CityBuilder.WALL, Palette.ACCENT, self)
	var platform: Vector2 = station.platform_door - across * CityBuilder.WALL * 0.5
	builder.strip(platform, across.orthogonal(), DOOR_WIDTH, CityBuilder.WALL, Palette.ACCENT, self)


func _passage(from: Vector2, to: Vector2, width: float) -> Rect2:
	return Rect2(from, to - from).abs().grow(width * 0.5)


func _build_transfer(builder: CityBuilder) -> void:
	if lines.size() < 2:
		return
	var crossing: Vector2 = builder.rail_crossing
	var best: float = INF
	for horizontal: Station in lines[0].stops:
		for vertical: Station in lines[1].stops:
			var from_crossing: Vector2 = horizontal.platform.get_center() - crossing
			var to_crossing: Vector2 = vertical.platform.get_center() - crossing
			if from_crossing.dot(vertical.side) <= 0.0 or to_crossing.dot(horizontal.side) <= 0.0:
				continue
			var span: Vector2 = (from_crossing - to_crossing).abs()
			if span.x + span.y < best:
				best = span.x + span.y
				transfer_stations = [horizontal, vertical]
	if transfer_stations.is_empty():
		return
	var from: Vector2 = _transfer_entrance(transfer_stations[0])
	var to: Vector2 = _transfer_entrance(transfer_stations[1])
	var turn: Vector2 = Vector2(from.x, to.y)
	transfer_halls = [_passage(from, turn, DOOR_WIDTH), _passage(turn, to, DOOR_WIDTH)]
	for hall: Rect2 in transfer_halls:
		builder.rect(hall, Palette.PAPER, self)


func _transfer_entrance(station: Station) -> Vector2:
	var line: Line = lines[station.line_index]
	var toward_crossing: float = signf(line.crossing - station.distance)
	return station.platform.get_center() + line.along * toward_crossing * (PLATFORM_LENGTH * 0.5 - 32.0)


func _build_station_walls(builder: CityBuilder) -> void:
	var floors: Array[Rect2] = transfer_halls.duplicate()
	for station: Station in stations:
		floors.append(station.platform)
	for floor: Rect2 in floors:
		for normal: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
			var center: Vector2 = floor.get_center() + normal * floor.size.dot(normal.abs()) * 0.5
			var length: float = floor.size.dot(normal.orthogonal().abs())
			_build_wall_edge(builder, floors, center, normal, length)
		for corner: Vector2 in [Vector2.ONE, Vector2(-1.0, 1.0), Vector2(-1.0, -1.0), Vector2(1.0, -1.0)]:
			_fill_wall_corner(builder, floors, floor.get_center() + corner * floor.size * 0.5, corner)


func _fill_wall_corner(builder: CityBuilder, floors: Array[Rect2], at: Vector2, outside: Vector2) -> void:
	var sample: Vector2 = outside * 0.25
	if floors.any(func(floor: Rect2) -> bool: return floor.has_point(at + sample)):
		return
	if floors.any(func(floor: Rect2) -> bool: return floor.has_point(at + Vector2(sample.x, -sample.y))):
		return
	if floors.any(func(floor: Rect2) -> bool: return floor.has_point(at + Vector2(-sample.x, sample.y))):
		return
	var offset: Vector2 = outside * CityBuilder.WALL
	var wall: Rect2 = Rect2(at, offset).abs()
	builder.solid(wall, Palette.MUTED, self, CityBuilder.METRO_WALL_LAYER)


func _build_wall_edge(
	builder: CityBuilder, floors: Array[Rect2], center: Vector2, normal: Vector2, length: float
) -> void:
	var along: Vector2 = normal.orthogonal().abs()
	var cuts: Array[float] = [-length * 0.5, length * 0.5]
	var openings: Array[Vector2] = []
	for floor: Rect2 in floors:
		cuts.append(clampf((floor.position - center).dot(along), cuts[0], cuts[1]))
		cuts.append(clampf((floor.end - center).dot(along), cuts[0], cuts[1]))
	for station: Station in stations:
		var offset: Vector2 = station.platform_door - center
		if station.side != -normal or not is_zero_approx(offset.dot(normal)):
			continue
		var at: float = offset.dot(along)
		var opening: Vector2 = Vector2(at - DOOR_WIDTH * 0.5, at + DOOR_WIDTH * 0.5)
		openings.append(opening)
		cuts.append(clampf(opening.x, cuts[0], cuts[1]))
		cuts.append(clampf(opening.y, cuts[0], cuts[1]))
	cuts.sort()
	for index: int in cuts.size() - 1:
		var span: float = cuts[index + 1] - cuts[index]
		if span < 0.01:
			continue
		var at: float = (cuts[index] + cuts[index + 1]) * 0.5
		if openings.any(func(opening: Vector2) -> bool: return at > opening.x and at < opening.y):
			continue
		var rim: Vector2 = center + along * at
		if floors.any(func(floor: Rect2) -> bool: return floor.has_point(rim + normal * 0.25)):
			continue
		var size: Vector2 = along * span + normal.abs() * CityBuilder.WALL
		var wall: Rect2 = Rect2(rim + normal * CityBuilder.WALL * 0.5 - size * 0.5, size)
		builder.solid(wall, Palette.MUTED, self, CityBuilder.METRO_WALL_LAYER)


func _build_train(builder: CityBuilder, line: Line) -> void:
	var gap: float = PLATFORM_EDGE - TRAIN_WIDTH * 0.5
	line.bridge = builder.strip(Vector2.ZERO, line.along, DOOR_WIDTH, gap, Palette.PAPER, self)
	line.body = Node2D.new()
	line.body.z_index = 1
	add_child(line.body)
	var across: Vector2 = line.along.orthogonal()
	builder.strip(Vector2.ZERO, line.along, TRAIN_LENGTH, TRAIN_WIDTH, Palette.WINDOW, line.body)
	for end: float in [-1.0, 1.0]:
		var cap: Vector2 = line.along * (TRAIN_LENGTH / 2.0 - 3.0) * end
		_train_wall(builder, line, cap, across, TRAIN_WIDTH, Palette.INK)
	var edge: float = TRAIN_WIDTH / 2.0 - 3.0
	var wall_length: float = (TRAIN_LENGTH - DOOR_WIDTH) / 2.0
	for side: float in [-1.0, 1.0]:
		var rim: Vector2 = across * edge * side
		line.closed_doors.append(_train_wall(builder, line, rim, line.along, DOOR_WIDTH, Palette.ACCENT))
		for end: float in [-1.0, 1.0]:
			var offset: Vector2 = line.along * (DOOR_WIDTH / 2.0 + wall_length / 2.0) * end
			_train_wall(builder, line, rim + offset, line.along, wall_length, Palette.INK)
			builder.strip(rim * 0.6 + offset, line.along, 36.0, 5.0, Palette.PAPER, line.body)
	line.body.position = line.origin + line.along * line.distance
	_update_doors(line)


func _train_wall(
	builder: CityBuilder, line: Line, center: Vector2, along: Vector2, length: float, color: Color
) -> StaticBody2D:
	var size: Vector2 = (along * length + along.orthogonal() * 6.0).abs()
	return builder.solid(Rect2(center - size * 0.5, size), color, line.body, CityBuilder.METRO_WALL_LAYER)


func _physics_process(delta: float) -> void:
	for index: int in lines.size():
		var other: Line = lines[1 - index] if lines.size() == 2 else null
		_advance(lines[index], other, delta)
	if player_train != null:
		player.global_position += player_train.motion
	_update_journeys(delta)
	recruit_timer -= delta
	if recruit_timer <= 0.0 and not stations.is_empty():
		recruit_timer = 2.0
		_recruit()


func _advance(line: Line, other: Line, delta: float) -> void:
	line.motion = Vector2.ZERO
	if line.dwell > 0.0:
		line.dwell = maxf(0.0, line.dwell - delta)
		if line.dwell > 0.0:
			return
		line.stop_index += line.direction
		_update_doors(line)
	var stop: Station = line.stops[line.stop_index]
	var next: float = move_toward(line.distance, stop.distance, TRAIN_SPEED * delta)
	var from_crossing: float = line.distance - line.crossing
	if other != null and absf(other.distance - other.crossing) < CROSSING_CLEARANCE:
		if absf(from_crossing) >= CROSSING_CLEARANCE and absf(next - line.crossing) < CROSSING_CLEARANCE:
			next = line.crossing + signf(from_crossing) * CROSSING_CLEARANCE
	line.motion = line.along * (next - line.distance)
	line.distance = next
	line.body.position = line.origin + line.along * next
	if next == stop.distance:
		line.dwell = STOP_DURATION
		_update_doors(line)
		if line.stop_index in [0, line.stops.size() - 1]:
			line.direction = 1 if line.stop_index == 0 else -1


func _update_doors(line: Line) -> void:
	var station: Station = line.stops[line.stop_index]
	var open_side: Vector2 = station.side if line.dwell > 0.0 else Vector2.ZERO
	var across: Vector2 = line.along.orthogonal()
	for index: int in line.closed_doors.size():
		var door: StaticBody2D = line.closed_doors[index]
		var side: Vector2 = -across if index == 0 else across
		door.visible = open_side != side
		door.collision_layer = CityBuilder.METRO_WALL_LAYER if door.visible else 0
	line.bridge.visible = line.dwell > 0.0
	line.bridge.position = station.platform_door - station.side * (PLATFORM_EDGE - TRAIN_WIDTH * 0.5) * 0.5


func hint() -> String:
	if player_train != null:
		return "МЕТРО · ДВЕРИ ОТКРЫТЫ" if player_train.dwell > 0.0 else "МЕТРО · ПОЕЗД В ПУТИ"
	if player_station != null:
		var line: Line = lines[player_station.line_index]
		if player_station in transfer_stations:
			if not player_station.platform.has_point(player.global_position):
				if transfer_halls.any(func(hall: Rect2) -> bool: return hall.has_point(player.global_position)):
					return "МЕТРО · ПЕРЕХОД НА ДРУГУЮ ЛИНИЮ"
			return "МЕТРО · ПЕРЕСАДКА ЧЕРЕЗ ПЕШЕХОДНЫЙ ПЕРЕХОД"
		return "МЕТРО · ВХОД В ВАГОН ОТКРЫТ" if line.at_station(player_station) else "МЕТРО · К ПОЕЗДУ ИЛИ К ВЫХОДУ"
	return ""


func _on_player_moved(from: Vector2) -> void:
	if locked_door != null:
		var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var outward: Vector2 = locked_door.side if player.underground else locked_door.entrance_direction
		var trigger: Vector2 = (
			_platform_door_trigger(locked_door) if player.underground else _street_door_trigger(locked_door)
		)
		if direction.dot(outward) <= 0.0 and not _at_door(player.global_position, trigger, outward):
			locked_door = null
	if player_train != null:
		_move_in_train(from)
	elif player_station != null:
		_move_in_station(from)
	elif not from.is_equal_approx(player.global_position):
		for station: Station in stations:
			if station == locked_door:
				continue
			if _at_door(player.global_position, _street_door_trigger(station), station.entrance_direction):
				player_station = station
				locked_door = station
				_set_player_floor(true)
				player.global_position = station.street_door - station.side * 32.0
				player.velocity = Vector2.ZERO
				return


func reset_player() -> void:
	player_train = null
	player_station = null
	locked_door = null
	_set_player_floor(false)


func _set_player_floor(below_street: bool) -> void:
	player.set_metro_floor(below_street)
	var destination: Node2D = riders if below_street else street
	if player.get_parent() != destination:
		player.reparent(destination)


func _move_in_station(from: Vector2) -> void:
	var reachable: Array[Station] = [player_station]
	var areas: Array[Rect2] = []
	if player_station in transfer_stations:
		reachable = transfer_stations
		for hall: Rect2 in transfer_halls:
			areas.append(hall.grow(-7.0))
	for station: Station in reachable:
		areas.append(station.platform.grow(-7.0))
		var line: Line = lines[station.line_index]
		if line.at_station(station):
			areas.append(station.doorway)
			areas.append(_cabin(line))
	player.global_position = _limit_walk(from, player.global_position, areas)
	for station: Station in reachable:
		var line: Line = lines[station.line_index]
		if line.at_station(station) and _cabin(line).has_point(player.global_position):
			player_train = line
			player_station = null
			player.collision_mask = 0
			return
		if station != locked_door and _at_door(player.global_position, _platform_door_trigger(station), station.side):
			reset_player()
			locked_door = station
			player.global_position = station.landing - station.entrance_direction * 24.0
			player.velocity = Vector2.ZERO
			return
		if station.platform.has_point(player.global_position):
			player_station = station


func _move_in_train(from: Vector2) -> void:
	var line: Line = player_train
	var areas: Array[Rect2] = [_cabin(line)]
	var station: Station = line.stops[line.stop_index]
	var platform: Rect2 = station.platform.grow(-7.0)
	if line.dwell > 0.0:
		areas.append(station.doorway)
		areas.append(platform)
	player.global_position = _limit_walk(from, player.global_position, areas)
	if line.dwell > 0.0 and platform.has_point(player.global_position):
		player_train = null
		player_station = station
		player.collision_mask = CityBuilder.METRO_WALL_LAYER


func _cabin(line: Line) -> Rect2:
	var half: Vector2 = (line.along * (TRAIN_LENGTH / 2.0 - 7.0) + line.along.orthogonal() * 18.0).abs()
	return Rect2(line.body.global_position - half, half * 2.0)


func _limit_walk(from: Vector2, desired: Vector2, areas: Array[Rect2]) -> Vector2:
	for point: Vector2 in [desired, Vector2(desired.x, from.y), Vector2(from.x, desired.y)]:
		if areas.any(func(area: Rect2) -> bool: return area.has_point(point)):
			return point
	var closest: Vector2 = from
	var distance: float = INF
	for area: Rect2 in areas:
		var point: Vector2 = desired.clamp(area.position + Vector2.ONE * 0.01, area.end - Vector2.ONE * 0.01)
		if from.distance_squared_to(point) < distance:
			distance = from.distance_squared_to(point)
			closest = point
	return closest


func _at_door(point: Vector2, center: Vector2, outward: Vector2) -> bool:
	var offset: Vector2 = point - center
	var depth: float = offset.dot(outward)
	return depth >= 0.0 and depth <= CityBuilder.WALL and absf(offset.dot(outward.orthogonal())) <= DOOR_WIDTH * 0.5


func _street_door_trigger(station: Station) -> Vector2:
	return station.landing + station.entrance_direction * 4.0


func _platform_door_trigger(station: Station) -> Vector2:
	return station.street_door - station.side * 10.0


func _recruit() -> void:
	if journeys.size() >= MAX_COMMUTERS:
		return
	var station: Station = stations[station_cursor]
	station_cursor = (station_cursor + 1) % stations.size()
	var nearest: Citizen
	var best: float = 800.0 * 800.0
	for node: Node in get_tree().get_nodes_in_group("citizens"):
		var person: Citizen = node as Citizen
		if journeys.has(person) or person.metro_cooldown > 0.0:
			continue
		if person.state not in [Citizen.State.WALK, Citizen.State.WAIT]:
			continue
		var distance: float = person.global_position.distance_squared_to(station.entrance)
		if distance < best:
			best = distance
			nearest = person
	if nearest != null:
		var trip: Journey = Journey.new()
		trip.station = station
		trip.platform_offset = randf_range(-22.0, 22.0)
		journeys[nearest] = trip
		nearest.go_to_station(station.stair_top)


func _update_journeys(delta: float) -> void:
	for key: Variant in journeys.keys():
		if not is_instance_valid(key) or key.is_dead():
			journeys.erase(key)
			continue
		_update_journey(key, journeys[key], delta)


func _update_journey(person: Citizen, trip: Journey, delta: float) -> void:
	var station: Station = trip.station
	var line: Line = lines[station.line_index]
	var gate: Vector2 = station.boarding + line.along * trip.platform_offset
	match trip.phase:
		Phase.APPROACH:
			trip.approach_time -= delta
			if person.state != Citizen.State.STATION:
				journeys.erase(person)
			elif person.global_position.distance_to(station.stair_top) < 10.0:
				person.set_physics_process(false)
				person.stepping = false
				person.agent.velocity = Vector2.ZERO
				trip.phase = Phase.DESCEND
			elif trip.approach_time <= 0.0:
				journeys.erase(person)
				person.metro_cooldown = 12.0
				person.rejoin()
		Phase.DESCEND:
			if _walk_platform(person, _street_door_trigger(station), delta):
				person.set_metro_floor(true)
				person.reparent(riders)
				person.global_position = station.street_door - station.side * 32.0
				trip.platform_offset = randf_range(-10.0, 10.0)
				trip.phase = Phase.WAIT
		Phase.WAIT:
			if _walk_platform(person, gate, delta) and line.at_station(station) and line.dwell > 1.65:
				trip.destination = line.stops[line.stop_index + line.direction]
				trip.phase = Phase.BOARD
		Phase.BOARD:
			var boarded: bool = _walk_platform(person, gate - station.side * (PLATFORM_EDGE + 8.0), delta)
			var cabin: Rect2 = _cabin(line)
			if person.get_parent() != line.body and cabin.has_point(person.global_position):
				person.reparent(line.body)
				person.z_as_relative = false
				person.knockback_bounds = Rect2(cabin.position - line.body.global_position, cabin.size)
			if boarded:
				trip.phase = Phase.RIDE
		Phase.RIDE:
			if line.at_station(trip.destination) and line.dwell > 1.5:
				trip.station = trip.destination
				trip.phase = Phase.LEAVE_TRAIN
			else:
				var seat: Vector2 = line.body.global_position + line.along * (trip.platform_offset * 4.0 + 18.0)
				_walk_platform(person, seat, delta)
		Phase.LEAVE_TRAIN:
			var door: Vector2 = line.body.global_position + line.along * trip.platform_offset
			var across: float = (person.global_position - door).dot(station.side)
			var along: float = absf((person.global_position - door).dot(line.along))
			var aligning: bool = across < 15.0 and along > 1.0
			var reached: bool = _walk_platform(person, door if aligning else gate, delta)
			if person.get_parent() == line.body and not _cabin(line).has_point(person.global_position):
				person.reparent(riders)
				person.z_as_relative = true
				person.knockback_bounds = Rect2()
			if not aligning and reached:
				trip.phase = Phase.EXIT
		Phase.EXIT:
			if _walk_platform(person, _platform_door_trigger(station), delta):
				person.reparent(street)
				person.global_position = station.landing - station.entrance_direction * 24.0
				person.set_metro_floor(false)
				journeys.erase(person)


func _walk_platform(person: Citizen, goal: Vector2, delta: float) -> bool:
	var motion: Vector2 = goal - person.global_position
	if not motion.is_zero_approx():
		person.look.rotation = motion.angle()
	person.global_position = person.global_position.move_toward(goal, person.speed * delta)
	return person.global_position.is_equal_approx(goal)
