{ ... }:
{
  projectRootFile = "flake.nix";
  programs.nixfmt.enable = true;
  programs.yamlfmt.enable = true;
  settings.formatter.nixfmt.excludes = [ "*.html.nix" ];
}
