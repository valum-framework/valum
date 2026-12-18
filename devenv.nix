{ pkgs, inputs, config, ... }:

let
  # All build inputs come from one nixpkgs release, so that glib, libsoup
  # and friends agree on a single glib at build and run time.
  soup2Pkgs = import inputs.nixpkgs-soup2 {
    system = pkgs.stdenv.system;
    config.permittedInsecurePackages = [ "libsoup-2.74.3" ];
  };

  buildTools = with soup2Pkgs; [
    vala
    meson
    ninja
    pkg-config
    git # meson fetches the vsgi subproject via wrap-git
    glib # glib-compile-resources, gdbus-codegen
    valgrind
  ];

  libraries = with soup2Pkgs; [
    glib
    libsoup_2_4
    openssl # required by the vsgi subproject
  ];

  # Extra libraries for -D enable_examples=true (mirrors CI).
  # Note: examples/markdown targets discount 2.x (MKD_EMBED); nixpkgs ships
  # discount 3.x, so that example does not compile here.
  exampleLibraries = with soup2Pkgs; [
    fcgi
    libgee
    ctpl
    json-glib
    libmemcached
    discount
    lua5_1
    # examples/app fetches static assets with bower; this JS bower also
    # shadows any unrelated `bower` binary on PATH.
    nodePackages.bower
  ];
in
{
  packages = buildTools ++ libraries ++ exampleLibraries;

  # Most vsgi tests load server modules (libvsgi-http.so, …) via
  # VSGI_SERVER_PATH, but only its 'loader' test sets it. Point it at the
  # modules built in this checkout's build directory.
  env.VSGI_SERVER_PATH = "${config.devenv.root}/build/subprojects/vsgi/src/servers";

  scripts = {
    # Extra meson options pass through, e.g. `valum-setup -D enable_examples=true`
    valum-setup.exec = ''
      meson setup "$@" build
    '';
    valum-build.exec = ''
      [ -d build ] || valum-setup
      ninja -C build "$@"
    '';
    valum-test.exec = ''
      [ -d build ] || valum-setup
      meson test -C build --print-errorlogs "$@"
    '';
    valum-test-valgrind.exec = ''
      [ -d build ] || valum-setup
      meson test -C build --wrapper valgrind --print-errorlogs --num-processes=1 "$@"
    '';
  };

  enterShell = ''
    echo "valum dev shell: valum-setup, valum-build, valum-test, valum-test-valgrind"
  '';

  # `devenv test` (devenv 2.4 runs the enterTest task without a command, so
  # the test step is an explicit task that devenv:enterTest depends on)
  tasks."valum:test" = {
    exec = "valum-build && valum-test";
    before = [ "devenv:enterTest" ];
  };
}
