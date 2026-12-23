{
  sources,
  mkPackage,
  ncurses,
  libiconv,
}:

mkPackage (finalAttrs: {
  inherit (sources.vim) pname version src;
  revision = "1";
  buildSystem = "autotools";

  targetDeps = [
    ncurses
    libiconv
  ];
  runtimeDeps = [ ncurses ];

  configureFlags = [
    "--with-features=huge"
    "--with-tlib=ncurses"
    "--enable-multibyte"
    "--disable-gui"
    "--without-x"
    "--disable-nls"
    "--disable-selinux"
    "--disable-smack"
    "--with-compiledby=aalx"
    "vim_cv_toupper_broken=no"
    "vim_cv_terminfo=yes"
    "vim_cv_tty_group=world"
    "vim_cv_getcwd_broken=no"
    "vim_cv_stat_ignores_slash=no"
    "vim_cv_memmove_handles_overlap=yes"
    "vim_cv_bcopy_handles_overlap=yes"
    "vim_cv_memcpy_handles_overlap=yes"
    "vim_cv_tgetent=zero"
    "ac_cv_header_sys_xattr_h=no"
  ];

  debian.control = {
    Name = "Vim";
    Priority = "standard";
    Section = "Text_Editors";
  };

  meta = {
    description = "Vi IMproved extensible text editor";
    longDescription = ''
      Feature-rich modal text editor built with the huge feature set, syntax
      highlighting, and terminal UI support.
    '';
    homepage = "https://www.vim.org/";
  };
})
