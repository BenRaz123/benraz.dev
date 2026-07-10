{ inputs }:
{
  _prefix,
  _class,
  options,
  specialArgs,
  pkgs,
  lib,
  config,
}:
let
  siteMetadata = config.website.metadata;
  inherit (inputs.htmnix) call DOCTYPE raw;
  importHTML = path: args: toString (call path (args // { inherit siteMetadata lib raw; }));
in
{
  website.layouts = {
    base =
      {
        path,
        content,
        metadata,
        ...
      }@args:
      DOCTYPE + (importHTML ./html/base.html.nix args);
    page = { metadata, content, ... }@args: importHTML ./html/page.html.nix args;
    home = { ... }@args: importHTML ./html/home.html.nix args;
  };
}
