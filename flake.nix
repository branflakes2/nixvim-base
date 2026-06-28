{
  description = "A base nixvim configuration to be imported by other projects and nix configs";
  inputs = {
    nixvim.url = "github:nix-community/nixvim";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  };
  outputs = { self, nixpkgs, nixvim }: let
    systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
    lib = nixpkgs.lib;
  in rec {
    nixvimConfig = {  
      colorschemes.everforest.enable = true;
      plugins.cmp = {
        enable = true;
        autoEnableSources = true;
        settings.sources = [
          { name = "nvim_lsp"; }
          { name = "path"; }
          { name = "buffer"; }
        ];
        settings.mapping = {
            "<C-p>" = "cmp.mapping.select_prev_item()";
            "<C-n>" = "cmp.mapping.select_next_item()";
            "<C-d>" = "cmp.mapping.scroll_docs(-4)";
            "<C-f>" = "cmp.mapping.scroll_docs(4)";
            "<C-Space>" = "cmp.mapping.complete()";
            "<C-e>" = "cmp.mapping.close()";
            "<C-y>" = ''cmp.mapping.confirm({
               behavior = cmp.ConfirmBehavior.Replace,
               select = true,
            })'';
            "<Tab>" = ''cmp.mapping(cmp.mapping.select_next_item(), { "i", "s" })'';
            "<S-Tab>" = ''cmp.mapping(cmp.mapping.select_prev_item(), { "i", "s" })'';
          };
        };
        plugins.lspconfig.enable = true;
        opts.number = true;
        extraConfigLua = ''
          -- Show line diagnostics automatically in hover window
          vim.o.updatetime = 1000
          vim.cmd [[autocmd CursorHold * lua vim.diagnostic.open_float(nil, {focus=false})]]
          vim.keymap.set({'n', 'i', 'v'}, '<C-t>', '<Cmd>NvimTreeToggle<CR>', {})
        '';
    };
    makeNixvim = (builtins.foldl' lib.recursiveUpdate { } (builtins.map (system: {
      ${system} = addtlConfig: (nixvim.legacyPackages.${system}.makeNixvim (lib.recursiveUpdate nixvimConfig addtlConfig));
    }) systems));
  };
}
