import json
import os
import subprocess

BASE_DIR         = os.path.dirname(os.path.abspath(__file__)) # abs path to the script
TF_WORKDIR       = os.path.abspath(os.path.join(BASE_DIR, "..", "terraform")) # relative path to TF project
ANSIBLE_WORKDIR  = os.path.abspath(os.path.join(BASE_DIR, "..", "ansible")) # relative path to Ansible project

VENV_BIN         = os.path.abspath(os.path.join(BASE_DIR, "..", "app", ".venv", "bin"))
ANSIBLE_PLAYBOOK = os.path.join(VENV_BIN, "ansible-playbook")
INVENTORY        = os.path.join(ANSIBLE_WORKDIR, 'inventory', 'dev', 'inventory_azure_rm.yaml')

# Run terraform validate
subprocess.run(
    ['terraform', 'validate'],
    cwd=TF_WORKDIR,
    text=True,
    capture_output=False,
    check=True,
)

# Run terraform apply
subprocess.run(
    ['terraform', 'apply', '--auto-approve'],
    cwd=TF_WORKDIR,
    text=True,
    capture_output=False,
    check=True,
)

# Requesting public IP of the Jump Host
jh_pub_ip = subprocess.run(
    ['terraform', 'output', '-raw', 'jump_host_ip_address'],
    cwd=TF_WORKDIR,       # current workdir
    capture_output=True,  # collect stdout/stderr instead of printing them
    text=True,            # return str instead of bytes
    check=True,           # raise an error if terraform fails
)

# Write JumpHost public ip address to jump_host_addr.txt file
with open(f'{ANSIBLE_WORKDIR}/inventory/dev/jump_host_addr.txt', 'w') as f:
    print(jh_pub_ip.stdout, file=f)

# Clear known hosts
inv = subprocess.run(
    [os.path.join(VENV_BIN, "ansible-inventory"), "-i", INVENTORY, "--list"],
    cwd=ANSIBLE_WORKDIR,
    capture_output=True,
    text=True,
    check=True,
)

hostvars = json.loads(inv.stdout)["_meta"]["hostvars"]

for vars_ in hostvars.values():
    ip = vars_.get("ansible_host")
    if isinstance(ip, dict):
        ip = ip.get("__ansible_unsafe")
    if isinstance(ip, str) and ip:
        subprocess.run(["ssh-keygen", "-R", ip], check=False, capture_output=True)

# Run Ansible playbook
subprocess.run(
    [ANSIBLE_PLAYBOOK, '-i', INVENTORY, 'playbook.yml'],
    cwd=ANSIBLE_WORKDIR,
    check=True,
)