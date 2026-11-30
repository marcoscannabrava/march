source ~/.config/zsh/.zshrc
source ~/.config/zsh/.aliases

# Google Cloud SDK: PATH and shell completion
if [ -f "$HOME/google-cloud-sdk/path.zsh.inc" ]; then . "$HOME/google-cloud-sdk/path.zsh.inc"; fi
if [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/google-cloud-sdk/completion.zsh.inc"; fi

. "$HOME/.local/share/../bin/env"

# pnpm
export PNPM_HOME="/home/marcos/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Android SDK
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools


# Added by Antigravity CLI installer
export PATH="/home/marcos/.local/bin:$PATH"
