# Sourced before the interactive guard in .bashrc and via BASH_ENV for
# non-interactive shells. Clears VS Code IPC variables that provide escape
# vectors back to the host even after remoteEnv sets them empty.
unset VSCODE_IPC_HOOK_CLI VSCODE_GIT_IPC_HANDLE GIT_ASKPASS REMOTE_CONTAINERS_IPC BROWSER SSH_AUTH_SOCK
export GIT_SSH_COMMAND=false
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0=credential.helper
export GIT_CONFIG_VALUE_0=
