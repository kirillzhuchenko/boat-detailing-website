Group vars currently has only dev variables, prod variables will be added later.

JumpHost IP address is saved as a terraform output variable in a file jump_host_addr.txt and passed
on to the inventory.ini via lookup command.

Roles list:
    - compose_file    - copying docker-compose directory to the remote server
    - docker          - installs docker on a remote host
    - install_curl    - installs curl to interact with the internet
    - supply_conf_env - supply nginx.conf and .env files to the remote server
    - uninstall_curl  - uninstall curl to reduce the attack surface on a remote server

ansible.cfg contains a path to the vault key.