extends MeshInstance3D

@export_group("Raycast")
@export var kierunek_rzutu: Vector3 = Vector3(0, -1.0, 0)
@export var limit_odleglosci: float = 0.6
@export var collision_mask: int = 4

@export_group("Opadanie materiału")
@export var opadanie_na_rzad: float = 0.015
@export var maksymalne_opadanie: float = 0.15

@export_group("Dopasowanie")
@export var odsuniecie: float = 0.003


func _ready():
	await get_tree().physics_frame
	dopasuj_siatke()


func dopasuj_siatke():
	var zrodlo = mesh

	if zrodlo == null or zrodlo.get_surface_count() == 0:
		return

	var arrays = zrodlo.surface_get_arrays(0)
	var wierzcholki: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]

	var space = get_world_3d().direct_space_state

	var kierunek = (global_transform.basis * kierunek_rzutu).normalized()
	var kierunek_lokalny = kierunek_rzutu.normalized()
	var odwrotnosc = global_transform.affine_inverse()

	var poprawne_punkty: Array[bool] = []

	# Raycast dla każdego wierzchołka
	for i in range(wierzcholki.size()):
		var poczatek = global_transform * wierzcholki[i]
		var koniec = poczatek + kierunek * limit_odleglosci

		var query = PhysicsRayQueryParameters3D.create(
			poczatek,
			koniec,
			collision_mask
		)

		var trafienie = space.intersect_ray(query)
		if not trafienie.is_empty():
			var pozycja = trafienie["position"] + trafienie["normal"] * odsuniecie
			wierzcholki[i] = odwrotnosc * pozycja
			poprawne_punkty.append(true)
		else:
			# Nie ruszamy go tutaj - opadnie w drugiej pętli
			poprawne_punkty.append(false)

	# Opadanie nietrafionych wierzchołków pod najbliższy trafiony
	for i in range(wierzcholki.size()):
		if poprawne_punkty[i]:
			continue

		var najblizszy_dystans = INF
		var najblizszy_idx = -1

		for j in range(wierzcholki.size()):
			if not poprawne_punkty[j]:
				continue

			# Odległość w płaszczyźnie prostopadłej do kierunku rzutu
			var delta = wierzcholki[i] - wierzcholki[j]
			delta -= kierunek_lokalny * delta.dot(kierunek_lokalny)
			var odleglosc = delta.length()

			if odleglosc < najblizszy_dystans:
				najblizszy_dystans = odleglosc
				najblizszy_idx = j

		if najblizszy_idx != -1:
			var opadanie = min(
				opadanie_na_rzad + najblizszy_dystans * 2.0,
				maksymalne_opadanie
			)

			# X i Z (płaszczyzna prostopadła do rzutu) z trafionego,
			# a wzdłuż rzutu ląduje poniżej niego
			wierzcholki[i] = wierzcholki[najblizszy_idx] + kierunek_lokalny * opadanie
		else:
			# Żaden wierzchołek nie trafił - opadnij o maksimum
			wierzcholki[i] += kierunek_lokalny * maksymalne_opadanie

	arrays[Mesh.ARRAY_VERTEX] = wierzcholki
	arrays[Mesh.ARRAY_NORMAL] = oblicz_normalne(
		wierzcholki,
		arrays[Mesh.ARRAY_INDEX]
	)

	var nowy_mesh = ArrayMesh.new()
	nowy_mesh.add_surface_from_arrays(
		Mesh.PRIMITIVE_TRIANGLES,
		arrays
	)

	var material = zrodlo.surface_get_material(0)
	if material != null:
		nowy_mesh.surface_set_material(0, material)

	mesh = nowy_mesh


func oblicz_normalne(
	wierzcholki: PackedVector3Array,
	indeksy: PackedInt32Array
) -> PackedVector3Array:

	var normalne = PackedVector3Array()
	normalne.resize(wierzcholki.size())

	for i in range(normalne.size()):
		normalne[i] = Vector3.ZERO

	for i in range(0, indeksy.size(), 3):
		var a = indeksy[i]
		var b = indeksy[i + 1]
		var c = indeksy[i + 2]

		var normalna = (
			(wierzcholki[c] - wierzcholki[a]).cross(
				wierzcholki[b] - wierzcholki[a]
			)
		).normalized()

		normalne[a] += normalna
		normalne[b] += normalna
		normalne[c] += normalna

	for i in range(normalne.size()):
		normalne[i] = normalne[i].normalized()

	return normalne
