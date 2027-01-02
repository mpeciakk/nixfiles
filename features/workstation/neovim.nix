{
  pkgs,
  lib,
  dotfiles,
  ...
}: let
  treesitter = pkgs.vimPlugins.nvim-treesitter.withPlugins (p:
    with p; [
      bash
      c
      c3
      cpp
      css
      diff
      dockerfile
      git_config
      git_rebase
      gitcommit
      gitignore
      html
      java
      javascript
      jsdoc
      json
      kdl
      lua
      make
      markdown
      markdown_inline
      nix
      nu
      python
      qmljs
      query
      regex
      sql
      toml
      tsx
      typescript
      typst
      vim
      vimdoc
      xml
      yaml
    ]);

  tools = with pkgs; [
    lua-language-server
    stylua
    nixd
    alejandra
    clang-tools
    typescript
    biome
    vscode-langservers-extracted
    tinymist
    websocat
    tdf
    fzf
    fd
  ];

  neovim = pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
    plugins =
      [treesitter]
      ++ (with pkgs.vimPlugins; [
        blink-cmp
        catppuccin-nvim
        claudecode-nvim
        conform-nvim
        diffview-plus-nvim
        friendly-snippets
        fzf-lua
        gitsigns-nvim
        mini-nvim
        nvim-lspconfig
        oil-nvim
        typst-preview-nvim
        which-key-nvim
      ]);
    wrapRc = false;
    wrapperArgs = ["--suffix" "PATH" ":" (lib.makeBinPath tools)];
  };
in {
  hjem.users.m = {
    packages = [neovim];
    xdg.config.files = dotfiles.linkDir "nvim";
  };
}
