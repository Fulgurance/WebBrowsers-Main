class Target < ISM::Software

    def prepare
        super

        mozconfigData = <<-CODE
        ac_add_options --host=#{systemTarget}
        ac_add_options --target=#{systemTarget}
        ac_add_options --disable-bootstrap
        ac_add_options #{option(name: "Wireless-Tools") ? "--enable-necko-wifi" : "--disable-necko-wifi"}
        ac_add_options --enable-pulseaudio
        ac_add_options --disable-alsa
        ac_add_options #{option(name: "Elf-Hack") ? "--enable-elf-hack" : "--disable-elf-hack"}
        ac_add_options --with-system-libevent
        ac_add_options --with-system-webp
        ac_add_options --with-system-libvpx
        ac_add_options --with-system-nspr
        ac_add_options --with-system-nss
        ac_add_options --with-system-icu
        ac_add_options --enable-official-branding
        ac_add_options --disable-debug-symbols
        ac_add_options --prefix=/usr
        ac_add_options --enable-application=browser
        ac_add_options --disable-crashreporter
        ac_add_options --disable-updater
        ac_add_options --disable-tests
        ac_add_options --enable-optimize
        ac_add_options --enable-system-ffi
        ac_add_options --enable-system-pixman
        ac_add_options --with-system-jpeg
        ac_add_options --with-system-png
        ac_add_options --with-system-zlib
        ac_add_options --without-wasm-sandboxed-libraries
        unset MOZ_TELEMETRY_REPORTING
        mk_add_options MOZ_OBJDIR=@TOPSRCDIR@/firefox-build-dir
        CODE
        writeFile(path: "#{buildPath}/mozconfig",data: mozconfigData)
    end
    
    def configure
        super

        runPythonCommand(   arguments:      "./mach configure",
                            path:           buildPath,
                            environment:    {   "CC" => "#{get(variable: "LLVM_DIR")}/bin/clang",
                                                "CXX" => "#{get(variable: "LLVM_DIR")}/bin/clang++",
                                                "CLANG_PATH" => "#{get(variable: "LLVM_DIR")}/bin/clang",
                                                "LIBCLANG_PATH" => "#{get(variable: "LLVM_DIR")}/lib"})
    end

    def build
        super

        runPythonCommand(   arguments:      "./mach build",
                            path:           buildPath,
                            environment:    {   "CC" => "#{get(variable: "LLVM_DIR")}/bin/clang",
                                                "CXX" => "#{get(variable: "LLVM_DIR")}/bin/clang++",
                                                "CLANG_PATH" => "#{get(variable: "LLVM_DIR")}/bin/clang",
                                                "LIBCLANG_PATH" => "#{get(variable: "LLVM_DIR")}/lib"})
    end
    
    def prepareInstallation
        super

        runPythonCommand(   arguments:      "./mach install",
                            path:           buildPath,
                            environment:    {   "DESTDIR" => "#{stagedPath}",
                                                "CC" => "#{get(variable: "LLVM_DIR")}/bin/clang",
                                                "CXX" => "#{get(variable: "LLVM_DIR")}/bin/clang++",
                                                "CLANG_PATH" => "#{get(variable: "LLVM_DIR")}/bin/clang",
                                                "LIBCLANG_PATH" => "#{get(variable: "LLVM_DIR")}/lib"})

        createDirectory(path: "#{stagedPath}usr/share/applications")

        firefoxData = <<-CODE
        [Desktop Entry]
        Encoding=UTF-8
        Name=Firefox Web Browser
        Comment=Browse the World Wide Web
        GenericName=Web Browser
        Exec=firefox %u
        Terminal=false
        Type=Application
        Icon=firefox
        Categories=GNOME;GTK;Network;WebBrowser;
        MimeType=text/xml;text/mml;text/html;application/xhtml+xml;application/vnd.mozilla.xul+xml;x-scheme-handler/http;x-scheme-handler/https;
        StartupNotify=true
        CODE
        writeFile(path: "#{stagedPath}usr/share/applications/firefox.desktop",data: firefoxData)

        createDirectory(path: "#{stagedPath}usr/share/pixmaps")

        createSymlink(   target: "/usr/lib/firefox/browser/chrome/icons/default/default128.png",
                    path:   "#{stagedPath}usr/share/pixmaps/firefox.png",
                    type:   :symbolicLinkByOverwrite)
    end

end
