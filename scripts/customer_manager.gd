class_name CustomerManager
extends Node2D


signal customer_spawned(customer: Customer)

signal customer_reached_service(customer: Customer)

signal customer_order_completed(customer: Customer)

signal customer_left(customer: Customer)


# =========================================================
# CONFIGURAÇÕES
# =========================================================

@export var customer_scene: PackedScene

@export_range(0.0, 10.0, 0.1)
var next_customer_delay: float = 1.0

@export var start_automatically: bool = true


# =========================================================
# REFERÊNCIAS
# =========================================================

@onready var entry_point: Marker2D = \
	$CustomerRoute/EntryPoint

@onready var service_point: Marker2D = \
	$CustomerRoute/ServicePoint

@onready var exit_point: Marker2D = \
	$CustomerRoute/ExitPoint


# =========================================================
# ESTADO
# =========================================================

var current_customer: Customer = null

var spawning_enabled: bool = true

var spawn_request_version: int = 0


# =========================================================
# INICIALIZAÇÃO
# =========================================================

func _ready() -> void:
	if start_automatically:
		call_deferred(
			"spawn_customer"
		)


# =========================================================
# CRIAÇÃO DO CLIENTE
# =========================================================

func spawn_customer() -> void:
	if not spawning_enabled:
		return

	if is_instance_valid(
		current_customer
	):
		return

	if customer_scene == null:
		push_error(
			"Nenhuma cena foi configurada "
			+ "em Customer Scene."
		)

		return

	var instance: Node = \
		customer_scene.instantiate()

	if not instance is Customer:
		push_error(
			"A cena configurada não possui "
			+ "o script Customer."
		)

		instance.free()

		return

	var new_customer: Customer = \
		instance as Customer

	current_customer = \
		new_customer

	add_child(
		current_customer
	)

	connect_customer_signals(
		current_customer
	)

	customer_spawned.emit(
		current_customer
	)

	current_customer.start_customer_route(
		entry_point.global_position,
		service_point.global_position,
		exit_point.global_position
	)


# =========================================================
# SINAIS
# =========================================================

func connect_customer_signals(
	customer: Customer
) -> void:
	customer.reached_service.connect(
		_on_customer_reached_service.bind(
			customer
		)
	)

	customer.order_completed.connect(
		_on_customer_order_completed.bind(
			customer
		)
	)

	customer.customer_exited.connect(
		_on_customer_exited.bind(
			customer
		)
	)


func _on_customer_reached_service(
	customer: Customer
) -> void:
	if customer != current_customer:
		return

	customer_reached_service.emit(
		customer
	)


func _on_customer_order_completed(
	customer: Customer
) -> void:
	if customer != current_customer:
		return

	customer_order_completed.emit(
		customer
	)


func _on_customer_exited(
	customer: Customer
) -> void:
	if customer != current_customer:
		return

	customer_left.emit(
		customer
	)

	current_customer = null

	schedule_next_customer()


# =========================================================
# PRÓXIMO CLIENTE
# =========================================================

func schedule_next_customer() -> void:
	if not spawning_enabled:
		return

	spawn_request_version += 1

	var current_version: int = \
		spawn_request_version

	await get_tree().create_timer(
		next_customer_delay
	).timeout

	if (
		current_version
		!= spawn_request_version
	):
		return

	if not spawning_enabled:
		return

	if is_instance_valid(
		current_customer
	):
		return

	spawn_customer()


# =========================================================
# CONTROLE
# =========================================================

func stop_spawning() -> void:
	spawning_enabled = false

	spawn_request_version += 1


func start_spawning() -> void:
	if spawning_enabled:
		return

	spawning_enabled = true

	if not is_instance_valid(
		current_customer
	):
		spawn_customer()


func remove_current_customer() -> void:
	if not is_instance_valid(
		current_customer
	):
		return

	current_customer.queue_free()

	current_customer = null
