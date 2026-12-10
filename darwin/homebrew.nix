# darwin/homebrew.nix
# macOS-only. Linux equivalents of these casks live in ../home/linux.nix
# (nixpkgs) and ../home/appimages where a Linux build exists.
{ lib, username, hostname, profile, ... }:

{
  homebrew = {
    enable = true;
    onActivation.cleanup = "zap";   # intentional: anything not declared here gets removed
    user = username;

    taps = [ ];

    # Formulas (command-line applications)
    brews = [
      "brew-gem"
    ] ++ lib.optionals (profile == "full") [
      "dart-sdk"
    ];

    # Casks (GUI Applications, Fonts, etc.)
    casks = [
      # Browsers
      "google-chrome"
      "firefox"
      "helium-browser"

      # Communication
      "discord"
      "signal"
      "slack"

      # Development & Terminals
      # "balenaetcher"
      "ghostty"
      # "iterm2"
      # "lapce"
      "visual-studio-code"
      # "wezterm"
      "zed"
      "coderunner"

      # Productivity
      # "audacity"
      "logseq"
      "obsidian"
      "vlc"
      "rectangle"
      "alfred"
      "appcleaner"
      "betterdisplay"
      "dropbox"
      "google-drive"
      "openlogi"
      "microsoft-office-businesspro"
      "adobe-acrobat-reader"
      "wordcraft"
      "gridcraft"
      "deckcraft"
      "pdfcraft"
      "filmcraft"
      "photocraft"
      "soundcraft"
      "vectorcraft"
      "designcraft"
      # "standard-notes"
      # "todoist"

      # AI
      "google-gemini"
      "claude"
      "claude-code"
      "perplexity"

      # Security
      "1password"
      "1password-cli"

      #System Tools
      "daisydisk"
      # "carbon-copy-cloner"
      "vorssaint"
      # Proton Suite
      # "proton-drive"
      # "proton-mail"
      # "proton-mail-bridge"
      # "proton-pass"
      # "protonvpn"
      
      # Fonts
      "font-fira-code"
      "font-fira-code-nerd-font"
      "font-hack"
      "font-hack-nerd-font"
    ]
    # Heavy / redundant apps: skipped on the lean (16GB / 512GB) laptop profile
    ++ lib.optionals (profile == "full") [
      # Browsers
      "google-chrome@dev"
      "librewolf"
      "firefox@developer-edition"
      "brave-browser"
      "microsoft-edge"
      "ungoogled-chromium"
      # Communication
      "keybase"
      "element"
      "jami"
      "jitsi-meet"
      "session"
      "signal@beta"
      "telegram"
      "twist"
      # Local models, VMs, containers
      "lm-studio"
      "ollama-app"
      "podman-desktop"
      "utm"
      # Media production
      "screenflow"
      "audacity@3"
      "obs"
      "libreoffice"
      # AI (extra)
      "grok-build-app"
      "grok-build"
      "grok-bot"
    ]
    # Gaming: Hermes only
    ++ lib.optionals (hostname == "Hermes") [
      "steam"
      "battle-net"
    ];
  };
}
