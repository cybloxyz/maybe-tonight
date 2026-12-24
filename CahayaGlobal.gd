extends Node

signal cahaya_berubah(nilai: float, maks: float)
signal cahaya_penuh
signal cahaya_habis
signal status_gelap_berubah(aktif: bool)
signal gelap_menyiksa

@export var max_energi: float = 100.0
@export var batas_suar_hantu: float = 95.0
@export var energi_awal: float = 20.0
@export var laju_turun_per_detik: float = 5.0
@export var tambah_per_suar: float = 20.0
@export var interval_hit_gelap: float = 1.5

var energi: float = 20.0
var aktif: bool = true
var sudah_penuh: bool = false
var dialog_aktif: bool = false
var _timer_hit_gelap: float = 0.0
var modulate_aktif: bool = true

func set_modulate_aktif(aktif_modulate: bool) -> void:
	var berubah := modulate_aktif != aktif_modulate
	modulate_aktif = aktif_modulate
	if not modulate_aktif:
		_timer_hit_gelap = 0.0
	if berubah:
		status_gelap_berubah.emit(modulate_aktif)

func set_dialog_aktif(aktif_dialog: bool) -> void:
	dialog_aktif = aktif_dialog

func _ready() -> void:
	reset_cahaya(energi_awal)

func reset_cahaya(nilai_awal: float = -1.0) -> void:
	sudah_penuh = false
	dialog_aktif = false
	aktif = true
	_timer_hit_gelap = 0.0
	energi = clampf(energi_awal if nilai_awal < 0.0 else nilai_awal, 0.0, max_energi)
	cahaya_berubah.emit(energi, max_energi)

func _process(delta: float) -> void:
	if not aktif or sudah_penuh or dialog_aktif:
		return

	energi = maxf(energi - laju_turun_per_detik * delta, 0.0)
	cahaya_berubah.emit(energi, max_energi)

	if energi <= 0.0:
		cahaya_habis.emit()
		_timer_hit_gelap -= delta
		if _timer_hit_gelap <= 0.0:
			_timer_hit_gelap = interval_hit_gelap
			gelap_menyiksa.emit()
	else:
		_timer_hit_gelap = 0.0

func tambah_suar_hantu(jumlah: float = -1.0) -> void:
	if sudah_penuh or not modulate_aktif:
		return
	var naik: float = tambah_per_suar if jumlah < 0.0 else jumlah
	var cap: float = minf(max_energi, batas_suar_hantu)
	energi = minf(energi + naik, cap)
	aktif = true
	cahaya_berubah.emit(energi, max_energi)

func matikan_gelap_permanen() -> void:
	sudah_penuh = true
	aktif = false
	energi = max_energi
	cahaya_berubah.emit(energi, max_energi)
	cahaya_penuh.emit()
