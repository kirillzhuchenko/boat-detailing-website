Server is provisioned with Terraform.
Server is configured with Ansible.
Script to provision and configure remote server is contained in scripts/server_config.py.
    Script runs Terraform, captures ip of the JumpHost, writes the variable to the file, which is used 
in inventory.ini. Ansible reads inventory file and configures the remote server.