resource "proxmox_virtual_environment_container" "git_lxc" {
  node_name = "pve"
  vm_id     = 205

  # Container OS and Version
  operating_system {
    # Same template as docker-01
    template_file_id = "local:vztmpl/ubuntu-22.04-standard_22.04-1_amd64.tar.zst"
    type             = "ubuntu"
  }

  cpu {
    cores = 2
  }

  memory {
    dedicated = 2048 # Forgejo (SQLite) + Docker daemon
    swap      = 512
  }

  disk {
    datastore_id = "local-lvm"
    size         = 32 # Repositories plus local dumps before NAS sync
  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  initialization {
    hostname = "git-01"

    ip_config {
      ipv4 {
        address = "10.0.1.205/24"
        gateway = "10.0.1.1"
      }
    }

    user_account {
      keys = [var.ssh_public_key]
    }
  }

  # Nesting lets Docker run inside the LXC
  features {
    nesting = true
  }

  unprivileged = true
  started      = true
}
