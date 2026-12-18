# pkgs/cwim-kanban.nix
{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage {
  pname = "cwim-kanban";
  version = "1.2.4";

  src = fetchFromGitHub {
    "owner": "cwimhq",
    "repo": "kanban",
    "rev": "97a4177ee2b181457af3dabf35e21aeb73563da2",
    "hash": "sha256-W9NvLCTRmRzcxpLTg0B6dWBHdzL6LPKXkiV+aqIdpnk="
  };

  npmDepsHash = "sha256-TgXkxI8qn76wptsJuMFGaq/tLcrK+Vmv8T5H1xPMMac=";

  meta = {
    description = "Local-first persistent Kanban memory layer and MCP server for AI agents";
    homepage = "https://github.com/cwimhq/kanban";
    mainProgram = "kanban";
  };
}
