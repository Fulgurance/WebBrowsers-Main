class Target < ISM::Software

    def configure
        super

        runConfigureCommand(arguments:  "--prefix=/usr  \
                                    --mandir=/usr/share/man",
                        path:       buildPath)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
