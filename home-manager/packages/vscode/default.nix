{
  inputs,
  config,
  lib,
  pkgs,
  ...
}: let
  commonExtensions =
    (with pkgs.vscode-extensions; [
      streetsidesoftware.code-spell-checker
      gruntfuggly.todo-tree
      redhat.vscode-yaml
      mkhl.direnv
      jnoortheen.nix-ide
      kamadorueda.alejandra
    ])
    ++ (with inputs.nix-vscode-extensions.extensions.${pkgs.stdenv.hostPlatform.system}.vscode-marketplace; [
      pixl-garden.bongocat
      passeriform.direnv-vscode-profile
    ])
    ++ (with inputs.nix-vscode-extensions.extensions.${pkgs.stdenv.hostPlatform.system}.open-vsx; [
      azir-11.azir-vscode-theme
    ]);

  nixSettings = builtins.fromJSON (builtins.readFile ./settings/nix.json);

  cExtensions = with pkgs.vscode-extensions; [
    llvm-vs-code-extensions.vscode-clangd
    vadimcn.vscode-lldb
    xaver.clang-format
  ];

  webExtensions =
    (with pkgs.vscode-extensions; [
      mikestead.dotenv
      editorconfig.editorconfig
      wix.vscode-import-cost
      yoavbls.pretty-ts-errors
    ])
    ++ (with inputs.nix-vscode-extensions.extensions.${pkgs.stdenv.hostPlatform.system}.open-vsx; [
      antfu.vite
      oxc.oxc-vscode
      vitest.explorer
      bradlc.vscode-tailwindcss
      stivo.tailwind-fold
    ]);

  rustExtensions =
    (with pkgs.vscode-extensions; [
      rust-lang.rust-analyzer
      hbenl.vscode-test-explorer
      ms-vscode.test-adapter-converter
      vadimcn.vscode-lldb
    ])
    ++ (with inputs.nix-vscode-extensions.extensions.${pkgs.stdenv.hostPlatform.system}.vscode-marketplace; [
      swellaby.vscode-rust-test-adapter
      tamasfe.even-better-toml
    ]);

  pythonExtensions = with pkgs.vscode-extensions; [
    ms-python.python
    ms-python.vscode-pylance
    ms-python.black-formatter
  ];

  scadExtensions = with inputs.nix-vscode-extensions.extensions.${pkgs.stdenv.hostPlatform.system}.vscode-marketplace; [
    leathong.openscad-language-support
    thijsdaniels.vscode-openscad-preview
  ];

  pythonSettings = builtins.fromJSON (builtins.readFile ./settings/python.json);

  userSettings = builtins.fromJSON (builtins.readFile ./settings/user.json);

  mergeSettings = builtins.foldl' lib.recursiveUpdate {};
in {
  home.packages = with pkgs; [vscodium];

  programs.vscodium = {
    enable = true;
    profiles = {
      default = {
        inherit userSettings;
        extensions = commonExtensions;
      };
      nix = {
        userSettings = mergeSettings [userSettings nixSettings];
        extensions = commonExtensions;
      };
      c = {
        inherit userSettings;
        extensions = commonExtensions ++ cExtensions;
      };
      web = {
        inherit userSettings;
        extensions = commonExtensions ++ webExtensions;
      };
      python = {
        userSettings = mergeSettings [userSettings pythonSettings];
        extensions = commonExtensions ++ pythonExtensions;
      };
      rust = {
        inherit userSettings;
        extensions = commonExtensions ++ rustExtensions;
      };
      scad = {
        inherit userSettings;
        extensions = commonExtensions ++ scadExtensions;
      };
    };
  };

  home.shellAliases.code = "codium";

  xdg.mimeApps = let
    associations =
      builtins.listToAttrs (map (mime: {
        name = mime;
        value = "codium.desktop";
      }) ["text/xml" "text/html" "text/plain" "text/javascript" "application/json"])
      // builtins.listToAttrs (map (mime: {
        name = mime;
        value = "codium-url-handler.desktop";
      }) ["x-scheme-handler/vscode" "x-scheme-handler/vscodium"]);
  in
    lib.mkIf config.xdg.mimeApps.enable {
      defaultApplicationPackages = with pkgs; [vscodium];
      associations.added = associations;
      defaultApplications = associations;
    };
}
