#!/bin/bash
set -e

# Verify Java
java --version

# Install lazygit
LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')
curl -Lo /tmp/lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
sudo tar xf /tmp/lazygit.tar.gz -C /usr/local/bin lazygit
rm /tmp/lazygit.tar.gz

# Install zoxide
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh

# Enable bash-completion
if ! grep -q "bash_completion" ~/.bashrc; then
    echo 'if [ -f /etc/bash_completion ]; then' >> ~/.bashrc
    echo '    . /etc/bash_completion' >> ~/.bashrc
    echo 'fi' >> ~/.bashrc
fi

# Add lazygit alias
echo 'alias lg="lazygit"' >> ~/.bashrc

# Add some custom aliases
echo 'alias l="ls -laF"' >> ~/.bashrc
echo 'alias grep="grep --color=auto"' >> ~/.bashrc
echo 'alias ..="cd .."' >> ~/.bashrc
echo 'alias ...="cd ../.."' >> ~/.bashrc


# Install custom Java bash completion
mkdir -p ~/.local/share/bash-completion/completions
cat > ~/.local/share/bash-completion/completions/java << 'EOF'
_java_completions() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    if [[ "$cur" == -* ]]; then
        return
    fi
    local files
    files=$(compgen -f -X '!*.java' -- "$cur")
    local dirs
    dirs=$(compgen -d -- "$cur")
    COMPREPLY=()
    while IFS= read -r f; do
        [[ -n "$f" ]] && COMPREPLY+=("$f")
    done <<< "$files"
    while IFS= read -r d; do
        [[ -n "$d" ]] && COMPREPLY+=("$d/")
    done <<< "$dirs"
    # Prevent trailing space after directory completions
    if [[ ${#COMPREPLY[@]} -eq 1 && "${COMPREPLY[0]}" == */ ]]; then
        compopt -o nospace
    fi
}
complete -F _java_completions java
EOF

# Starship fallback (in case the feature fails)
if ! command -v starship &> /dev/null; then
    curl -sS https://starship.rs/install.sh | sh -s -- -y
fi
echo 'eval "$(starship init bash)"' >> ~/.bashrc
# Add zoxide init to bashrc
echo 'eval "$(zoxide init bash)"' >> ~/.bashrc
