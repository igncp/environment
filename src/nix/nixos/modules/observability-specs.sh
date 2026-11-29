#!/usr/bin/env bash
set -u

out_dir="${NODE_EXPORTER_TEXTFILE_DIR:-/var/lib/node_exporter/textfile_collector}"
out_file="$out_dir/specs.prom"
tmp_file="$out_dir/specs.prom.$$"

mkdir -p "$out_dir"
trap 'rm -f "$tmp_file"' EXIT
: >"$tmp_file"

esc() {
	printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' | tr '\n' ' '
}

append() {
	printf '%s\n' "$1" >>"$tmp_file"
}

{
	echo '# HELP machine_info 靜態機器與核心資訊。'
	echo '# TYPE machine_info gauge'
	echo '# HELP cpu_info 靜態 CPU 資訊。'
	echo '# TYPE cpu_info gauge'
	echo '# HELP memory_total_bytes 實體記憶體總量（位元組）。'
	echo '# TYPE memory_total_bytes gauge'
	echo '# HELP swap_total_bytes 置換空間總量（位元組）。'
	echo '# TYPE swap_total_bytes gauge'
	echo '# HELP hardware_info DMI/BIOS/主機板資訊。'
	echo '# TYPE hardware_info gauge'
	echo '# HELP system_specs_info 整合的高階系統規格。'
	echo '# TYPE system_specs_info gauge'
	echo '# HELP dimm_info 記憶體模組資訊。'
	echo '# TYPE dimm_info gauge'
	echo '# HELP block_device_info 區塊裝置資訊。'
	echo '# TYPE block_device_info gauge'
	echo '# HELP network_interface_info 網路介面資訊。'
	echo '# TYPE network_interface_info gauge'
	echo '# HELP pci_device_info PCI 裝置資訊。'
	echo '# TYPE pci_device_info gauge'
	echo '# HELP gpu_info GPU 資訊。'
	echo '# TYPE gpu_info gauge'
	echo '# HELP usb_device_info USB 裝置資訊。'
	echo '# TYPE usb_device_info gauge'
	echo '# HELP input_device_info 輸入裝置資訊。'
	echo '# TYPE input_device_info gauge'
	echo '# HELP power_supply_info 電源供應與電池資訊。'
	echo '# TYPE power_supply_info gauge'
	echo '# HELP cpu_core_info 各核心的 CPU 拓撲。'
	echo '# TYPE cpu_core_info gauge'
} >>"$tmp_file"

kernel_release=$(uname -r 2>/dev/null || true)
kernel_version=$(uname -v 2>/dev/null || true)
kernel_arch=$(uname -m 2>/dev/null || true)
kernel_name=$(uname -s 2>/dev/null || true)

os_id=""
os_name=""
os_pretty=""
os_version=""
if [ -r /etc/os-release ]; then
	# shellcheck disable=SC1091
	. /etc/os-release
	os_id=${ID:-}
	os_name=${NAME:-}
	os_pretty=${PRETTY_NAME:-}
	os_version=${VERSION_ID:-}
fi

printf 'machine_info{kernel="%s",kernel_version="%s",kernel_arch="%s",kernel_name="%s",os_id="%s",os_name="%s",os_pretty="%s",os_version="%s"} 1\n' \
	"$(esc "$kernel_release")" \
	"$(esc "$kernel_version")" \
	"$(esc "$kernel_arch")" \
	"$(esc "$kernel_name")" \
	"$(esc "$os_id")" \
	"$(esc "$os_name")" \
	"$(esc "$os_pretty")" \
	"$(esc "$os_version")" >>"$tmp_file"

cpu_vendor=""
cpu_model=""
cpu_arch=""
cpu_cores=""
cpu_threads=""
cpu_sockets=""
cpu_mhz=""
if command -v lscpu >/dev/null 2>&1; then
	lscpu_out=$(lscpu 2>/dev/null || true)
	cpu_vendor=$(printf '%s\n' "$lscpu_out" | gawk -F: '/^Vendor ID:/{sub(/^[ \t]+/,"",$2); print $2; exit}')
	cpu_model=$(printf '%s\n' "$lscpu_out" | gawk -F: '/^Model name:/{sub(/^[ \t]+/,"",$2); print $2; exit}')
	cpu_arch=$(printf '%s\n' "$lscpu_out" | gawk -F: '/^Architecture:/{sub(/^[ \t]+/,"",$2); print $2; exit}')
	cpu_threads=$(printf '%s\n' "$lscpu_out" | gawk -F: '/^CPU\(s\):/{sub(/^[ \t]+/,"",$2); print $2; exit}')
	cpu_sockets=$(printf '%s\n' "$lscpu_out" | gawk -F: '/^Socket\(s\):/{sub(/^[ \t]+/,"",$2); print $2; exit}')
	cores_per_socket=$(printf '%s\n' "$lscpu_out" | gawk -F: '/^Core\(s\) per socket:/{sub(/^[ \t]+/,"",$2); print $2; exit}')
	cpu_mhz=$(printf '%s\n' "$lscpu_out" | gawk -F: '/^CPU max MHz:/{sub(/^[ \t]+/,"",$2); print $2; exit}')
	if [ -n "${cpu_sockets:-}" ] && [ -n "${cores_per_socket:-}" ]; then
		cpu_cores=$((cpu_sockets * cores_per_socket))
	fi
fi

printf 'cpu_info{vendor="%s",model="%s",arch="%s",cores="%s",threads="%s",sockets="%s",max_mhz="%s"} 1\n' \
	"$(esc "$cpu_vendor")" \
	"$(esc "$cpu_model")" \
	"$(esc "$cpu_arch")" \
	"$(esc "$cpu_cores")" \
	"$(esc "$cpu_threads")" \
	"$(esc "$cpu_sockets")" \
	"$(esc "$cpu_mhz")" >>"$tmp_file"

if command -v lscpu >/dev/null 2>&1; then
	lscpu -p=CPU,CORE,SOCKET,NODE 2>/dev/null | grep -v '^#' | while IFS=, read -r cpu core socket node; do
		[ -n "${cpu:-}" ] || continue
		printf 'cpu_core_info{cpu="%s",core="%s",socket="%s",numa_node="%s"} 1\n' \
			"$(esc "$cpu")" "$(esc "${core:-}")" "$(esc "${socket:-}")" "$(esc "${node:-}")"
	done >>"$tmp_file"
fi

mem_total_kb=$(gawk '/^MemTotal:/{print $2}' /proc/meminfo 2>/dev/null || true)
swap_total_kb=$(gawk '/^SwapTotal:/{print $2}' /proc/meminfo 2>/dev/null || true)
mem_total_bytes=$((${mem_total_kb:-0} * 1024))
swap_total_bytes=$((${swap_total_kb:-0} * 1024))
printf 'memory_total_bytes %s\n' "$mem_total_bytes" >>"$tmp_file"
printf 'swap_total_bytes %s\n' "$swap_total_bytes" >>"$tmp_file"

system_vendor=""
product_name=""
product_version=""
product_serial=""
product_uuid=""
board_vendor=""
board_name=""
board_version=""
board_serial=""
bios_vendor=""
bios_version=""
bios_date=""
chassis_vendor=""
chassis_type=""
chassis_serial=""

if command -v dmidecode >/dev/null 2>&1; then
	dmi_get() { dmidecode -s "$1" 2>/dev/null || true; }
	system_vendor=$(dmi_get system-manufacturer)
	product_name=$(dmi_get system-product-name)
	product_version=$(dmi_get system-version)
	product_serial=$(dmi_get system-serial-number)
	product_uuid=$(dmi_get system-uuid)
	board_vendor=$(dmi_get baseboard-manufacturer)
	board_name=$(dmi_get baseboard-product-name)
	board_version=$(dmi_get baseboard-version)
	board_serial=$(dmi_get baseboard-serial-number)
	bios_vendor=$(dmi_get bios-vendor)
	bios_version=$(dmi_get bios-version)
	bios_date=$(dmi_get bios-release-date)
	chassis_vendor=$(dmi_get chassis-manufacturer)
	chassis_type=$(dmi_get chassis-type)
	chassis_serial=$(dmi_get chassis-serial-number)

	printf 'hardware_info{system_vendor="%s",product_name="%s",product_version="%s",product_serial="%s",product_uuid="%s",board_vendor="%s",board_name="%s",board_version="%s",board_serial="%s",bios_vendor="%s",bios_version="%s",bios_date="%s",chassis_vendor="%s",chassis_type="%s",chassis_serial="%s"} 1\n' \
		"$(esc "$system_vendor")" \
		"$(esc "$product_name")" \
		"$(esc "$product_version")" \
		"$(esc "$product_serial")" \
		"$(esc "$product_uuid")" \
		"$(esc "$board_vendor")" \
		"$(esc "$board_name")" \
		"$(esc "$board_version")" \
		"$(esc "$board_serial")" \
		"$(esc "$bios_vendor")" \
		"$(esc "$bios_version")" \
		"$(esc "$bios_date")" \
		"$(esc "$chassis_vendor")" \
		"$(esc "$chassis_type")" \
		"$(esc "$chassis_serial")" >>"$tmp_file"

	dmidecode -t memory 2>/dev/null | gawk '
    function trim(v) { gsub(/^[ \t]+/, "", v); gsub(/[ \t]+$/, "", v); return v }
    function esc(v) { gsub(/\\/, "\\\\", v); gsub(/"/, "\\\"", v); return v }
    function reset() {
      size = ""; locator = ""; bank = ""; type = ""; speed = "";
      csize = ""; manufacturer = ""; part = ""; serial = ""
    }
    function emit() {
      if (size ~ /[0-9]/ && size !~ /No Module/ && size !~ /Unknown/) {
        printf "dimm_info{locator=\"%s\",bank=\"%s\",type=\"%s\",size=\"%s\",speed=\"%s\",configured_speed=\"%s\",manufacturer=\"%s\",part_number=\"%s\",serial=\"%s\"} 1\n",
          esc(locator), esc(bank), esc(type), esc(size), esc(speed), esc(csize),
          esc(manufacturer), esc(part), esc(serial)
      }
    }
    /^Memory Device/ { if (active) emit(); reset(); active = 1; next }
    active && /^[ \t]*Size:/ { size = trim(substr($0, index($0, ":") + 1)) }
    active && /^[ \t]*Locator:/ { locator = trim(substr($0, index($0, ":") + 1)) }
    active && /^[ \t]*Bank Locator:/ { bank = trim(substr($0, index($0, ":") + 1)) }
    active && /^[ \t]*Type:/ { type = trim(substr($0, index($0, ":") + 1)) }
    active && /^[ \t]*Speed:/ { speed = trim(substr($0, index($0, ":") + 1)) }
    active && /^[ \t]*Configured Memory Speed:/ { csize = trim(substr($0, index($0, ":") + 1)) }
    active && /^[ \t]*Manufacturer:/ { manufacturer = trim(substr($0, index($0, ":") + 1)) }
    active && /^[ \t]*Part Number:/ { part = trim(substr($0, index($0, ":") + 1)) }
    active && /^[ \t]*Serial Number:/ { serial = trim(substr($0, index($0, ":") + 1)) }
    /^$/ { if (active) { emit(); active = 0 } }
    END { if (active) emit() }
  ' >>"$tmp_file"
fi

printf 'system_specs_info{kernel="%s",kernel_version="%s",kernel_arch="%s",kernel_name="%s",os_id="%s",os_name="%s",os_pretty="%s",os_version="%s",cpu_vendor="%s",cpu_model="%s",cpu_arch="%s",cpu_cores="%s",cpu_threads="%s",cpu_sockets="%s",cpu_max_mhz="%s",memory_total_bytes="%s",swap_total_bytes="%s",system_vendor="%s",product_name="%s",product_version="%s",product_serial="%s",product_uuid="%s",board_vendor="%s",board_name="%s",board_version="%s",board_serial="%s",bios_vendor="%s",bios_version="%s",bios_date="%s",chassis_vendor="%s",chassis_type="%s",chassis_serial="%s"} 1\n' \
	"$(esc "$kernel_release")" \
	"$(esc "$kernel_version")" \
	"$(esc "$kernel_arch")" \
	"$(esc "$kernel_name")" \
	"$(esc "$os_id")" \
	"$(esc "$os_name")" \
	"$(esc "$os_pretty")" \
	"$(esc "$os_version")" \
	"$(esc "$cpu_vendor")" \
	"$(esc "$cpu_model")" \
	"$(esc "$cpu_arch")" \
	"$(esc "$cpu_cores")" \
	"$(esc "$cpu_threads")" \
	"$(esc "$cpu_sockets")" \
	"$(esc "$cpu_mhz")" \
	"$(esc "$mem_total_bytes")" \
	"$(esc "$swap_total_bytes")" \
	"$(esc "$system_vendor")" \
	"$(esc "$product_name")" \
	"$(esc "$product_version")" \
	"$(esc "$product_serial")" \
	"$(esc "$product_uuid")" \
	"$(esc "$board_vendor")" \
	"$(esc "$board_name")" \
	"$(esc "$board_version")" \
	"$(esc "$board_serial")" \
	"$(esc "$bios_vendor")" \
	"$(esc "$bios_version")" \
	"$(esc "$bios_date")" \
	"$(esc "$chassis_vendor")" \
	"$(esc "$chassis_type")" \
	"$(esc "$chassis_serial")" >>"$tmp_file"

if command -v lsblk >/dev/null 2>&1; then
	lsblk -P -b -o NAME,TYPE,SIZE,MODEL,SERIAL,ROTA,TRAN 2>/dev/null |
		sed -n 's/^NAME="\([^"]*\)" TYPE="\([^"]*\)" SIZE="\([^"]*\)" MODEL="\([^"]*\)" SERIAL="\([^"]*\)" ROTA="\([^"]*\)" TRAN="\([^"]*\)"$/\1|\2|\3|\4|\5|\6|\7/p' |
		while IFS='|' read -r name type size model serial rota tran; do
			printf 'block_device_info{name="%s",type="%s",size_bytes="%s",model="%s",serial="%s",rotational="%s",transport="%s"} 1\n' \
				"$(esc "$name")" "$(esc "$type")" "$(esc "$size")" "$(esc "$model")" \
				"$(esc "$serial")" "$(esc "$rota")" "$(esc "$tran")"
		done >>"$tmp_file"
fi

for iface_path in /sys/class/net/*; do
	[ -e "$iface_path" ] || continue
	iface=${iface_path##*/}
	[ "$iface" = "lo" ] && continue

	mac=$(cat "$iface_path/address" 2>/dev/null || true)
	state=$(cat "$iface_path/operstate" 2>/dev/null || true)
	mtu=$(cat "$iface_path/mtu" 2>/dev/null || true)
	speed=$(cat "$iface_path/speed" 2>/dev/null || true)
	driver=""
	if [ -e "$iface_path/device/driver" ]; then
		driver=$(basename "$(readlink -f "$iface_path/device/driver" 2>/dev/null)" 2>/dev/null || true)
	fi
	ipv4=""
	ipv6=""
	if command -v ip >/dev/null 2>&1; then
		ipv4=$(ip -o -4 addr show dev "$iface" 2>/dev/null | gawk '{print $4}' | paste -sd, -)
		ipv6=$(ip -o -6 addr show dev "$iface" scope global 2>/dev/null | gawk '{print $4}' | paste -sd, -)
	fi

	printf 'network_interface_info{interface="%s",mac="%s",state="%s",mtu="%s",speed_mbps="%s",driver="%s",ipv4="%s",ipv6="%s"} 1\n' \
		"$(esc "$iface")" "$(esc "$mac")" "$(esc "$state")" "$(esc "$mtu")" \
		"$(esc "$speed")" "$(esc "$driver")" "$(esc "$ipv4")" "$(esc "$ipv6")" >>"$tmp_file"
done

if command -v lspci >/dev/null 2>&1; then
	while IFS= read -r line; do
		[ -n "$line" ] || continue
		addr=${line%% *}
		desc=${line#* }
		printf 'pci_device_info{address="%s",description="%s"} 1\n' "$(esc "$addr")" "$(esc "$desc")" >>"$tmp_file"
		case "$line" in
		*"VGA compatible controller"* | *"3D controller"* | *"Display controller"*)
			printf 'gpu_info{address="%s",description="%s"} 1\n' "$(esc "$addr")" "$(esc "$desc")" >>"$tmp_file"
			;;
		esac
	done < <(lspci -D -nn 2>/dev/null)
fi

for usb in /sys/bus/usb/devices/*; do
	[ -f "$usb/idVendor" ] || continue
	vendor_id=$(cat "$usb/idVendor" 2>/dev/null || true)
	product_id=$(cat "$usb/idProduct" 2>/dev/null || true)
	bus=$(cat "$usb/busnum" 2>/dev/null || true)
	dev=$(cat "$usb/devnum" 2>/dev/null || true)
	manufacturer=$(cat "$usb/manufacturer" 2>/dev/null || true)
	product=$(cat "$usb/product" 2>/dev/null || true)
	serial=$(cat "$usb/serial" 2>/dev/null || true)
	printf 'usb_device_info{vendor_id="%s",product_id="%s",bus="%s",device="%s",manufacturer="%s",product="%s",serial="%s"} 1\n' \
		"$(esc "$vendor_id")" "$(esc "$product_id")" "$(esc "$bus")" "$(esc "$dev")" \
		"$(esc "$manufacturer")" "$(esc "$product")" "$(esc "$serial")" >>"$tmp_file"
done

if [ -r /proc/bus/input/devices ]; then
	gawk '
    BEGIN { RS = ""; FS = "\n" }
    function esc(v) { gsub(/\\/, "\\\\", v); gsub(/"/, "\\\"", v); return v }
    {
      name = ""; phys = ""; uniq = ""; handlers = ""
      for (i = 1; i <= NF; i++) {
        line = $i
        if (line ~ /^N: Name=/) {
          name = line
          sub(/^N: Name="/, "", name)
          sub(/"$/, "", name)
        } else if (line ~ /^P: Phys=/) {
          phys = line
          sub(/^P: Phys=/, "", phys)
        } else if (line ~ /^U: Uniq=/) {
          uniq = line
          sub(/^U: Uniq=/, "", uniq)
        } else if (line ~ /^H: Handlers=/) {
          handlers = line
          sub(/^H: Handlers=/, "", handlers)
        }
      }
      if (name != "") {
        printf "input_device_info{name=\"%s\",phys=\"%s\",uniq=\"%s\",handlers=\"%s\"} 1\n",
          esc(name), esc(phys), esc(uniq), esc(handlers)
      }
    }
  ' /proc/bus/input/devices >>"$tmp_file"
fi

for ps in /sys/class/power_supply/*; do
	[ -d "$ps" ] || continue
	name=${ps##*/}
	type=$(cat "$ps/type" 2>/dev/null || true)
	model=$(cat "$ps/model_name" 2>/dev/null || true)
	manufacturer=$(cat "$ps/manufacturer" 2>/dev/null || true)
	serial=$(cat "$ps/serial_number" 2>/dev/null || true)
	status=$(cat "$ps/status" 2>/dev/null || true)
	printf 'power_supply_info{name="%s",type="%s",model="%s",manufacturer="%s",serial="%s",status="%s"} 1\n' \
		"$(esc "$name")" "$(esc "$type")" "$(esc "$model")" "$(esc "$manufacturer")" \
		"$(esc "$serial")" "$(esc "$status")" >>"$tmp_file"
done

chmod 0644 "$tmp_file"
mv -f "$tmp_file" "$out_file"
trap - EXIT
