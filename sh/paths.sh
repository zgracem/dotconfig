# -----------------------------------------------------------------------------
# paths
# -----------------------------------------------------------------------------

# base paths
export PATH=/usr/bin:/bin:/usr/sbin:/sbin:$PATH
export MANPATH=/usr/share/man:/usr/man:$MANPATH
export INFOPATH=/usr/share/info:$INFOPATH

# /usr/local
PATH=/usr/local/bin:/usr/local/sbin:$PATH
MANPATH=/usr/local/share/man:$MANPATH
INFOPATH=/usr/local/share/info:$INFOPATH

# /opt/homebrew
PATH=/opt/homebrew/bin:/opt/homebrew/sbin:$PATH
MANPATH=/opt/homebrew/share/man:$MANPATH
INFOPATH=/opt/homebrew/share/info:$INFOPATH

# -----------------------------------------------------------------------------
# macOS
# -----------------------------------------------------------------------------

# Homebrew
if [ -x /opt/homebrew/bin/brew ]; then
  # GNU coreutils (w/out `g` prefix)
  PATH=/opt/homebrew/opt/coreutils/libexec/gnubin:$PATH
  MANPATH=/opt/homebrew/opt/coreutils/libexec/gnuman:$MANPATH
  #INFOPATH linked to /opt/homebrew/share/info

  # GNU findutils (w/out `g` prefix)
  PATH=/opt/homebrew/opt/findutils/libexec/gnubin:$PATH
  MANPATH=/opt/homebrew/opt/findutils/share/man:$MANPATH
  INFOPATH=/opt/homebrew/opt/findutils/share/info:$PATH

  # GNU grep (w/out `g` prefix)
  PATH=/opt/homebrew/opt/grep/libexec/gnubin:$PATH
  MANPATH=/opt/homebrew/opt/grep/share/man:$MANPATH
  INFOPATH=/opt/homebrew/opt/grep/share/info:$PATH

  # GNU sed (w/out `g` prefix)
  PATH=/opt/homebrew/opt/gnu-sed/libexec/gnubin:$PATH
  MANPATH=/opt/homebrew/opt/gnu-sed/share/man:$MANPATH
  #INFOPATH linked to /opt/homebrew/share/info

  # GNU tar (w/out `g` prefix)
  PATH=/opt/homebrew/opt/gnu-tar/libexec/gnubin:$PATH
  MANPATH=/opt/homebrew/opt/gnu-tar/share/man:$MANPATH
  #INFOPATH linked to /opt/homebrew/share/info

  # llvm
  PATH=/opt/homebrew/opt/llvm/bin:$PATH
  MANPATH=/opt/homebrew/opt/llvm/share/man:$MANPATH

  # curl
  PATH=/opt/homebrew/opt/curl/bin:$PATH
  MANPATH=/opt/homebrew/opt/curl/share/man:$MANPATH

  # GNU i18n/l10n utilities
  PATH=/opt/homebrew/opt/gettext/bin:$PATH
  MANPATH=/opt/homebrew/opt/gettext/share/man:$MANPATH
  INFOPATH=/opt/homebrew/opt/gettext/share/info:$INFOPATH

  # OpenSSL
  MANPATH=/opt/homebrew/opt/openssl/share/man:$MANPATH

  # ncurses
  PATH=/opt/homebrew/opt/ncurses/bin:$PATH
  MANPATH=/opt/homebrew/opt/ncurses/share/man:$MANPATH

  # calendar
  PATH=/opt/homebrew/opt/calendar/bin:$PATH
  MANPATH=/opt/homebrew/opt/calendar/share/man:$MANPATH
  export CALENDAR_DIR=$HOME/Developer/share/calendar/src

  # m4
  PATH=/opt/homebrew/opt/m4/bin:$PATH
fi

# Xcode
if [ -x /usr/bin/xcode-select ]; then
  # HOSTNAME is undefined in POSIX but will always(?) be present on a Mac
  # shellcheck disable=SC2039
  case $HOSTNAME in
    Selene*)
      DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
      ;;
    Erato*)
      DEVELOPER_DIR="/Library/Developer/CommandLineTools"
      ;;
    Juno*)
      DEVELOPER_DIR="/Developer"
      ;;
    *)
      DEVELOPER_DIR=$(xcode-select --print-path)
      ;;
  esac

  darwin_ver=$(uname -r | cut -d. -f1)
  if [ "$darwin_ver" -ge 15 ]; then
    PATH=$PATH:$DEVELOPER_DIR/usr/bin
    MANPATH=$MANPATH:$DEVELOPER_DIR/usr/share/man
    PATH=$PATH:$DEVELOPER_DIR/Toolchains/XcodeDefault.xctoolchain/usr/bin
    MANPATH=$MANPATH:$DEVELOPER_DIR/Toolchains/XcodeDefault.xctoolchain/usr/share/man
  else
    PATH=$DEVELOPER_DIR/usr/bin:$PATH
    MANPATH=$DEVELOPER_DIR/usr/share/man:$MANPATH
  fi
  unset -v DEVELOPER_DIR darwin_ver
fi

# -----------------------------------------------------------------------------
# Linuxbrew
# -----------------------------------------------------------------------------

if [ "$PLATFORM" = "linux" ]; then
  for d in "$HOME" /home/linuxbrew; do
    if [ -x "$d/.linuxbrew/bin/brew" ]; then
      PATH=$d/.linuxbrew/bin:$d/.linuxbrew/sbin:$PATH
      MANPATH=$d/.linuxbrew/share/man:$MANPATH
      break
    fi
  done
  unset -v d
fi

# -----------------------------------------------------------------------------
# Visual Studio Code
# -----------------------------------------------------------------------------

if [ -d "/Applications/Visual Studio Code.app" ]; then
  PATH=$PATH:"/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
elif [ -d "$LOCALAPPDATA\\Programs\\Microsoft VS Code" ]; then
  PATH=$PATH:"$(cygpath -au "$LOCALAPPDATA\\Programs\\Microsoft VS Code\\bin")"
fi

# -----------------------------------------------------------------------------
# MSYS
# -----------------------------------------------------------------------------

if [ -n "$MSYSTEM_PREFIX" ]; then
  PATH=$PATH:$MSYSTEM_PREFIX/bin
fi

# ----------------------------------------------------------------------------
# npm
# ----------------------------------------------------------------------------

PATH=$XDG_DATA_HOME/npm/bin:$PATH

# -----------------------------------------------------------------------------
# ~
# -----------------------------------------------------------------------------

PATH=$XDG_BIN_HOME:$PATH
MANPATH=$XDG_DATA_HOME/man:$MANPATH
INFOPATH=$XDG_DATA_HOME/info:$INFOPATH

# -----------------------------------------------------------------------------
# rbenv
# -----------------------------------------------------------------------------

if [ -d "$RBENV_ROOT" ]; then
  if [ -d "$RBENV_ROOT/bin" ]; then
    # non-Homebrew install
    PATH=$RBENV_ROOT/bin:$PATH
  fi
  PATH=$RBENV_ROOT/shims:$PATH
  MANPATH=$RBENV_ROOT/versions/$(cat "$RBENV_ROOT/version")/share/man:$MANPATH
fi

# -----------------------------------------------------------------------------
# remove nonexistent/duplicate directories
# -----------------------------------------------------------------------------

fixpath()
( #: -- removes duplicate & nonexistent directories from colon-separated input
  #: $ PATH=$(fixpath "$PATH")

  # Enable ZSH word splitting so the IFS change below takes effect
  [ -n "$ZSH_NAME" ] && setopt SH_WORD_SPLIT

  # Set IFS to a colon so the input gets split properly.
  IFS=:

  # Check each directory: if it isn't already in the PATH, and if it exists,
  # append it to the PATH-in-progress (w/ a leading colon if necessary).
  # The unquoted `$*` is deliberate, to force word splitting at each colon.
  # shellcheck disable=SC2048
  for d in $*; do
    case ":$p:" in
      *:$d:*) false ;;
      *) [ -d "$d" ] && p="${p:+$p:}$d" ;;
    esac
  done

  # Print the new PATH.
  printf "%s" "$p"
)

PATH=$(    fixpath "$PATH")
MANPATH=$( fixpath "$MANPATH")
INFOPATH=$(fixpath "$INFOPATH")

return 0
