# Builds the wrapped nvim.fn package using mnw (Minimal Neovim Wrapper).
# All editor behavior lives in config/nvim/ (100% shared Lua); Nix assembles
# plugins, grammars, minimal CLI tools, and the feature manifest.
{
  mnw,
  pkgs,
  preset ? "full",
  packs ? { },
  integrations ? { },
  nerdFont ? true,
  # Default uses the store copy of config/nvim. A host may pass a live path so
  # Lua modules, ftplugins, queries, and snippets stay editable without rebuild.
  runtime ? ../config/nvim,
}:
let
  inherit (pkgs) lib;
  isFull = preset != "minimal";

  defaultPacks =
    if isFull then
      {
        base = true;
        web = true;
        rust = true;
        cpp = true;
        go = true;
        prose = true;
      }
    else
      {
        base = true;
        web = false;
        rust = false;
        cpp = false;
        go = false;
        prose = true;
      };

  enabledPacks = defaultPacks // packs;

  defaultIntegrations = {
    rex = true;
    wakatime = true;
    git_tui = true;
  };
  enabledIntegrations = defaultIntegrations // integrations;

  core = import ./packs/core.nix {
    inherit pkgs;
    full = isFull;
  };

  optionalPackDefs = {
    web = import ./packs/web.nix {
      inherit pkgs;
      full = isFull;
    };
    rust = import ./packs/rust.nix {
      inherit pkgs;
      full = isFull;
    };
    cpp = import ./packs/cpp.nix {
      inherit pkgs;
      full = isFull;
    };
    go = import ./packs/go.nix {
      inherit pkgs;
      full = isFull;
    };
    prose = import ./packs/prose.nix {
      inherit pkgs;
      full = isFull;
    };
  };

  activeOptionalPacks = lib.attrValues (
    lib.filterAttrs (name: _: enabledPacks.${name} or false) optionalPackDefs
  );

  allPacks = [ core ] ++ activeOptionalPacks;
  allStart = lib.concatMap (p: p.start or [ ]) allPacks;
  allGrammars = lib.unique (lib.concatMap (p: p.grammars or [ ]) allPacks);
  allOptAttrs = lib.foldl' (acc: p: acc // (p.optAttrs or { })) { } allPacks;

  runtimePath = "${runtime}";

  manifestJson = builtins.toJSON {
    nix = true;
    inherit preset;
    full = isFull;
    nerd_font = nerdFont;
    packs = enabledPacks;
    integrations = enabledIntegrations;
    snippets_path = "${runtimePath}/snippets";
  };
in
mnw.lib.wrap pkgs {
  appName = "nvim-fn";
  appNameMethod = "set";
  desktopEntry = true;

  # Preserve "neovim" in the derivation name for downstream checks.
  extraBuilderArgs = {
    pname = if isFull then "neovim-fn" else "neovim-fn-minimal";
  };

  extraBinPath = core.extraBinPath;

  plugins = {
    start = allStart ++ allGrammars;
    optAttrs = allOptAttrs;
  };

  initLua = ''
    if vim.loader then
      vim.loader.enable()
    end

    vim.opt.runtimepath:prepend(${builtins.toJSON runtimePath})
    vim.opt.runtimepath:append(${builtins.toJSON "${runtimePath}/after"})
    vim.cmd.packloadall()

    vim.g.nvim_fn = vim.json.decode(${builtins.toJSON manifestJson})
    require("nvim_fn").setup()
  '';
}
