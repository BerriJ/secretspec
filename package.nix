{
  self,
  lib,
  pyproject,
  buildPythonPackage,
  rustPlatform,
  cmake,
  llvmPackages,
  pkg-config,
}:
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

  nativeBuildInputs = with rustPlatform; [
    cargoSetupHook
    maturinBuildHook
  ] ++ [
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

  # The upstream pytest setup rebuilds the extension with `maturin develop`,
  # which requires a virtualenv and duplicates the wheel build performed above.
  doCheck = false;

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
