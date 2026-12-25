# nvim/nix/tools.nix


pkgs: with pkgs; [
    neovim
    ripgrep
    fzf
    fd
    git
    lazygit
    gh gh-dash
    texliveMedium texlab
    zathura
    imagemagick
    quarto
    gcc clang-tools
    tree-sitter
    lua-language-server
    vim-language-server
    nixd
    marksman
    bash-language-server
    shellcheck
    basedpyright ruff
    (symlinkJoin {
        name = "qmlls";
        paths = [ qt6.qtdeclarative ];
        buildInputs = [ makeWrapper ];
        postBuild = ''wrapProgram $out/bin/qmlls --unset QML2_IMPORT_PATH --unset QML_IMPORT_PATH'';
    })
]
