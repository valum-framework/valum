{ pkgs, config, ... }:

let
  buildTools = with pkgs; [
    vala
    meson
    ninja
    pkg-config
    git # meson fetches the vsgi subproject via wrap-git
    glib # glib-compile-resources, gdbus-codegen
    valgrind
  ];

  libraries = with pkgs; [
    glib
    glib-networking # TLS backend for libsoup 3 (https tests)
    libsoup_3
    openssl # required by the vsgi subproject
  ];

  # Extra libraries for -D enable_examples=true (mirrors CI).
  # Note: examples/markdown targets discount 2.x (MKD_EMBED); nixpkgs ships
  # discount 3.x, so that example does not compile here.
  exampleLibraries = with pkgs; [
    fcgi
    libgee
    ctpl
    json-glib
    libmemcached
    discount
    lua5_1
    nodejs # runs bower, see scripts.bower
  ];
in
{
  packages = buildTools ++ libraries ++ exampleLibraries;

  # Most vsgi tests load server modules (libvsgi-http.so, …) via
  # VSGI_SERVER_PATH, but only its 'loader' test sets it. Point it at the
  # modules built in this checkout's build directory.
  env.VSGI_SERVER_PATH = "${config.devenv.root}/build/subprojects/vsgi/src/servers";

  # libsoup 3 needs a GIO TLS module for https
  env.GIO_EXTRA_MODULES = "${pkgs.glib-networking}/lib/gio/modules";

  scripts = {
    # examples/app fetches static assets with bower, which nixpkgs no longer
    # ships. This also shadows any unrelated `bower` on PATH.
    bower.exec = ''
      exec npx --yes bower@1.8.14 "$@"
    '';
    # Extra meson options pass through, e.g. `valum-setup -D enable_examples=true`
    valum-setup.exec = ''
      if [ -d build ]; then
        meson setup --reconfigure "$@" build
      else
        meson setup "$@" build
      fi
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
