# Web pack: Next.js, TanStack, Astro, Elysia, React, Vue, Svelte, Tailwind, Effect.
{
  pkgs,
  full ? true,
}:
let
  vp = pkgs.vimPlugins;
  gp = vp.nvim-treesitter.grammarPlugins;
in
{
  start = [ ];
  optAttrs = pkgs.lib.optionalAttrs full {
    "nvim-ts-autotag" = vp.nvim-ts-autotag;
  };
  grammars = with gp; [
    astro
    css
    dockerfile
    graphql
    html
    javascript
    jsdoc
    prisma
    scss
    svelte
    tsx
    typescript
    vue
    xml
  ];
}
