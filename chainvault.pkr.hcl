variable "ssh_password" {
  type    = string
  default = "chainvault"
}

variable "output_directory" {
  type    = string
  default = "build-chainvault-basic"
}


source "qemu" "chainvault-basic" {
  iso_url          = "https://cdimage.debian.org/cdimage/archive/13.7.0/amd64/iso-cd/debian-13.7.0-amd64-netinst.iso"
  iso_checksum     = "a7ef94ac2fb9a7fec454552abd629b7cc9d5155c886165a45649f5ce6167e355"
  output_directory = "${var.output_directory}"
  shutdown_command = "echo '${var.ssh_password}'  | sudo -S /sbin/shutdown -hP now"
  disk_size        = "20G"
  format           = "qcow2"
  cpus             = "2"
  memory           = "2048"
  accelerator      = "kvm"
  qemuargs         = [["-cpu","host"]]
  http_directory   = "http"
  http_port_min    = "9000"
  http_port_max    = "9010"
  ssh_username     = "chainvault"
  ssh_password     = "${var.ssh_password}"
  ssh_timeout      = "20m"
  host_port_min    = "2000"
  host_port_max    = "2010"
vm_name          = "chainvault_basic.qcow2"
  net_device       = "virtio-net"
  disk_interface   = "virtio"
  boot_wait        = "15s"
  headless         = "true"
  boot_command = [
    "<down><tab>",
    "preseed/url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/chainvault-preseed.cfg ",
    "language=en locale=en_US.UTF-8 ",
    "country=DE keymap=de ",
    "hostname=debian domain=example.com ",
    "net.ifnames=0 ",
  "<enter><wait>"]
}

build {
  sources = ["source.qemu.chainvault-basic"]
  
  provisioner "file" {
    source = "provision/gen_data.py"
    destination = "/tmp/gen_data.py"
  }
  provisioner "file" {
    source = "provision/load_postgres.sql"
    destination = "/tmp/load_postgres.sql"
  }
  provisioner "file" {
    source = "provision/load_mongodb.sh"
    destination = "/tmp/load_mongodb.sh"
  }
  provisioner "file" {
    source = "provision/load_redis.py"
    destination = "/tmp/load_redis.py"
  }
   provisioner "shell" {
    environment_vars = ["DEBIAN_FRONTEND=noninteractive"]
    execute_command = "echo 'chainvault' | sudo -S env {{ .Vars }} {{ .Path }}"
    scripts = [
        "provision/gen_lab_env.sh",
        "provision/install_redis.sh",
        "provision/install_postgres.sh",
        "provision/provision-nfs.sh",
        "provision/provision-backup.sh",
        "provision/install_mongodb.sh",
        "provision/provision-ssh-user.sh",
        "provision/provision-storage.sh",
        "provision/loader.sh",
        "provision/write_redis_flag.sh",
        "provision/run_backup.sh",
        "provision/write_postgres_flag.sh",
        "provision/write_flags.sh",
        "provision/protect_databases.sh",
        "provision/protect_mongodb.sh"
    ]
  }
  provisioner "file" {
    direction = "download"
    source = "/tmp/flags.txt"
    destination = "${var.output_directory}/"
  }
}
