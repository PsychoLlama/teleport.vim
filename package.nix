# `pkgs.callPackage "${teleport}/package.nix" { }`.
{
  lib,
  vimUtils,
  version ? "dirty",
}:

let
  fs = lib.fileset;
in

vimUtils.buildVimPlugin {
  pname = "teleport.vim";
  inherit version;

  src = fs.toSource {
    root = ./.;
    fileset = fs.unions [
      (fs.fileFilter (f: !f.hasExt "vader") ./autoload)
      ./plugin
      ./doc
    ];
  };

  meta = {
    homepage = "https://github.com/PsychoLlama/teleport.vim";
    license = lib.licenses.mit;
  };
}
