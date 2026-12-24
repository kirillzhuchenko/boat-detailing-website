import os
import subprocess

BASE_DIR         = os.path.dirname(os.path.abspath(__file__)) # abs path to the script
TF_WORKDIR       = os.path.abspath(os.path.join(BASE_DIR, '..', 'terraform')) # relative path to TF project
ANSIBLE_WORKDIR  = os.path.abspath(os.path.join(BASE_DIR, '..', 'ansible')) # relative path to Ansible project

VENV_BIN         = os.path.abspath(os.path.join(BASE_DIR, '..', 'app', '.venv', 'bin'))
ANSIBLE_PLAYBOOK = os.path.join(VENV_BIN, 'ansible-playbook')
INVENTORY        = os.path.join(ANSIBLE_WORKDIR, 'inventory', 'dev', 'inventory_azure_rm.yaml')

# Run terraform validate
subprocess.run(
    ['terraform', 'destroy', '-auto-approve'],
    cwd=TF_WORKDIR,
    text=True,
    capture_output=False,
    check=True,
)