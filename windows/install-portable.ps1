# Use official ZIPs for the two tools whose ordinary installers can request elevation.
function Install-PortableTool($name) {
    $arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLowerInvariant()
    if ($name -eq 'vim') {
        $version = '9.2.1470'
        $hash = @{
            x64 = 'f0da620194ed1a5b4dd6ddc599f6bf47628ab33ee7345e17ead581a28289d62e'
            arm64 = '2140e149ba7d2bace96da2124d421b3c85c57d4ef8b7fd085a35c99029fea685'
            x86 = '435104f64977e9f2bedf3123d7a7099cc2cc9c4a2149d7676f0bc5f496f92ef2'
        }[$arch]
        $url = "https://github.com/vim/vim-win32-installer/releases/download/v$version/gvim_${version}_$arch.zip"
    } else {
        $version = '0.46.1'
        if ($arch -notin 'x64','arm64') { throw 'The upstream Zellij build requires x64 support.' }
        $hash = 'a2fe1b52ba8cd08d75a3a7ee8b9ecf66d8a8bbaf65ed6096a506f65a69a2c77b'
        $url = "https://github.com/zellij-org/zellij/releases/download/v$version/zellij-x86_64-pc-windows-msvc.zip"
    }
    if (!$hash) { throw "No $name archive for $arch." }
    $toolsDir = Join-Path $dest 'tools'
    $target = Join-Path $toolsDir "$name-$version-$arch"
    if (!(Test-Path -LiteralPath $target)) {
        $stage = Join-Path $toolsDir ([guid]::NewGuid().ToString())
        [void][IO.Directory]::CreateDirectory($stage)
        try {
            $zip = Join-Path $stage 'package.zip'
            Invoke-WebRequest -Uri $url -OutFile $zip -ErrorAction Stop
            if ((Get-FileHash -LiteralPath $zip).Hash -ne $hash) { throw "SHA256 mismatch for $name." }
            $unpacked = Join-Path $stage 'unpacked'
            Expand-Archive -LiteralPath $zip -DestinationPath $unpacked
            if (!(Get-ChildItem -LiteralPath $unpacked -Filter "$name.exe" -Recurse -File)) { throw "$name.exe missing in archive." }
            [IO.Directory]::Move($unpacked, $target)
        } finally {
            if ((Get-Item -LiteralPath $stage).Parent.FullName -eq $toolsDir) { Remove-Item -LiteralPath $stage -Recurse -Force }
        }
    }
    $exe = Get-ChildItem -LiteralPath $target -Filter "$name.exe" -Recurse -File | Select-Object -First 1
    if (!$exe) { throw "$name.exe missing from $target." }
    $userPath = [Environment]::GetEnvironmentVariable('Path','User')
    if ($exe.DirectoryName -notin ($userPath -split ';')) {
        [Environment]::SetEnvironmentVariable('Path', (@(($userPath -split ';') | Where-Object { $_ }) + $exe.DirectoryName) -join ';', 'User')
    }
}
