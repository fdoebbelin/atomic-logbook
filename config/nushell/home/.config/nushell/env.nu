# Nushell Environment Config File
#
# version = "0.114.1"

# >>> NOCTAROW-BREW >>>
$env.PATH = ($env.PATH | prepend [
    "/var/home/linuxbrew/.linuxbrew/bin"
    "/var/home/linuxbrew/.linuxbrew/sbin"
])
$env.HOMEBREW_PREFIX = "/var/home/linuxbrew/.linuxbrew"
$env.HOMEBREW_CELLAR = "/var/home/linuxbrew/.linuxbrew/Cellar"
$env.HOMEBREW_REPOSITORY = "/var/home/linuxbrew/.linuxbrew/Homebrew"
# <<< NOCTAROW-BREW <<<

# >>> noctarow >>>
$env.EDITOR = "/var/home/linuxbrew/.linuxbrew/bin/hx"
$env.VISUAL = "/var/home/linuxbrew/.linuxbrew/bin/hx"

# Registry-Login dauerhaft ablegen, nicht in XDG_RUNTIME_DIR
$env.REGISTRY_AUTH_FILE = ($nu.home-dir | path join ".config/containers/auth.json")

# noctarow-Modul von ueberall importierbar
$env.NU_LIB_DIRS = ($env.NU_LIB_DIRS | append ($nu.home-dir | path join "Projekte/NoctaRow/"))
# <<< noctarow <<<

# >>> toolbox >>>
# Inside a toolbox: Rust per container in ~/.local/share/toolbox/<name>/,
# so containers and host do not share ~/.cargo (see config/distrobox/README.md).
# The prompt shows the container name.
if ("/run/.toolboxenv" | path exists) {
    let box = (open /run/.containerenv | from toml | get name)

    $env.CARGO_HOME = ($env.HOME | path join ".local/share/toolbox" $box "cargo")
    $env.RUSTUP_HOME = ($env.HOME | path join ".local/share/toolbox" $box "rustup")
    $env.PATH = ($env.PATH | prepend ($env.CARGO_HOME | path join "bin"))

    $env.PROMPT_COMMAND = {||
        let dir = ($env.PWD | str replace $env.HOME "~")
        $"(ansi { fg: '#ffffff', bg: '#8a4b12', attr: b }) ⬢ ($box) (ansi reset)(ansi yellow_bold) ($dir)(ansi reset)"
    }
    $env.PROMPT_INDICATOR = {|| $"(ansi yellow_bold) ❯ (ansi reset)" }
    $env.PROMPT_COMMAND_RIGHT = {|| "" }
}
# <<< toolbox <<<
