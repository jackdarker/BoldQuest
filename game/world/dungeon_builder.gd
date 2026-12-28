class_name DungeonBuilder extends RefCounted

var LO := 1*GameWorld.GRID    ## grid border 0 and 24 remain "Solid Rock", as in the original
var HI := 23*GameWorld.GRID 
var MAX_STEPS := 5000
var max_attempts:=20

var rng: RandomNumberGenerator
var floorID:=""
var pieces: Array[DungeonRoom] = []
var grid: Dictionary = {}         ## Vector3i -> RoomPiece
var impossible: Dictionary = {}   ## room ID -> {dir: true}
var attempts_used := 0
var debug := false

## Neighbouring cell in direction d (same level).
static func step(c: Vector2i, d: int) -> Vector2i:
	var v := GameWorld.DirVector(d)
	return Vector2i(c.x + v.x, c.y + v.y)

## call this to build the maze (placed in grid)
func build(floor:DungeonFloor,RoomPieces:Array[DungeonRoom], p_rng:RandomNumberGenerator):
	floorID=floor.ID
	pieces = RoomPieces
	rng=p_rng
	for attempt in max_attempts:
		attempts_used = attempt + 1
		_reset()
		_solve()
		## If mandatory rooms are missing in the end -> restart again.
		if _mandatory_placed():	
			# _connect_exits()
			return true
	Log.error("ERROR: map with the ID "+floorID+" failed to built")
	for piece in pieces:
		if(piece.mandatory && !piece.placed):
			Log.error("ERROR: couldnt place mandatory "+piece.roomID)
	return false
	
func _reset() -> void:
	grid.clear()
	impossible.clear()
	for p in pieces:
		impossible[p.roomID] = {}
		# p.exits.clear()
		#if p.pinned:	TODO
		#	p.placed = true
		#	grid[p.pos] = p
		#else:
		p.placed = false
		p.position = Vector2i.ZERO
	var p=pieces[0]
	p.placed = true
	grid[Vector2i(p.position)] = p

## Idea: there is a set of pieces with doors. Placed pieces have open "sockets" (door present, neighbouring cell empty). 
## Pick a piece and a socket at random, then look for an unplaced piece that fits:
##   1. "fully ready": all neighbours already adjacent line up door-to-door
##   2. otherwise "mostly ready": only the chosen door fits
##   3. otherwise mark the socket as impossible
## In both cases the piece must be "allowed" (forbidden directions).
## The "last" socket of a direction must not be closed with dead ends at first (closing-forbidden), otherwise the region ends too early.
## Note: non-mandatory rooms might be missing
func _solve() -> void:
	var only_singles := false
	var steps := 0
	while steps < MAX_STEPS:
		steps += 1
		var solvable: Array[DungeonRoom] = []
		var unplaced:=0
		for p in pieces:
			if p.placed and not _open_sockets(p).is_empty():
				solvable.append(p) # placed tiles with unused doors
			if !p.placed:
				unplaced+=1
		if(unplaced<=0):
			break
		if solvable.is_empty():
			if only_singles:
				return
			only_singles = true            # "ONLY SINGLES LEFT"
			for k in impossible:
				impossible[k] = {}
			continue
		var target: DungeonRoom = solvable[rng.randi_range(0, solvable.size() - 1)]
		var sockets := _open_sockets(target)
		var d: int = sockets[rng.randi_range(0, sockets.size() - 1)]
		var forbid_closing := (not only_singles) and _is_final_one(d, target)
		var tgt := step(target.position, d)
		if not _in_bounds(tgt):
			impossible[target.roomID][d] = true
			continue
		var cand := _candidates(tgt, d, forbid_closing, true)
		if cand.is_empty():
			cand = _candidates(tgt, d, forbid_closing, false)
		if cand.is_empty():
			impossible[target.roomID][d] = true
			continue
		var chosen: DungeonRoom = cand[rng.randi_range(0, cand.size() - 1)]
		chosen.position = tgt
		chosen.placed = true
		if tgt==Vector2i(0,0):
			pass
		grid[tgt] = chosen
		if debug:
			print("%s -> %s from %s at %s" % [chosen.roomID, GameWorld.DirLabel(d), target.roomID, tgt])

## are all mandatory pieces placed
func _mandatory_placed() -> bool:
	for p in pieces:
		if p.mandatory and not p.placed:
			return false
	return true

## "empty puzzle socket": door present, not marked impossible, cell free.
func _open_sockets(p: DungeonRoom) -> Array[int]:
	var out: Array[int] = []
	for d in GameWorld.AllDirections:
		if p.has_door(d) and not impossible[p.roomID].has(d) and not grid.has(step(p.position, d)):
			out.append(d)
	return out

## "the-final-one": no other placed piece still has a socket in direction d.
func _is_final_one(d: int, target: DungeonRoom) -> bool:
	for q in pieces:
		if q.placed and q != target and _open_sockets(q).has(d):
			return false
	return true

func _in_bounds(c: Vector2i) -> bool:
	return true
	#TODO return c.x >= LO and c.x <= HI and c.y >= LO and c.y <= HI

func _door_count(p:DungeonRoom) -> int:
	var n := 0
	for d in GameWorld.AllDirections:
		if p.has_door(d):
			n += 1
	return n

func _candidates(tgt: Vector2i, d: int, forbid_closing: bool, full: bool) -> Array[DungeonRoom]:
	var out: Array[DungeonRoom] = []
	for p in pieces:
		if p.placed or not p.has_door(GameWorld.getOppositeDir(d)):
			continue	# skip if placed or has no proper door
		if forbid_closing and _door_count(p) == 1 and not p.mandatory:
			continue # skip if this has only 1 door but there are multiple, optional fitting tiles left
		if not _allowed(p, tgt):
			continue
		if full and not _doors_line_up(p, tgt):
			continue # skip if not all doors line up
		out.append(p)
	return out

## "allowed" + "standard puzzle restrictions rule":
##  - no neighbour may stand in the forbidden directions of the piece
##  - no neighbour may have us on one of its forbidden sides
func _allowed(p: DungeonRoom, tgt: Vector2i) -> bool:
	for f in p.forbidden:
		if grid.has(step(tgt, f)):
			return false
	for d in GameWorld.AllDirections:
		var nb: DungeonRoom = grid.get(step(tgt, d))
		if nb != null and (nb.forbidden & GameWorld.getOppositeDir(d)):
			return false
	return true

## Do all already occupied neighbouring cells line up door-to-door?
func _doors_line_up(p: DungeonRoom, tgt: Vector2i) -> bool:
	for dd in GameWorld.AllDirections:
		var nb: DungeonRoom = grid.get(step(tgt, dd))
		if nb != null and p.has_door(dd) != nb.has_door(GameWorld.getOppositeDir(dd)):
			return false
	return true
