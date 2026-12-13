import os
import subprocess

BASE_DIR = os.path.dirname(os.path.abspath(__file__)) # abs path to the script

TF_WORKDIR = os.path.abspath(os.path.join(BASE_DIR, "..", "terraform")) # relative path to TF project

# Run terraform apply
subprocess.run(
    ["terraform", "apply", "-auto-approve"],
    cwd=TF_WORKDIR,
    text=True,
    capture_output=False,
    check=True,
)

# Requesting public IP of the Jump Host
pub_ip = subprocess.run(
    ['terraform', 'output', '-raw', 'jump_host_ip_address'],
    cwd=TF_WORKDIR,       # current workdir
    capture_output=True,  # collect stdout/stderr instead of printing them
    text=True,            # return str instead of bytes
    check=True            # raise an error if terraform fails
)

print(pub_ip.stdout)