param (
    [Parameter(Mandatory)]
    [string]$IP
)

# Force ARP entry
Test-Connection -ComputerName $IP -Count 1 -Quiet | Out-Null

# Extract MAC
$line = arp -a | Select-String $IP

if ($line -match "(?<mac>([a-f0-9]{2}-){5}[a-f0-9]{2})") {
    $mac = $matches.mac
    return $mac
    exit 0
}
else {
    Write-Error "MAC not found for $IP"
    exit 1
}
