let carapace_completer = {|spans: list<string>|
    CARAPACE_LENIENT=1 carapace $spans.0 nushell ...$spans | from json
}

$env.config.completions.external.completer = {|place|
    let spans = $place.command
    let expanded = scope aliases | where name == $spans.0 | get -o 0.expansion
    let spans = if $expanded != null {
        $spans | skip 1 | prepend ($expanded | split row ' ')
    } else { $spans }

    match $spans.0 {
        docker => null
        _ => (do $carapace_completer $spans)
    }
}
