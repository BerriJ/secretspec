{
  self,
  lib,
  buildPythonPackage,
  rustPlatform,
  cmake,
  llvmPackages,
  pkg-config,
  pytestCheckHook,
}:
let
  pyproject = lib.importTOML ./secretspec-py/pyproject.toml;
in
buildPythonPackage {
  pname = pyproject.project.name;
  version = pyproject.project.version;
  pyproject = true;

  src = self;

  postPatch = ''
    cd secretspec-py
  '';

  cargoRoot = "..";
  cargoDeps = rustPlatform.importCargoLock {
    lockFile = self + "/Cargo.lock";
  };

  nativeBuildInputs =
    with rustPlatform;
    [
      cargoSetupHook
      maturinBuildHook
    ]
    ++ [
      cmake
      pkg-config
      rustPlatform.bindgenHook
    ];

  buildInputs = [
    llvmPackages.libclang.lib
  ];

  dontUseCmakeConfigure = true;

  preBuild = ''
    unset AWS_LC_SYS_USE_SYSTEM
  '';

  nativeCheckInputs = [
    pytestCheckHook
  ];

  preCheck = ''
    cd tests
  '';

  # The installed wheel already contains the extension. The upstream conftest
  # rebuilds it with `maturin develop`, which is only needed for source trees.
  pytestFlags = [
    "--noconftest"
  ];

  pythonImportsCheck = [
    "secretspec"
  ];

  meta = {
    description = "Python bindings for SecretSpec";
    homepage = "https://github.com/cachix/secretspec";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ berrij ];
    platforms = lib.platforms.all;
  };
}
