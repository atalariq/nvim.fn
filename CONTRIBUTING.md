# Contributing

Run `just check` before sending a change. It runs the installer tests,
evaluates the flake, checks formatting, builds the portable and editor smoke
checks, and starts the editor in a throwaway home.

- One package: `modules/` builds `.#neovim`. Do not add a second profile.
- No language toolchains and no custom plugin packaging. Use nixpkgs or nvf;
  project tooling reaches the editor through `PATH` (see `docs/tooling.md`).
- Personal changes belong in `~/.config/nvf/user.lua`, not in the repository.
- Commit messages: one intent per commit, present tense, explain why.
- The installer is deliberately one destination. Do not add a manifest back.
