local flake = '(builtins.getFlake "/home/m/projects/nixfiles")'

return {
  settings = {
    nixd = {
      nixpkgs = { expr = "import " .. flake .. ".inputs.nixpkgs { }" },
      options = { nixos = { expr = flake .. ".nixosConfigurations.laptop.options" } },
    },
  },
}
