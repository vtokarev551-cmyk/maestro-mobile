extends Node
const SAVE_PATH := "user://maestro_profile.json"
const RANKS := {"PLAYER":{"prefix":"[Игрок]","level":0},"VIP":{"prefix":"[VIP]","level":1},"MODERATOR":{"prefix":"[Мод]","level":2},"ADMIN":{"prefix":"[Админ]","level":3},"DEVELOPER":{"prefix":"[Dev]","level":4},"OWNER":{"prefix":"[OWNER]","level":5}}
const MINI_GAMES := ["BedWars","SkyWars","Паркур","PvP-арена","Гонки"]
const VEHICLES := ["Автомобиль","Спорткар","Внедорожник","Мотоцикл"]
const FURNITURE := ["Диван","Кресло","Стол","Шкаф","Телевизор"]
const SPACE_ITEMS := ["Ракета","Стартовая площадка","Космический костюм"]
var profile := {"nickname":"MaestroMisha","rank":"OWNER","coins":1000,"owned_items":[]}
func _ready() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
        var data = JSON.parse_string(f.get_as_text())
        if data is Dictionary: profile = data
    else: save_profile()
func get_prefix(rank: String) -> String:
    return str(RANKS.get(rank, RANKS.PLAYER).prefix)
func save_profile() -> void:
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f: f.store_string(JSON.stringify(profile))
