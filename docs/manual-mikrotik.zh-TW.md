# MikroTik 手冊

[English](manual-mikrotik.md) | [繁體中文](manual-mikrotik.zh-TW.md)

測試環境為 MikroTik hEX（E50UG）與 RouterOS 7.16.1。

1. 重置路由器。拔掉電源，按住 **Reset** 再插上電源，USR 指示燈閃爍 5 次後放開。

2. 電腦接上第 2 埠，維持 DHCP。

3. 在本專案根目錄上傳設定檔。密碼印在路由器底部的貼紙上。

   ```bash
   scp -O configs/mikrotik/setup.rsc admin@192.168.88.1:setup.rsc
   ```

4. 套用設定。路由器會重新啟動，密碼會變成空白。

   ```bash
   ssh admin@192.168.88.1 '/system reset-configuration no-defaults=yes skip-backup=yes run-after-reset=setup.rsc'
   ```

5. 重新插上網路線，確認新的位址：

   ```bash
   ping 192.168.0.1
   ```
