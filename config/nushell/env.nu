$env.SSH_AUTH_SOCK = ($env.SSH_AUTH_SOCK? | default ($env.HOME | path join '.1password/agent.sock'))

$env.NPM_CONFIG_PREFIX = ($env.HOME | path join '.local/share/toolchains/npm')
$env.NPM_CONFIG_CACHE = ($env.HOME | path join '.cache/npm')
$env.NPM_CONFIG_INIT_MODULE = ($env.HOME | path join '.config/npm/npm-init.js')

$env.CODEX_HOME = ($env.HOME | path join '.local/share/codex')
$env.HISTFILE = ($env.HOME | path join '.local/state/bash_history')
$env.PYTHON_HISTORY = ($env.HOME | path join '.local/state/python_history')

$env.EDITOR = 'nvim'
$env.VISUAL = 'nvim'
