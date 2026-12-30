{ lib, ... }:
let
  c = {
    base00 = "#121314"; # background
    base01 = "#1B1D1F"; # panels, current line
    base02 = "#2B2E32"; # visual selection
    base03 = "#8E8F91"; # comments
    base04 = "#B9B3AC";
    base05 = "#E8E4DF";
    base06 = "#F3F0EC";
    base07 = "#FBF9F6";
    base08 = "#EE8B82";
    base09 = "#E6B588";
    base0A = "#E4CF9C";
    base0B = "#AEC79B";
    base0C = "#AACBC2";
    base0D = "#CBCAD2";
    base0E = "#B4B9DE";
    base0F = "#C49A80";
  };

  selection = "#434A54"; # selected row in menus and pickers
  match = "#5C4B2C";
in
{
  flake.modules.nvf.core = { config, ... }: {
    vim = {
      globals.theme_transparent = lib.mkDefault true;

      theme = {
        enable = true;
        default = "base16";
        themes.base16 = {
          enable = true;
          setupOpts = c // {
            transparent = config.vim.globals.theme_transparent;
          };
        };
      };

      highlight = {
        Identifier.fg = c.base05;
        TSVariable.fg = c.base05;

        PmenuSel = {
          bg = selection;
          bold = true;
        };
        SnacksPickerListCursorLine.bg = selection;
        SnacksPickerPreviewCursorLine.bg = c.base02;
        SnacksPickerDir.fg = c.base04;
        SnacksPickerSearch = {
          fg = c.base07;
          bg = match;
          bold = true;
        };
      };
    };
  };

  flake.modules.nvf.neovide.vim.globals.theme_transparent = false;
}
