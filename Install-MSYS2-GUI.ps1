Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# متغیر اشتراکی بین پردازش پس‌زمینه و پنجره گرافیکی
$Sync = [hashtable]::Synchronized(@{
    Progress  = 0
    IsMarquee = $false
    Status    = "آماده برای شروع نصب"
    Log       = ""
    IsDone    = $false
    HasError  = $false
})

# --- ساخت پنجره اصلی ---
$Form = New-Object System.Windows.Forms.Form
$Form.Text = "نصب‌کننده تک‌کلیک MSYS2 و کامپایلر C++"
$Form.Size = New-Object System.Drawing.Size(490, 320)
$Form.StartPosition = "CenterScreen"
$Form.FormBorderStyle = "FixedSingle"
$Form.MaximizeBox = $false
$Form.RightToLeft = "Yes"
$Form.RightToLeftLayout = $true
$Form.Font = New-Object System.Drawing.Font("Tahoma", 9)

# متن راهنمای بالای پنجره
$HeaderLabel = New-Object System.Windows.Forms.Label
$HeaderLabel.Text = "با کلیک روی دکمه زیر، MSYS2 و کامپایلرهای GCC / G++ به‌صورت خودکار دانلود، نصب و در ویندوز تنظیم می‌شوند."
$HeaderLabel.Location = New-Object System.Drawing.Point(20, 15)
$HeaderLabel.Size = New-Object System.Drawing.Size(435, 36)
$Form.Controls.Add($HeaderLabel)

# برچسب نمایش وضعیت فعلی
$StatusLabel = New-Object System.Windows.Forms.Label
$StatusLabel.Text = $Sync.Status
$StatusLabel.Location = New-Object System.Drawing.Point(20, 62)
$StatusLabel.Size = New-Object System.Drawing.Size(435, 20)
$StatusLabel.ForeColor = [System.Drawing.Color]::DarkBlue
$Form.Controls.Add($StatusLabel)

# نوار پیشرفت (Progress Bar)
$ProgressBar = New-Object System.Windows.Forms.ProgressBar
$ProgressBar.Location = New-Object System.Drawing.Point(20, 88)
$ProgressBar.Size = New-Object System.Drawing.Size(435, 24)
$ProgressBar.Minimum = 0
$ProgressBar.Maximum = 100
$ProgressBar.Style = "Continuous"
$Form.Controls.Add($ProgressBar)

# کادر نمایش گزارش مراحل
$LogBox = New-Object System.Windows.Forms.TextBox
$LogBox.Location = New-Object System.Drawing.Point(20, 124)
$LogBox.Size = New-Object System.Drawing.Size(435, 92)
$LogBox.Multiline = $true
$LogBox.ReadOnly = $true
$LogBox.ScrollBars = "Vertical"
$LogBox.BackColor = [System.Drawing.Color]::WhiteSmoke
$Form.Controls.Add($LogBox)

# دکمه شروع نصب
$InstallBtn = New-Object System.Windows.Forms.Button
$InstallBtn.Text = "شروع نصب"
$InstallBtn.Location = New-Object System.Drawing.Point(180, 230)
$InstallBtn.Size = New-Object System.Drawing.Size(120, 35)
$InstallBtn.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
$InstallBtn.ForeColor = [System.Drawing.Color]::White
$InstallBtn.FlatStyle = "Flat"
$Form.Controls.Add($InstallBtn)

# تایمر به‌روزرسانی رابط گرافیکی بدون قفل شدن پنجره
$Timer = New-Object System.Windows.Forms.Timer
$Timer.Interval = 200
$Script:LastLog = ""

$Timer.Add_Tick({
    if ($Sync.IsMarquee) {
        if ($ProgressBar.Style -ne "Marquee") {
            $ProgressBar.Style = "Marquee"
            $ProgressBar.MarqueeAnimationSpeed = 30
        }
    } else {
        if ($ProgressBar.Style -ne "Continuous") {
            $ProgressBar.Style = "Continuous"
        }
        $ProgressBar.Value = [Math]::Min(100, [Math]::Max(0, $Sync.Progress))
    }

    $StatusLabel.Text = $Sync.Status

    if ($Sync.Log -ne $Script:LastLog -and -not [string]::IsNullOrWhiteSpace($Sync.Log)) {
        $LogBox.AppendText("$($Sync.Log)`r`n")
        $Script:LastLog = $Sync.Log
    }

    if ($Sync.IsDone) {
        $Timer.Stop()
        $ProgressBar.Style = "Continuous"
        if ($Sync.HasError) {
            $StatusLabel.ForeColor = [System.Drawing.Color]::Red
            $InstallBtn.Text = "تلاش مجدد"
            $InstallBtn.Enabled = $true
            [System.Windows.Forms.MessageBox]::Show($Sync.Status, "خطا در نصب", "OK", "Error")
        } else {
            $ProgressBar.Value = 100
            $StatusLabel.ForeColor = [System.Drawing.Color]::Green
            $InstallBtn.Text = "بستن"
            $InstallBtn.Enabled = $true
            [System.Windows.Forms.MessageBox]::Show("نصب MSYS2 و کامپایلر C/C++ با موفقیت کامل شد!", "پایان نصب", "OK", "Information")
        }
    }
})

# رویداد کلیک دکمه
$InstallBtn.Add_Click({
    if ($Sync.IsDone -and -not $Sync.HasError) {
        $Form.Close()
        return
    }

    $InstallBtn.Enabled = $false
    $StatusLabel.ForeColor = [System.Drawing.Color]::DarkBlue
    $Sync.IsDone = $false
    $Sync.HasError = $false
    $Sync.IsMarquee = $false
    $Sync.Progress = 5
    $LogBox.Clear()
    $Script:LastLog = ""

    # اجرای عملیات در پس‌زمینه
    $Runspace = [runspacefactory]::CreateRunspace()
    $Runspace.Open()
    $Runspace.SessionStateProxy.SetVariable("Sync", $Sync)

    $PS = [powershell]::Create()
    $PS.Runspace = $Runspace
    [void]$PS.AddScript({
        try {
            $ErrorActionPreference = "Stop"
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

            $InstallDir = "C:\msys64"
            $BinPath = "$InstallDir\ucrt64\bin"
            $InstallerUrl = "https://repo.msys2.org/distrib/msys2-x86_64-latest.exe"
            $InstallerPath = "$env:TEMP\msys2-installer.exe"

            if (-not (Test-Path "$InstallDir\usr\bin\bash.exe")) {
                $Sync.Status = "مرحله ۱ از ۴: در حال دانلود نصاب MSYS2..."
                $Sync.Log = "[1/4] دانلود فایل نصاب از سرور رسمی MSYS2..."
                $Sync.Progress = 15
                Invoke-WebRequest -Uri $InstallerUrl -OutFile $InstallerPath -UseBasicParsing

                $Sync.Status = "مرحله ۲ از ۴: در حال نصب MSYS2 در مسیر C:\msys64..."
                $Sync.Log = "[2/4] نصب بی‌صدا در مسیر C:\msys64 (لطفاً صبر کنید)..."
                $Sync.Progress = 35
                $InstallArgs = "install --root `"$InstallDir`" --confirm-command --accept-messages --accept-licenses"
                Start-Process -FilePath $InstallerPath -ArgumentList $InstallArgs -WindowStyle Hidden -Wait
                Remove-Item $InstallerPath -Force -ErrorAction SilentlyContinue
            } else {
                $Sync.Log = "[1/4 و 2/4] پوشه MSYS2 از قبل وجود دارد، رد شدن..."
                $Sync.Progress = 45
            }

            $Sync.Status = "مرحله ۳ از ۴: در حال دانلود و نصب کامپایلر G++ (چند دقیقه صبر کنید)..."
            $Sync.Log = "[3/4] دریافت پکیج‌های کامپایلر (GCC, G++, GDB) بدون باز شدن ترمینال..."
            $Sync.IsMarquee = $true

            $BashExe = "$InstallDir\usr\bin\bash.exe"
            $PacmanCmd = "pacman -Sy --needed --noconfirm base-devel mingw-w64-ucrt-x86_64-toolchain"

            $Success = $false
            for ($i = 1; $i -le 3; $i++) {
                $Proc = Start-Process -FilePath $BashExe -ArgumentList @("-lc", "`"$PacmanCmd`"") -WindowStyle Hidden -Wait -PassThru
                if ($Proc.ExitCode -eq 0) {
                    $Success = $true
                    break
                }
                $Sync.Log = "خطا در اتصال. تلاش مجدد برای دریافت پکیج‌ها ($i از 3)..."
                Start-Sleep -Seconds 3
            }

            $Sync.IsMarquee = $false
            if (-not $Success) {
                throw "دانلود پکیج‌های کامپایلر ناموفق بود. اتصال اینترنت را بررسی کنید."
            }

            $Sync.Status = "مرحله ۴ از ۴: تنظیم متغیر محیطی PATH ویندوز..."
            $Sync.Log = "[4/4] افزودن مسیر C:\msys64\ucrt64\bin به PATH کاربر..."
            $Sync.Progress = 90

            $CurrentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
            if ($CurrentUserPath -notlike "*$BinPath*") {
                $NewPath = if ([string]::IsNullOrWhiteSpace($CurrentUserPath)) { $BinPath } else { "$CurrentUserPath;$BinPath" }
                [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
            }

            $Sync.Progress = 100
            $Sync.Status = "نصب با موفقیت به پایان رسید!"
            $Sync.Log = "تکمیل شد. کامپایلر آماده استفاده است."
        }
        catch {
            $Sync.IsMarquee = $false
            $Sync.HasError = $true
            $Sync.Status = "خطا: $($_.Exception.Message)"
            $Sync.Log = "فرآیند متوقف شد: $($_.Exception.Message)"
        }
        finally {
            $Sync.IsDone = $true
        }
    })

    [void]$PS.BeginInvoke()
    $Timer.Start()
})

[void]$Form.ShowDialog()
