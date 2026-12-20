{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, makeWrapper
}:

stdenv.mkDerivation rec {
  pname = "motherduck-cli";
  version = "2.0.1-2026-12-238";

  src = fetchurl {
    url = "https://cli.motherduck.com/v${version}/linux-x64/motherduck";
    hash = "sha256-Ojt0m9r9g6gNvWiWJoWk6IE1SCazcz35Db+wEyih+ic=";
  };

  dontUnpack = true;
  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/motherduck

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/motherduck \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ stdenv.cc.cc.lib ]}
  '';

  meta = {
    description = "MotherDuck command-line interface";
    homepage = "https://motherduck.com/docs/getting-started/interfaces/motherduck-cli/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "motherduck";
  };
}
