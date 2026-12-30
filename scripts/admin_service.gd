extends Node
func can_execute(rank: String, command: String) -> bool:
    var levels := {"kick":2,"mute":2,"ban":3,"give":3,"rank":4}
    return int(GameSystems.RANKS.get(rank, GameSystems.RANKS.PLAYER).level) >= int(levels.get(command, 999))
