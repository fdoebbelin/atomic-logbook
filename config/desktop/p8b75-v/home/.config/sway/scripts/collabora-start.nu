#!/usr/bin/env nu
# Blendet das Collabora-Startfenster aus, sobald ein Dokumentfenster erscheint
const START = "Collabora Office - Start"

swaymsg -t subscribe -m '["window"]'
| lines
| each {|zeile|
    let ev = ($zeile | from json)
    let c = $ev.container
    if (
        $ev.change in [new title]
        and ($c.sandbox_app_id? == "com.collaboraoffice.Office")
        and ($c.type == "con")
        and ($c.name? != $START)
    ) {
        ^swaymsg $'[title="^($START)$"] move scratchpad' | complete | ignore
    }
}
| ignore
