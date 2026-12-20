{ lib
, python3Packages
, fetchFromGitHub
, bash
, git
, gh
, jdk21_headless
, maven
}:

python3Packages.buildPythonApplication rec {
  pname = "specular";
  version = "1.7.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "specular-org";
    repo = "Specular";
    tag = "v${version}";
    hash = "sha256-2YkuP3zZDJ2Sef4102KGHdB2dxo6/T78MqQRBynAq8g=";
  };

  build-system = [
    python3Packages.hatchling
  ];

  buildInputs = [
    bash
  ];

  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [
      bash
      git
      gh
      jdk21_headless
      maven
    ])
  ];

  doCheck = false;

  pythonImportsCheck = [ "specular_cli" ];

  meta = {
    description = "An agentic tool for finding deep bugs in system code using TLA+";
    homepage = "https://github.com/specular-org/Specular";
    changelog = "https://github.com/specular-org/Specular/releases/tag/v${version}";
    license = with lib.licenses; [
      asl20
      bsd3
      cc-by-40
    ];
    platforms = lib.platforms.unix;
    mainProgram = "specular";
  };
}
