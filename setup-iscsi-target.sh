#!/bin/bash
# Automação de Storage iSCSI com LVM para Lab SRE
# Autor: Guilherme (ohguinascimento)

echo "--- 🐧 Configurando Linux Storage Server ---"

# 1. Instalar ferramentas necessárias
sudo apt-get update
sudo apt-get install -y targetcli-fb lvm2

# 2. Criar LVM (Simulando uma LUN)
# Assumindo que você tem um disco extra em /dev/sdb
sudo pvcreate /dev/sdb
sudo vgcreate vg_storage /dev/sdb
sudo lvcreate -L 20G -n lv_lun_cluster vg_storage

echo "[OK] LVM criado com sucesso."

# 3. Configurar TargetCLI (iSCSI)
# IQN do Target: iqn.2026-02.lab.local:storage.target01
sudo targetcli /backstores/block create name=lun_cluster dev=/dev/vg_storage/lv_lun_cluster
sudo targetcli /iscsi create iqn.2026-02.lab.local:storage.target01
sudo targetcli /iscsi/iqn.2026-02.lab.local:storage.target01/tpg1/luns create /backstores/block/lun_cluster

# 4. Liberar acesso para os nós do Cluster (ACLs)
# Substitua pelos IQNs das suas máquinas Windows
sudo targetcli /iscsi/iqn.2026-02.lab.local:storage.target01/tpg1/acls create iqn.1991-05.com.microsoft:srv-hvp01.lab.local
sudo targetcli /iscsi/iqn.2026-02.lab.local:storage.target01/tpg1/acls create iqn.1991-05.com.microsoft:srv-hvp02.lab.local

echo "[OK] iSCSI Target configurado e LUNs mapeadas!"
