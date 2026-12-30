extends Node
signal status_changed(message: String)
const DEFAULT_PORT := 24567
const MAX_CLIENTS := 16
var peer: ENetMultiplayerPeer
var is_host := false

func host_game(port: int = DEFAULT_PORT) -> Error:
    leave_game()
    peer = ENetMultiplayerPeer.new()
    var err := peer.create_server(port, MAX_CLIENTS)
    if err != OK:
        status_changed.emit("Ошибка запуска сервера: %s" % error_string(err))
        return err
    multiplayer.multiplayer_peer = peer
    is_host = true
    status_changed.emit("Локальный сервер запущен, UDP %d" % port)
    return OK

func join_game(address: String, port: int = DEFAULT_PORT) -> Error:
    if address.strip_edges().is_empty():
        status_changed.emit("Введите IP сервера")
        return ERR_INVALID_PARAMETER
    leave_game()
    peer = ENetMultiplayerPeer.new()
    var err := peer.create_client(address.strip_edges(), port)
    if err != OK:
        status_changed.emit("Ошибка подключения: %s" % error_string(err))
        return err
    multiplayer.multiplayer_peer = peer
    is_host = false
    status_changed.emit("Подключение к %s…" % address)
    return OK

func leave_game() -> void:
    multiplayer.multiplayer_peer = null
    peer = null
    is_host = false

func _ready() -> void:
    multiplayer.connected_to_server.connect(func(): status_changed.emit("Подключено к миру"))
    multiplayer.connection_failed.connect(func(): status_changed.emit("Не удалось подключиться"))
    multiplayer.server_disconnected.connect(func(): status_changed.emit("Связь с сервером потеряна"))
