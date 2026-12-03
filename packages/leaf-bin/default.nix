{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, alsa-lib
, fontconfig
}:

stdenv.mkDerivation rec {
  pname = "leaf-bin";
  version = "0.20.2";

  src = fetchurl {
    url = "https://github.com/DeepanshuMishraa/leaf/releases/download/v${version}/leaf-x86_64-unknown-linux-gnu.tar.gz";
    hash = "sha256-3RTxLLCBxnl5+jFmXF7zAcKE83/K0jge8XFdXDaNsd0=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    alsa-lib
    stdenv.cc.cc.lib
  ];

  # font-kit and fontique dlopen libfontconfig at runtime on Linux.
  appendRunpaths = [ (lib.makeLibraryPath [ fontconfig ]) ];

  installPhase = ''
    runHook preInstall

    install -Dm755 leaf $out/bin/leaf
    install -Dm644 LICENSE $out/share/licenses/leaf/LICENSE
    install -Dm644 README.md $out/share/doc/leaf/README.md

    runHook postInstall
  '';

  meta = {
    description = "Read PDFs, markdown files and web articles in the terminal";
    homepage = "https://leaf.dipxsy.app";
    changelog = "https://github.com/DeepanshuMishraa/leaf/releases/tag/v${version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "leaf";
  };
}
