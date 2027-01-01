{ lib
, stdenv
, fetchurl
, nodejs_26
}:

let
  version = "202612251826";
  piEnvVersion = "1.12.0-build.${version}";
  esbuildVersion = "0.28.2";
  dlBase = "https://dl.earendil.com/pi-roam/stable/files";

  src = fetchurl {
    url = "${dlBase}/pi-roam-${version}.tar.gz";
    hash = "sha256-tpoNGNhXdlMx3YtADPGiAruUoZi/QPevSfEzmAGEbQk=";
  };

  esbuildSrc = fetchurl {
    url = "https://registry.npmjs.org/@esbuild/linux-x64/-/linux-x64-${esbuildVersion}.tgz";
    hash = "sha512-4xTZr1FUmSoQW4XIWmit3tzQrUTZM+N3P0XV8xROKYF50XfI7xeO90+1bZvNwxIufQ9hDQVRJH5YhgPVF8A/HQ==";
  };

  piEnvTarballs = [
    (fetchurl {
      url = "${dlBase}/pi-env-${piEnvVersion}-linux-x64.tar.gz";
      hash = "sha256-UJDtl3qz8ZBIpnVF7awYi1dK8/dNPi0D7uAsHkX6lx0=";
    })
    (fetchurl {
      url = "${dlBase}/pi-env-${piEnvVersion}-linux-arm64.tar.gz";
      hash = "sha256-Ztg/MOm8rnnYmyHHAd/Mx/7WOhh0Ph7hkNALVY/5hrc=";
    })
    (fetchurl {
      url = "${dlBase}/pi-env-${piEnvVersion}-darwin-arm64.tar.gz";
      hash = "sha256-xmEfaZWLWrLnkOvoZ/EwCY3jdB0E0diHrleFDi2TQKA=";
    })
    (fetchurl {
      url = "${dlBase}/pi-env-${piEnvVersion}-darwin-x64.tar.gz";
      hash = "sha256-7mswMVicTgsiQDIP+Cn6NRKAgyRNke6kdwpyoDjg8r4=";
    })
  ];
in
stdenv.mkDerivation {
  pname = "pi-roam";
  inherit version src;

  dontUnpack = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    libexec="$out/libexec/pi-roam"
    mkdir -p "$libexec/node/bin" "$libexec/pi-env" "$out/bin"

    tar -xzf "${src}" -C "$libexec"

    ln -s "${nodejs_26}/bin/node" "$libexec/node/bin/node"
    tar -xzf "${esbuildSrc}" --strip-components=2 -C "$libexec/node/bin" package/bin/esbuild
    chmod 0755 "$libexec/node/bin/esbuild"

    ${lib.concatMapStringsSep "\n" (tb: ''
      tar -xzf "${tb}" -C "$libexec/pi-env"
    '') piEnvTarballs}

    # Nixpkgs splits nodejs_26's node binary (nodejs-slim) and npm into separate
    # store paths, so process.execPath does not sit beside lib/node_modules/npm.
    # Add nodejs_26's bundled npm-cli.js so `pi-roam plugin install npm:...` works.
    substituteInPlace "$libexec/node_modules/@earendil-works/pi-roam/dist/src/plugin-sources/commands.js" \
      --replace-fail \
        'const candidates = [join(bin, "..", "lib", ...cli), join(bin, ...cli)];' \
        'const candidates = ["${nodejs_26}/lib/node_modules/npm/bin/npm-cli.js", join(bin, "..", "lib", ...cli), join(bin, ...cli)];'
    substituteInPlace "$libexec/node_modules/@earendil-works/pi-roam/dist/main.js" \
      --replace-fail \
        'cli=["node_modules","npm","bin","npm-cli.js"],candidates=[' \
        'cli=["node_modules","npm","bin","npm-cli.js"],candidates=["${nodejs_26}/lib/node_modules/npm/bin/npm-cli.js",'

    ln -s ../libexec/pi-roam/bin/pi-roam "$out/bin/pi-roam"

    runHook postInstall
  '';

  meta = {
    description = "Pi Roam self-hosted multiplayer agentic server and CLI";
    homepage = "https://pi.dev";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "pi-roam";
  };
}
