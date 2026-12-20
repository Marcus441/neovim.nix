{
  flake.modules.nvf.core = { lib, ... }: {
    vim = {
      languages.csharp.enable = true;

      # Roslyn (roslyn-ls, the dotnet format engine) formats from .editorconfig by
      # default. csharpier only runs in repos that opt in to it with a config file
      # or a dotnet tool manifest; everywhere else conform falls back to the LSP.
      formatter.conform-nvim.setupOpts.formatters_by_ft.cs = [ "csharpier" ];
      formatter.conform-nvim.setupOpts.formatters.csharpier.condition = lib.mkLuaInline ''
        function(_, ctx)
          local configs = { ".csharpierrc", ".csharpierrc.json", ".csharpierrc.yaml", ".csharpierrc.yml" }
          for dir in vim.fs.parents(ctx.filename) do
            for _, name in ipairs(configs) do
              if vim.uv.fs_stat(dir .. "/" .. name) then
                return true
              end
            end
            for _, manifest in ipairs({ "/.config/dotnet-tools.json", "/dotnet-tools.json" }) do
              local f = io.open(dir .. manifest)
              if f then
                local pinned = f:read("*a"):lower():find("csharpier", 1, true)
                f:close()
                if pinned then
                  return true
                end
              end
            end
          end
          return false
        end
      '';

      augroups = [ { name = "CSharpIndent"; } ];
      autocmds = [
        {
          event = [ "FileType" ];
          pattern = [ "cs" ];
          desc = "Use smartindent for C# since treesitter has no indent queries";
          group = "CSharpIndent";
          callback = lib.mkLuaInline ''
            function()
              vim.bo.indentexpr = ""
              vim.bo.smartindent = true
            end
          '';
        }
      ];
    };
  };

  flake.modules.nvf.dev =
    {
      pkgs,
      lib,
      ...
    }:
    {
      vim = {
        languages.csharp = {
          lsp = {
            enable = true;
            servers = [ "roslyn-ls" ];
          };
          extensions.roslyn-nvim = {
            enable = true;
            setupOpts.filewatching = "roslyn";
          };
        };

        lsp.servers.roslyn = {
          capabilities.workspace.didChangeWatchedFiles.dynamicRegistration = false;
          settings."csharp|formatting".dotnet_organize_imports_on_format = true;
        };

        # HACK: matches roslyn.nvim's internal "__virtual.html" buffer suffix so html only attaches to razor buffers
        # TODO: implement a way to only attach roslyn to html files in razor project
        lsp.servers.html = {
          enable = true;
          root_dir = lib.mkLuaInline ''
            function(bufnr, on_dir)
              if vim.api.nvim_buf_get_name(bufnr):match("__virtual%.html$") then
                on_dir(vim.fn.getcwd())
              end
            end
          '';
        };

        debugger.nvim-dap = {
          adapters.coreclr = {
            type = "executable";
            command = "${pkgs.netcoredbg}/bin/netcoredbg";
            args = [ "--interpreter=vscode" ];
          };
          configurations.cs = [
            {
              type = "coreclr";
              name = "launch - netcoredbg";
              request = "launch";
              program = lib.mkLuaInline ''
                function()
                  return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
                end
              '';
            }
          ];
        };

        extraPackages = [
          pkgs.netcoredbg
          pkgs.dotnet-sdk_10
          pkgs.vscode-langservers-extracted
        ];
      };
    };
}
