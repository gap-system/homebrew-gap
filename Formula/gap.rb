class Gap < Formula
  desc "System for computational discrete algebra"
  # homepage "https://www.gap-system.org/" - too slow for test-bot
  homepage "https://github.com/gap-system/gap"
  url "https://github.com/gap-system/gap/releases/download/v4.16.1/gap-4.16.1.tar.gz"
  sha256 "df7d116f03c426dac24bf7c76ea11416b29c5a48eac12f97811d80ec215f7f69"
  license "GPL-2.0-or-later"
  revision 1

  # Packages which GAP refuses to load unless they were compiled correctly
  COMPILED_PACKAGES = %w[
    ace anupq caratinterface cddinterface cohomolo crypting curlinterface cvec
    datastructures deepthought digraphs ferret float fplsa io json kbmag
    normalizinterface nq profiling semigroups simpcomp zeromqinterface
  ].freeze

  # for some of the packages, e.g. simpcomp
  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  # most dependencies are for for packages; only gmp and readline are for GAP itself
  depends_on "cddlib"     # CddInterface
  depends_on "curl"       # curlInterface
  depends_on "flint"      # a 2nd order dep.
  depends_on "fplll"      # float
  depends_on "gmp"        # for GAP itself, but also anupq, nq, ...
  depends_on "libmpc"     # float
  depends_on "mpfi"       # float
  depends_on "mpfr"       # float, normalizinterface
  depends_on "nauty"      # normalizinterface
  depends_on "ncurses"    # browse
  depends_on "pari"       # alnuth
  # GAP cannot be built against the native macOS version of readline
  # it requires either GNU readline, or no readline at all; but
  # the latter leads to an inferior user experience.
  # So we depend on GNU readline here.
  depends_on "readline"   # for GAP itself
  depends_on "singular"   # many packages
  depends_on "zeromq"     # ZeroMQInterface

  on_linux do
    depends_on "zlib-ng-compat" # a 2nd order dep.
  end

  patch :DATA

  def install
    system "./configure", *std_configure_args
    system "make", "install"

    # xgap needs a GAP executable inside the GAP root, which `make install`
    # does not provide.
    rm_r "pkg/xgap"

    ohai "Building included packages. Please be patient, it may take a while"

    (lib/"gap").install "pkg"

    cd lib/"gap/pkg" do
      shipped_files = Dir.glob("**/*", File::FNM_DOTMATCH)

      # Without this, NormalizInterface prefers a normaliz from another tap, if
      # one happens to be installed, over the copy it just built; the result
      # may not load. The rpath is needed on Linux.
      normaliz = Pathname.pwd/"normalizinterface/NormalizInstallDir"
      normaliz_args = "--with-normaliz=#{normaliz} LDFLAGS=-Wl,-rpath,#{normaliz}/lib"

      system buildpath/"bin/BuildPackages.sh", "--with-gaproot=#{lib}/gap",
             "--add-package-config-NormalizInterface", normaliz_args

      # The script succeeds even if some packages fail to build.
      failed = File.readlines("log/fail.log", chomp: true) & Dir["*"]
      opoo "Failed to build these GAP packages: #{failed.join(", ")}" if failed.any?

      # Remove build leftovers, but no files which are part of a package.
      rm_r "log"
      rm_r Dir["normalizinterface/normaliz-*/"]
      leftovers = Dir.glob("**/{Makefile,config.status,libtool,*.err,*.lo,*.log,*.o,*.out}", File::FNM_DOTMATCH)
      rm((leftovers - shipped_files).select { |f| File.file?(f) })
    end
  end

  test do
    (testpath/"compiled.g").write <<~EOS
      names := #{COMPILED_PACKAGES.to_json};
      failed := Filtered(names, name -> LoadPackage(name, false) <> true);
      if failed <> [] then
        Print("Failed to load: ", failed, "\\n");
      fi;
      QuitGap(failed = []);
    EOS

    (testpath/"testinstallalnuth.g").write <<~EOS
      LoadPackage("alnuth");
      x := Indeterminate(Rationals, "x");
      dirs := DirectoriesPackageLibrary( "alnuth", "tst" );
      tests := ["ALNUTH.tst", "userprefs.tst",];
      tests := List(tests, f -> Filename(dirs,f));
      TestDirectory(tests, rec(exitGAP := true));
    EOS
    ENV["LC_CTYPE"] = "en_GB.UTF-8"
    system bin/"gap", "-r", "-A", "testinstallalnuth.g"
    system bin/"gap", "-r", "-A", "compiled.g"
  end
end

__END__
diff --git a/bin/BuildPackages.sh b/bin/BuildPackages.sh
index 8a9f641eb..4b00fce79 100755
--- a/bin/BuildPackages.sh
+++ b/bin/BuildPackages.sh
@@ -96,6 +96,7 @@ then
   IFS=$'\n' PACKAGES=($(find . -maxdepth 2 -type f -name PackageInfo.g | sort -f))
   IFS=$old_IFS
   PACKAGES=( "${PACKAGES[@]%/PackageInfo.g}" )
+  PACKAGES=( "${PACKAGES[@]%./browse}" ) # remove Browse from the list
 fi

 notice "Using GAP root $GAPROOT"
