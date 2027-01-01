{
  inputs,
  mylib,
}:
builtins.mapAttrs mylib.mkHost {
  pc = {
    system = "x86_64-linux";
    traits = ["graphical" "workstation" "gaming"];
  };
  laptop = {
    system = "aarch64-linux";
    nixpkgs = inputs.aurora.inputs.nixpkgs;
    traits = ["graphical" "workstation"];
  };
}
