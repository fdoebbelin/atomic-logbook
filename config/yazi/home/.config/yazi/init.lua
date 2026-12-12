-- Git-Status pro Datei in der Dateiliste (Plugin yazi-rs/plugins:git)
require("git"):setup {
	-- Position des Statuszeichens in der Linemode-Spalte
	order = 1500,
}

-- Verzeichnisvorschau mit eza (Plugin ahkohd/eza-preview)
require("eza-preview"):setup {
	-- Baumansicht statt Liste, 2 Ebenen tief
	default_tree = true,
	level = 2,
	icons = true,
	-- Versteckte Dateien zeigen, .gitignore beachten, .git-Verzeichnis ausblenden
	all = true,
	git_ignore = true,
	ignore_glob = { ".git" },
}
