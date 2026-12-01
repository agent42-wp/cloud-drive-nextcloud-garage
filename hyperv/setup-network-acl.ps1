# Chạy bằng PowerShell (Run as Administrator) trên máy host Hyper-V
$AppVM  = "app01-2324802010261"
$StorVM = "stor01-2324802010261"

# Tạo 2 Internal Virtual Switch tách vùng dịch vụ và vùng dữ liệu
New-VMSwitch -Name "vSwitch-Service" -SwitchType Internal
New-VMSwitch -Name "vSwitch-Data" -SwitchType Internal

# Gán IP Gateway và bật định tuyến nội bộ
New-NetIPAddress -IPAddress 10.10.10.1 -PrefixLength 24 -InterfaceAlias "vEthernet (vSwitch-Service)"
New-NetIPAddress -IPAddress 10.10.20.1 -PrefixLength 24 -InterfaceAlias "vEthernet (vSwitch-Data)"
Set-NetIPInterface -InterfaceAlias "vEthernet (vSwitch-Service)" -Forwarding Enabled
Set-NetIPInterface -InterfaceAlias "vEthernet (vSwitch-Data)" -Forwarding Enabled

# Tạo NetNat /16 cấp Internet ra ngoài cho cả 2 vùng
New-NetNat -Name "CloudProject-NAT" -InternalIPInterfaceAddressPrefix "10.10.0.0/16"

# Gắn card mạng VM vào đúng Switch
Connect-VMNetworkAdapter -VMName $AppVM  -SwitchName "vSwitch-Service"
Connect-VMNetworkAdapter -VMName $StorVM -SwitchName "vSwitch-Data"

# Tường lửa Lớp 1: Windows Defender Firewall + Hyper-V Extended Port ACL
Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True
Add-VMNetworkAdapterExtendedAcl -VMName $StorVM -Action Allow -Direction Inbound `
  -RemoteIPAddress "10.10.10.10/32" -LocalPort "3900" -Protocol TCP -Weight 100 -Stateful $true
Add-VMNetworkAdapterExtendedAcl -VMName $StorVM -Action Deny -Direction Inbound `
  -RemoteIPAddress "10.10.10.0/24" -Protocol TCP -Weight 10
