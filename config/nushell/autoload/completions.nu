$env.config.completions.external.completer = {|place|
    CARAPACE_LENIENT=1 carapace $place.command.0 nushell ...$place.command | from json
}
