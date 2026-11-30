{ lib
, stdenv
, rustPlatform
, fetchFromGitHub
, fetchurl
, pkg-config
, qt6
, fontconfig
, libnotify
, libxkbcommon
, wayland
, openssh
, xdg-utils
}:

let
  pname = "little-arms";
  version = "0.1.2";

  src = fetchFromGitHub {
    owner = "ryanrhughes";
    repo = "little-arms";
    tag = "v${version}";
    hash = "sha256-xsLlZ+pHGilJQFKrxvnKauh+zHMgy2gVDmw5i6E2O1M=";
  };

  vtVersion = "1.0.2";
  zigVersion = "0.17.1";

  libghosttyVtSrc = fetchurl {
    url = "https://release.files.ghostty.org/libghostty-vt/${vtVersion}/libghostty-vt-${vtVersion}.tar.gz";
    sha256 = "1dcafa8a3357f3a6bbf4f2696e61de611400c5469518716793dfffd35f008b3e";
  };

  libghosttyVtDeps = fetchurl {
    url = "https://release.files.ghostty.org/libghostty-vt/${vtVersion}/libghostty-vt-${vtVersion}-deps.tar.gz";
    sha256 = "c56156dbea82fdf71f13bf0d704cdf4393b6a04208d7f9691e0d7f60c7f9ca4d";
  };

  zigBin = fetchurl {
    url = "https://ziglang.org/download/${zigVersion}/zig-x86_64-linux-${zigVersion}.tar.xz";
    sha256 = "3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a";
  };

  libghosttyVt = stdenv.mkDerivation {
    pname = "libghostty-vt-little-arms";
    version = vtVersion;
    inherit src;

    dontConfigure = true;

    postPatch = ''
      substituteInPlace scripts/build-libghostty-vt.sh \
        --replace-fail '-Dcpu=baseline' '-Dtarget=x86_64-linux-gnu -Dcpu=baseline'
    '';

    buildPhase = ''
      runHook preBuild

      mkdir -p "$TMPDIR/zig" "$TMPDIR/vt-sources" "$TMPDIR/zig-cache"
      tar -xJf ${zigBin} -C "$TMPDIR/zig" --strip-components=1
      ln -s ${libghosttyVtSrc} "$TMPDIR/vt-sources/libghostty-vt-${vtVersion}.tar.gz"
      ln -s ${libghosttyVtDeps} "$TMPDIR/vt-sources/libghostty-vt-${vtVersion}-deps.tar.gz"

      PATH="$TMPDIR/zig:$PATH" \
        ZIG_GLOBAL_CACHE_DIR="$TMPDIR/zig-cache" \
        LIBGHOSTTY_VT_SOURCES="$TMPDIR/vt-sources" \
        sh scripts/build-libghostty-vt.sh "$out"

      runHook postBuild
    '';

    dontInstall = true;
  };

  qtEnv = qt6.env "qt6-little-arms" [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
    qt6.qtsvg
    qt6.qtshadertools
  ];
in
rustPlatform.buildRustPackage {
  inherit pname version src;

  cargoHash = "sha256-ktYg4WJpiDS2bzknEU7+1jUrUgRtEI+hVbjuSh/a3og=";

  cargoBuildFlags = [ "-p" "little-arms" ];
  cargoTestFlags = [ "-p" "little-arms" ];

  nativeBuildInputs = [
    pkg-config
    qt6.wrapQtAppsHook
    qtEnv
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
    qt6.qtsvg
    qt6.qtshadertools
    fontconfig
    libxkbcommon
    wayland
  ];

  LIBGHOSTTY_VT_DIR = "${libghosttyVt}";

  postPatch = ''
    substituteInPlace app/build.rs \
      --replace-fail \
        'builder.include_dir(vt_dir.join("include")).build();' \
        $'builder.include_dir(vt_dir.join("include")).build();\n    if vt_lib.join("libghostty-vt.a").is_file() { println!("cargo::rustc-link-lib=static=ghostty-vt"); }'
    substituteInPlace app/src/main.rs \
      --replace-fail \
        'std::env::set_var("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1");' \
        ""
  '';

  preBuild = ''
    export QMAKE="${qtEnv}/bin/qmake"
    export PATH="${qtEnv}/bin:$PATH"
  '';

  preCheck = ''
    export QMAKE="${qtEnv}/bin/qmake"
    export PATH="${qtEnv}/bin:$PATH"
  '';

  postInstall = ''
    install -Dm644 packaging/little-arms.desktop $out/share/applications/little-arms.desktop
    install -Dm644 packaging/icons/little-arms.svg $out/share/icons/hicolor/scalable/apps/little-arms.svg
    install -Dm644 LICENSE $out/share/licenses/${pname}/LICENSE
    cp -r ${libghosttyVt}/share/licenses/libghostty-vt $out/share/licenses/${pname}/
    install -Dm644 LICENSES/lucide-ISC.txt $out/share/licenses/${pname}/lucide-ISC.txt
    install -Dm644 LICENSES/feather-MIT.txt $out/share/licenses/${pname}/feather-MIT.txt
  '';

  qtWrapperArgs = [
    "--prefix PATH : ${lib.makeBinPath [ libnotify openssh xdg-utils ]}"
  ];

  meta = {
    description = "Native Linux desktop client for Rex";
    homepage = "https://github.com/ryanrhughes/little-arms";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "little-arms";
  };
}
