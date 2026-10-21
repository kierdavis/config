{
  inputs = {
    nixpkgs = {
      type = "github";
      owner = "NixOS";
      repo = "nixpkgs";
      ref = "release-26.05";
    };
  };

  outputs = { nixpkgs, ... }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs { inherit system; };

    version = "1.104.2";
    qtsSystem = "arm-x19";

    src = pkgs.fetchFromGitHub {
      owner = "tailscale";
      repo = "tailscale";
      rev = "v${version}";
      leaveDotGit = true;
      hash = "sha256-BarhfbPgsNPsY8UIoK5e6Ago1OPAkCcOvfa/ww8wEck=";
    };

    distTool = pkgs.buildGo127Module (finalAttrs: {
      pname = "tailscale-dist";
      inherit version;
      inherit src;
      patches = [ ./qts_mini_version.patch ];
      subPackages = ["cmd/dist"];
      vendorHash = "sha256-VxuDS8QKZ82W/MOlfng0+ZCPSPl5KnK3FYW1puDiNe4=";
    });

    podmanRegistries = pkgs.writeText "registries.conf" ''
      unqualified-search-registries = ['docker.io']
    '';
    docker2podman = pkgs.writeShellScriptBin "docker" ''
      export CONTAINERS_REGISTRIES_CONF=${podmanRegistries}
      exec ${pkgs.podman}/bin/podman "$@"
    '';

    buildPhase2 = pkgs.writeShellScript "build-tailscale-qpkg-phase2" ''
      export PATH=${with pkgs; lib.makeBinPath [ distTool docker2podman git ]}:$PATH
      workdir=/tmp/tailscale-qpkg-build
      rm -rf $workdir
      cp -r ${src} $workdir
      cd $workdir
      chmod +w .
      dist build qnap/${qtsSystem}
    '';

  in {
    packages.${system} = {
      inherit distTool docker2podman buildPhase2;
      default = buildPhase2;
    };
  };
}
