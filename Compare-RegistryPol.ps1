<#
    スクリプト名 : Compare-RegistryPol.ps1

    目的 :
      複数の Windows サーバーから Group Policy の Registry.pol
      （コンピューター設定／ユーザー設定）を取得し、LGPO.exe で読みやすい
      テキスト形式に変換して保存します。

      サーバーを 2 台以上指定した場合は、先頭 2 台のコンピューター設定を
      fc コマンドで比較し、グループ ポリシー設定の差分を表示します。

    前提条件 :
      - 実行元から各サーバーの C$ 管理共有へアクセスできること。
      - 指定したパスに LGPO.exe が存在すること。
      - Registry.pol を解析するための権限があること。

    主な出力 :
      <出力先>\サーバー名\Machine_Reg.txt : コンピューター設定
      <出力先>\サーバー名\User_Reg.txt    : ユーザー設定
#>

param(
    # 比較対象のサーバー名。既定では例として 2 台を指定します。
    [string[]]$Servers = @("Server1", "Server2"),

    # Registry.pol の解析に使用する LGPO.exe のパスです。
    [string]$LGPOPath = "C:\Tools\LGPO.exe",

    # 解析結果を保存する親フォルダーです。
    [string]$OutputDir = "C:\GPO_Diff"
)

# スクリプトが生成するフォルダーが存在しない場合は作成します。
if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

# 指定された各サーバーについて、コンピューター設定とユーザー設定を処理します。
foreach ($server in $Servers) {
    Write-Host "$server を処理しています..." -ForegroundColor Cyan

    # 各サーバーの Group Policy フォルダーにある Registry.pol の UNC パスです。
    $machinePol = "\\$server\C$\Windows\System32\GroupPolicy\Machine\Registry.pol"
    $userPol    = "\\$server\C$\Windows\System32\GroupPolicy\User\Registry.pol"

    # サーバーごとに結果を分けて保存します。
    $serverDir = Join-Path $OutputDir $server
    if (-not (Test-Path -LiteralPath $serverDir)) {
        New-Item -ItemType Directory -Path $serverDir -Force | Out-Null
    }

    # LGPO.exe の解析結果を保存するファイル名です。
    $machineTxt = Join-Path $serverDir "Machine_Reg.txt"
    $userTxt    = Join-Path $serverDir "User_Reg.txt"

    # コンピューター設定の Registry.pol を解析します。
    # /parse /m はコンピューター設定（Machine）を対象にします。
    if (Test-Path -LiteralPath $machinePol) {
        & $LGPOPath /parse /m $machinePol | Out-File -FilePath $machineTxt -Encoding UTF8
    }
    else {
        # ファイルがない場合も結果ファイルを作成し、理由を記録します。
        "コンピューター設定の Registry.pol が見つかりません。" |
            Out-File -FilePath $machineTxt -Encoding UTF8
    }

    # ユーザー設定の Registry.pol を解析します。
    # /parse /u はユーザー設定（User）を対象にします。
    if (Test-Path -LiteralPath $userPol) {
        & $LGPOPath /parse /u $userPol | Out-File -FilePath $userTxt -Encoding UTF8
    }
    else {
        # ファイルがない場合も結果ファイルを作成し、理由を記録します。
        "ユーザー設定の Registry.pol が見つかりません。" |
            Out-File -FilePath $userTxt -Encoding UTF8
    }
}

Write-Host "解析が完了しました。結果は $OutputDir に保存されています。" -ForegroundColor Green

# --- 先頭 2 台のコンピューター設定を比較します ---
# サーバーが 2 台以上指定されている場合だけ比較を実行します。
if ($Servers.Count -ge 2) {
    $s1 = Join-Path (Join-Path $OutputDir $Servers[0]) "Machine_Reg.txt"
    $s2 = Join-Path (Join-Path $OutputDir $Servers[1]) "Machine_Reg.txt"

    Write-Host "$s1 と $s2 の差分を比較しています..." -ForegroundColor Yellow
    # fc は Windows 標準のファイル比較コマンドです。
    fc.exe $s1 $s2
}
else {
    Write-Host "比較にはサーバーを 2 台以上指定してください。" -ForegroundColor Yellow
}
