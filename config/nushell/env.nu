$env.SSH_AUTH_SOCK = ($env.SSH_AUTH_SOCK? | default ($env.HOME | path join '.1password/agent.sock'))
