# get code commit id
$lines = $(code --version) -split '\r?\n'
$commitId = $lines[1]
echo "code commit id: $commitId"

# get ssh command
$remoteUrl = Read-Host "plz enter user@remote_host"
$remoteArch = ssh $remoteUrl "uname -m"

## replace arch name
$map = @{
    'x86_64'  = 'x64'
    'aarch64' = 'arm64'
}
foreach ($key in $map.Keys) {
    $remoteArch = $remoteArch.Replace($key, $map[$key])
}

# get code server url
$url = "https://update.code.visualstudio.com/commit:$commitId/server-linux-$remoteArch/stable"
$fileName = "server.tar.gz"

$filePath = "$env:TEMP\$fileName"
echo "download vscode server from $url to local path $filePath"

# download and copy to remote
curl -L -o $filePath $url
scp $filePath "$($remoteUrl):/tmp/"

echo "unzip on remote"

ssh $remoteUrl "mkdir -p ~/.vscode-server/bin/$commitId && tar -xzf /tmp/$fileName -C ~/.vscode-server/bin/$commitId --strip-components=1 && touch ~/.vscode-server/bin/$commitId/0"

echo "done"
