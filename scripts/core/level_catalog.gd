class_name LevelCatalog
extends RefCounted

## All levels in playing order. A level's id is also the name of its scene in scenes/levels.


static func create_levels() -> Array[LevelInfo]:
	return [
		LevelInfo.new("awakening", "Erwachen", 0, 4, 7, Color(0.2, 0.42, 0.45), Color(0.93, 0.82, 0.6),
			"Halten zum Fliegen, loslassen zum Fallen\nLeertaste, Maustaste oder Touch"),
		LevelInfo.new("thorn_path", "Dornenpfad", 0, 4, 8, Color(0.24, 0.45, 0.33), Color(0.86, 0.9, 0.58),
			"Dornen sind tödlich\nBring möglichst viele Klone ans Ziel"),
		LevelInfo.new("small_and_big", "Klein und groß", 0, 5, 9, Color(0.33, 0.33, 0.52), Color(0.96, 0.75, 0.62),
			"Minus macht klein, Plus macht groß"),
		LevelInfo.new("sawmill", "Sägewerk", 0, 5, 8, Color(0.42, 0.26, 0.26), Color(0.98, 0.72, 0.42),
			"Achte auf den Takt der Sägen"),
		LevelInfo.new("updraft", "Aufwind", 1, 5, 9, Color(0.2, 0.42, 0.62), Color(0.8, 0.93, 0.95),
			"Der Wind trägt oder drückt dich"),
		LevelInfo.new("rockfall", "Steinschlag", 1, 5, 9, Color(0.36, 0.3, 0.38), Color(0.85, 0.72, 0.68),
			"Warte, bis der Weg frei ist"),
		LevelInfo.new("express", "Eilflug", 1, 5, 9, Color(0.5, 0.22, 0.35), Color(1.0, 0.7, 0.45),
			"Pfeile ändern das Tempo"),
		LevelInfo.new("mills", "Mühlen", 2, 5, 9, Color(0.13, 0.3, 0.36), Color(0.6, 0.85, 0.75),
			"Flieg an den Flügeln vorbei"),
		LevelInfo.new("narrows", "Engpass", 2, 6, 11, Color(0.2, 0.18, 0.4), Color(0.75, 0.6, 0.85),
			"Klein bleiben hilft"),
		LevelInfo.new("homeward", "Heimflug", 2, 7, 13, Color(0.12, 0.17, 0.35), Color(0.98, 0.62, 0.45),
			"Alles Gelernte auf einem Weg"),
		LevelInfo.new("mushroom_grove", "Pilzhain", 3, 6, 11, Color(0.1, 0.32, 0.4), Color(0.62, 0.92, 0.78),
			"Pilze fangen dich über dem Abgrund auf"),
		LevelInfo.new("floodgates", "Schleusen", 3, 7, 13, Color(0.32, 0.2, 0.44), Color(0.95, 0.66, 0.72),
			"Berühre den Schalter, bevor du am Tor bist"),
		LevelInfo.new("blackout", "Finsternis", 3, 6, 11, Color(0.12, 0.2, 0.42), Color(0.5, 0.75, 0.95),
			"Du siehst nur, was nah bei dir ist"),
		LevelInfo.new("crystal_heart", "Kristallherz", 3, 7, 13, Color(0.3, 0.12, 0.4), Color(0.6, 0.9, 1.0),
			"Pilze, Tore, Sägen und enge Wege"),
		LevelInfo.new("ember_gorge", "Glutschlucht", 4, 6, 11, Color(0.36, 0.12, 0.14), Color(1.0, 0.62, 0.32),
			"Erst glüht der Schlot, dann kommt die Flamme"),
		LevelInfo.new("gale", "Sturmflug", 4, 7, 12, Color(0.18, 0.28, 0.36), Color(0.8, 0.84, 0.78),
			"Halte gegen den Wind"),
		LevelInfo.new("clockwork", "Uhrwerk", 4, 7, 12, Color(0.3, 0.22, 0.16), Color(0.94, 0.8, 0.5),
			"Alles hier hat seinen Takt"),
		LevelInfo.new("labyrinth", "Irrgarten", 4, 7, 13, Color(0.16, 0.3, 0.24), Color(0.82, 0.88, 0.56),
			"Viele Wege führen zum Ziel"),
		LevelInfo.new("night_shift", "Nachtschicht", 4, 7, 12, Color(0.2, 0.12, 0.26), Color(0.95, 0.55, 0.4),
			"Dunkel, heiß und verschlossen"),
		LevelInfo.new("daybreak", "Morgenröte", 4, 9, 16, Color(0.34, 0.24, 0.46), Color(1.0, 0.74, 0.55),
			"Bring sie alle nach Hause"),
	]
