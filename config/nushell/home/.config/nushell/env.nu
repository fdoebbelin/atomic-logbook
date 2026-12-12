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
