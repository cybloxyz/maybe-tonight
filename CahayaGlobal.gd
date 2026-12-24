extends Node

signal cahaya_berubah(nilai: float, maks: float)
signal cahaya_penuh
signal cahaya_habis

@export var max_energi: float = 100.0
@export var energi_awal: float = 60.0
@export var laju_turun_per_detik: float = 5.0
@export var tambah_per_suar: float = 20.0

var energi: float = 60.0
var aktif: bool = true
var sudah_penuh: bool = false

func _ready() -> void:
	reset_cahaya(energi_awal)

func reset_cahaya(nilai_awal: float = -1.0) -> void:
	sudah_penuh = false
	aktif = true
	energi = clamp(energi_awal if nilai_awal < 0.0 else nilai_awal, 0.0, max_energi)
	cahaya_berubah.emit(energi, max_energi)

func _process(delta: float) -> void:
	if not aktif or sudah_penuh:
		return
	energi = max(energi - laju_turun_per_detik * delta, 0.0)
	cahaya_berubah.emit(energi, max_energi)
	if energi <= 0.0:
		cahaya_habis.emit()

func tambah_suar_hantu(jumlah: float = -1.0) -> void:
	if sudah_penuh:
		return
	var naik := tambah_per_suar if jumlah < 0.0 else jumlah
	energi = min(energi + naik, max_energi)
	cahaya_berubah.emit(energi, max_energi)
	if energi >= max_energi:
		sudah_penuh = true
		aktif = false
		cahaya_penuh.emit()
