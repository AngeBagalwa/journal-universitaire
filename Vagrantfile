Vagrant.configure("2") do |config|
  BOX_NAME = "bento/ubuntu-24.04"

  VMS = {
    "srv-prod" => {
      ip: "192.168.139.10",
      cpus: 2,
      memory: 2048,
      role: "prod"
    },
    "srv-backup" => {
      ip: "192.168.139.20",
      cpus: 1,
      memory: 1024,
      role: "backup"
    }
  }

  VMS.each do |vm_name, cfg|
    config.vm.define vm_name do |vm|
      vm.vm.box = BOX_NAME
      vm.vm.hostname = vm_name

      # Interface Host-only sur vmnet1 (192.168.139.0/24)
      vm.vm.network "private_network", ip: cfg[:ip]

      vm.vm.provider "vmware_desktop" do |v|
        v.cpus = cfg[:cpus]
        v.memory = cfg[:memory]
      end

      vm.vm.provision "shell", path: "scripts/init.sh"

      if cfg[:role] == "prod"
        vm.vm.provision "shell", path: "scripts/docker.sh"
        vm.vm.provision "shell", path: "scripts/nfs.sh", args: ["client"]
      elsif cfg[:role] == "backup"
        vm.vm.provision "shell", path: "scripts/nfs.sh", args: ["server"]
      end
    end
  end
end