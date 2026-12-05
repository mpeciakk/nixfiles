let
  root = "/home/m/projects/nixfiles";

  source = rel:
    if builtins.pathExists (../. + "/${rel}")
    then "${root}/${rel}"
    else throw "nixfiles: brak pliku ${rel}";

  configEntry = rel: {
    name = rel;
    value.source = source "config/${rel}";
  };
in {
  inherit source;

  subdirs = rel: let
    entries = builtins.readDir (../. + "/${rel}");
  in
    builtins.filter (n: entries.${n} == "directory") (builtins.attrNames entries);

  link = dir: names: builtins.listToAttrs (map (n: configEntry "${dir}/${n}") names);

  linkDir = dir: builtins.listToAttrs [(configEntry dir)];

  bin = names:
    builtins.listToAttrs (map (n: {
        name = ".local/bin/${n}";
        value.source = source "bin/${n}";
      })
      names);
}
