Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# دیکشنری متون دو زبانه (انگلیسی و فارسی)
$Strings = @{
    en = @{
        Title         = "MSYS2 & C++ One-Click Installer"
        LangLabel     = "Language:"
        Header        = "Click the button below to automatically download, install, and configure MSYS2 and the GCC / G++ compiler on Windows."
        Ready         = "Ready to install"
        StartBtn      = "Start Installation"
        InstallingBtn = "Installing..."
        RetryBtn      = "Retry"
        RetryingBtn   = "Retrying..."
        CloseBtn      = "Close"
        Step1Status   = "Step 1 of 4: Downloading MSYS2 installer..."
        Step1Log      = "[1/4] Downloading MSYS2 installer from official repository..."
        Step1RetryLog = "Download error. Retrying MSYS2 download ({0} of 3)..."
        Step1Error    = "Failed to download MSYS2 installer. Please check your internet connection."
        Step2Status   = "Step 2 of 4: Installing MSYS2 to C:\msys64..."
        Step2Log      = "[2/4] Installing MSYS2 to C:\msys64 (please wait)..."
        Step12SkipLog = "[1/4 & 2/4] MSYS2 folder already exists, skipping base setup..."
        Step3Status   = "Step 3 of 4: Downloading and installing G++ compiler (this may take a few minutes)..."
        Step3Log      = "[3/4] Installing compiler toolchain (GCC, G++, GDB)..."
        RetryLog      = "Connection error. Retrying package download ({0} of 3)..."
        Step3Error    = "Failed to download compiler packages. Please check your internet connection."
        Step4Status   = "Step 4 of 4: Configuring Windows PATH..."
        Step4Log      = "[4/4] Adding C:\msys64\ucrt64\bin to User PATH..."
        DoneStatus    = "Installation completed successfully!"
        DoneLog       = "Completed. The compiler is ready to use."
        DoneTitle     = "Installation Complete"
        DoneMsg       = "MSYS2 and the C/C++ compiler have been successfully installed and configured!"
        ErrorPrefix   = "Error: "
        ErrorLog      = "Process stopped: "
        ErrorTitle    = "Installation Error"
    }
    fa = @{
        Title         = "نصب‌کننده تک‌کلیک MSYS2 و کامپایلر C++"
        LangLabel     = "زبان:"
        Header        = "با کلیک روی دکمه زیر، MSYS2 و کامپایلرهای GCC / G++ به‌صورت خودکار دانلود، نصب و در ویندوز تنظیم می‌شوند."
        Ready         = "آماده برای شروع نصب"
        StartBtn      = "شروع نصب"
        InstallingBtn = "در حال نصب..."
        RetryBtn      = "تلاش مجدد"
        RetryingBtn   = "در حال تلاش مجدد..."
        CloseBtn      = "بستن"
        Step1Status   = "مرحله ۱ از ۴: در حال دانلود نصاب MSYS2..."
        Step1Log      = "[1/4] دانلود فایل نصاب از سرور رسمی MSYS2..."
        Step1RetryLog = "خطا در دانلود. تلاش مجدد برای دریافت نصاب ({0} از 3)..."
        Step1Error    = "دانلود فایل نصاب MSYS2 ناموفق بود. اتصال اینترنت را بررسی کنید."
        Step2Status   = "مرحله ۲ از ۴: در حال نصب MSYS2 در مسیر C:\msys64..."
        Step2Log      = "[2/4] نصب MSYS2 در مسیر C:\msys64 (لطفاً صبر کنید)..."
        Step12SkipLog = "[1/4 و 2/4] پوشه MSYS2 از قبل وجود دارد، رد شدن از نصب پایه..."
        Step3Status   = "مرحله ۳ از ۴: در حال دانلود و نصب کامپایلر G++ (چند دقیقه صبر کنید)..."
        Step3Log      = "[3/4] دریافت و نصب بسته‌های کامپایلر (GCC, G++, GDB)..."
        RetryLog      = "خطا در اتصال. تلاش مجدد برای دریافت بسته‌ها ({0} از 3)..."
        Step3Error    = "دانلود بسته‌های کامپایلر ناموفق بود. اتصال اینترنت را بررسی کنید."
        Step4Status   = "مرحله ۴ از ۴: تنظیم متغیر محیطی PATH ویندوز..."
        Step4Log      = "[4/4] افزودن مسیر C:\msys64\ucrt64\bin به PATH کاربر..."
        DoneStatus    = "نصب با موفقیت به پایان رسید!"
        DoneLog       = "تکمیل شد. کامپایلر آماده استفاده است."
        DoneTitle     = "پایان نصب"
        DoneMsg       = "نصب MSYS2 و کامپایلر C/C++ با موفقیت کامل شد!"
        ErrorPrefix   = "خطا: "
        ErrorLog      = "فرآیند متوقف شد: "
        ErrorTitle    = "خطا در نصب"
    }
}

# متغیر اشتراکی بین پردازش پس‌زمینه و پنجره گرافیکی (پیش‌فرض: انگلیسی)
$Sync = [hashtable]::Synchronized(@{
    Lang      = "en"
    BtnState  = "start"
    Progress  = 0
    IsMarquee = $false
    Status    = $Strings["en"].Ready
    Log       = ""
    IsDone    = $false
    HasError  = $false
    IsRunning = $false
})

# --- ساخت پنجره اصلی (پیش‌فرض انگلیسی) ---
$Form = New-Object System.Windows.Forms.Form
$Form.Text = $Strings["en"].Title
$Form.ClientSize = New-Object System.Drawing.Size(485, 310)
$Form.StartPosition = "CenterScreen"
$Form.FormBorderStyle = "FixedSingle"
$Form.MaximizeBox = $false
$Form.Font = New-Object System.Drawing.Font("Segoe UI", 9)

# بخش انتخاب زبان در بالای پنجره
$LangLabel = New-Object System.Windows.Forms.Label
$LangLabel.Text = $Strings["en"].LangLabel
$LangLabel.Location = New-Object System.Drawing.Point(20, 15)
$LangLabel.Size = New-Object System.Drawing.Size(65, 23)
$LangLabel.TextAlign = "MiddleLeft"
$Form.Controls.Add($LangLabel)

$LangCombo = New-Object System.Windows.Forms.ComboBox
$LangCombo.Location = New-Object System.Drawing.Point(90, 14)
$LangCombo.Size = New-Object System.Drawing.Size(120, 24)
$LangCombo.DropDownStyle = "DropDownList"
[void]$LangCombo.Items.Add("English")
[void]$LangCombo.Items.Add("فارسی")
$LangCombo.SelectedIndex = 0
$Form.Controls.Add($LangCombo)

# متن راهنمای بالای پنجره
$HeaderLabel = New-Object System.Windows.Forms.Label
$HeaderLabel.Text = $Strings["en"].Header
$HeaderLabel.Location = New-Object System.Drawing.Point(20, 48)
$HeaderLabel.Size = New-Object System.Drawing.Size(445, 38)
$HeaderLabel.TextAlign = "TopLeft"
$Form.Controls.Add($HeaderLabel)

# برچسب نمایش وضعیت فعلی
$StatusLabel = New-Object System.Windows.Forms.Label
$StatusLabel.Text = $Sync.Status
$StatusLabel.Location = New-Object System.Drawing.Point(20, 92)
$StatusLabel.Size = New-Object System.Drawing.Size(445, 22)
$StatusLabel.TextAlign = "MiddleLeft"
$StatusLabel.ForeColor = [System.Drawing.Color]::DarkBlue
$Form.Controls.Add($StatusLabel)

# نوار پیشرفت (Progress Bar)
$ProgressBar = New-Object System.Windows.Forms.ProgressBar
$ProgressBar.Location = New-Object System.Drawing.Point(20, 118)
$ProgressBar.Size = New-Object System.Drawing.Size(445, 24)
$ProgressBar.Minimum = 0
$ProgressBar.Maximum = 100
$ProgressBar.Style = "Continuous"
$Form.Controls.Add($ProgressBar)

# کادر نمایش گزارش مراحل
$LogBox = New-Object System.Windows.Forms.TextBox
$LogBox.Location = New-Object System.Drawing.Point(20, 154)
$LogBox.Size = New-Object System.Drawing.Size(445, 92)
$LogBox.Multiline = $true
$LogBox.ReadOnly = $true
$LogBox.ScrollBars = "Vertical"
$LogBox.BackColor = [System.Drawing.Color]::WhiteSmoke
$LogBox.TextAlign = "Left"
$Form.Controls.Add($LogBox)

# دکمه شروع نصب
$InstallBtn = New-Object System.Windows.Forms.Button
$InstallBtn.Text = $Strings["en"].StartBtn
$InstallBtn.Location = New-Object System.Drawing.Point(165, 260)
$InstallBtn.Size = New-Object System.Drawing.Size(155, 36)
$InstallBtn.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
$InstallBtn.ForeColor = [System.Drawing.Color]::White
$InstallBtn.FlatStyle = "Flat"
$Form.Controls.Add($InstallBtn)

# تابع به‌روزرسانی متن دکمه بر اساس وضعیت و زبان فعلی
$UpdateButtonLabel = {
    $T = $Strings[$Sync.Lang]
    switch ($Sync.BtnState) {
        "start"      { $InstallBtn.Text = $T.StartBtn }
        "installing" { $InstallBtn.Text = $T.InstallingBtn }
        "retry"      { $InstallBtn.Text = $T.RetryBtn }
        "retrying"   { $InstallBtn.Text = $T.RetryingBtn }
        "close"      { $InstallBtn.Text = $T.CloseBtn }
    }
}

# تابع تغییر زبان و ترازبندی بدون بازسازی پنجره (جلوگیری از کرش)
$ApplyLanguage = {
    try {
        $L = if ($LangCombo.SelectedIndex -eq 1) { "fa" } else { "en" }
        $Sync.Lang = $L
        $T = $Strings[$L]

        if ($L -eq "fa") {
            $Form.Font = New-Object System.Drawing.Font("Tahoma", 9)
            $LangLabel.Location = New-Object System.Drawing.Point(400, 15)
            $LangLabel.TextAlign = "MiddleRight"
            $LangLabel.RightToLeft = "Yes"
            $LangCombo.Location = New-Object System.Drawing.Point(275, 14)

            $HeaderLabel.RightToLeft = "Yes"
            $HeaderLabel.TextAlign = "TopRight"
            $StatusLabel.RightToLeft = "Yes"
            $StatusLabel.TextAlign = "MiddleRight"
            $LogBox.RightToLeft = "Yes"
            $LogBox.TextAlign = "Right"
        } else {
            $Form.Font = New-Object System.Drawing.Font("Segoe UI", 9)
            $LangLabel.Location = New-Object System.Drawing.Point(20, 15)
            $LangLabel.TextAlign = "MiddleLeft"
            $LangLabel.RightToLeft = "No"
            $LangCombo.Location = New-Object System.Drawing.Point(90, 14)

            $HeaderLabel.RightToLeft = "No"
            $HeaderLabel.TextAlign = "TopLeft"
            $StatusLabel.RightToLeft = "No"
            $StatusLabel.TextAlign = "MiddleLeft"
            $LogBox.RightToLeft = "No"
            $LogBox.TextAlign = "Left"
        }

        $Form.Text = $T.Title
        $LangLabel.Text = $T.LangLabel
        $HeaderLabel.Text = $T.Header

        if (-not $Sync.IsRunning -and -not $Sync.IsDone) {
            $Sync.Status = $T.Ready
            $StatusLabel.Text = $T.Ready
        } elseif ($Sync.IsDone -and -not $Sync.HasError) {
            $Sync.Status = $T.DoneStatus
            $StatusLabel.Text = $T.DoneStatus
        }

        & $UpdateButtonLabel
    } catch { }
}

$LangCombo.Add_SelectedIndexChanged($ApplyLanguage)

# تایمر به‌روزرسانی رابط گرافیکی
$Timer = New-Object System.Windows.Forms.Timer
$Timer.Interval = 200
$Script:LastLog = ""

$Timer.Add_Tick({
    $T = $Strings[$Sync.Lang]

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
    & $UpdateButtonLabel

    if ($Sync.Log -ne $Script:LastLog -and -not [string]::IsNullOrWhiteSpace($Sync.Log)) {
        $LogBox.AppendText("$($Sync.Log)`r`n")
        $Script:LastLog = $Sync.Log
    }

    if ($Sync.IsDone) {
        $Timer.Stop()
        $Sync.IsRunning = $false
        $LangCombo.Enabled = $true
        $ProgressBar.Style = "Continuous"

        if ($Sync.HasError) {
            $Sync.BtnState = "retry"
            & $UpdateButtonLabel
            $StatusLabel.ForeColor = [System.Drawing.Color]::Red
            $InstallBtn.Enabled = $true
            [System.Windows.Forms.MessageBox]::Show($Sync.Status, $T.ErrorTitle, "OK", "Error")
        } else {
            $Sync.BtnState = "close"
            & $UpdateButtonLabel
            $ProgressBar.Value = 100
            $StatusLabel.ForeColor = [System.Drawing.Color]::Green
            $InstallBtn.Enabled = $true
            [System.Windows.Forms.MessageBox]::Show($T.DoneMsg, $T.DoneTitle, "OK", "Information")
        }
    }
})

# رویداد کلیک دکمه
$InstallBtn.Add_Click({
    if ($Sync.IsDone -and -not $Sync.HasError) {
        $Form.Close()
        return
    }

    # تشخیص کلیک روی Start یا Retry
    $IsManualRetry = $Sync.HasError
    $Sync.BtnState = if ($IsManualRetry) { "retrying" } else { "installing" }
    & $UpdateButtonLabel

    $InstallBtn.Enabled = $false
    $LangCombo.Enabled = $false
    $StatusLabel.ForeColor = [System.Drawing.Color]::DarkBlue
    $Sync.IsRunning = $true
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
    $Runspace.SessionStateProxy.SetVariable("Strings", $Strings)
    $Runspace.SessionStateProxy.SetVariable("IsManualRetry", $IsManualRetry)

    $PS = [powershell]::Create()
    $PS.Runspace = $Runspace
    [void]$PS.AddScript({
        $T = $Strings[$Sync.Lang]
        try {
            $ErrorActionPreference = "Stop"
            $ProgressPreference = "SilentlyContinue"
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

            $InstallDir = "C:\msys64"
            $BinPath = "$InstallDir\ucrt64\bin"
            $InstallerUrl = "https://repo.msys2.org/distrib/msys2-x86_64-latest.exe"
            $InstallerPath = "$env:TEMP\msys2-installer.exe"

            if (-not (Test-Path "$InstallDir\usr\bin\bash.exe")) {
                $Sync.Status = $T.Step1Status
                $Sync.Log = $T.Step1Log
                $Sync.Progress = 15

                # دانلود مستقیم روی دیسک با WebClient و قابلیت تلاش مجدد
                $DlSuccess = $false
                for ($d = 1; $d -le 3; $d++) {
                    try {
                        if (Test-Path $InstallerPath) { Remove-Item $InstallerPath -Force -ErrorAction SilentlyContinue }
                        $WebClient = New-Object System.Net.WebClient
                        $WebClient.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
                        $WebClient.DownloadFile($InstallerUrl, $InstallerPath)
                        $WebClient.Dispose()
                        if ((Test-Path $InstallerPath) -and ((Get-Item $InstallerPath).Length -gt 10MB)) {
                            $DlSuccess = $true
                            break
                        }
                    } catch {
                        if ($d -lt 3) {
                            $Sync.BtnState = "retrying"
                            $Sync.Log = ($T.Step1RetryLog -f $d)
                            Start-Sleep -Seconds 3
                        }
                    }
                }

                if (-not $DlSuccess) {
                    throw $T.Step1Error
                }

                # با اتمام موفق دانلود و ورود به مرحله نصب، دکمه به حالت Installing برمی‌گردد
                $Sync.BtnState = "installing"
                $Sync.Status = $T.Step2Status
                $Sync.Log = $T.Step2Log
                $Sync.Progress = 35
                $InstallArgs = "install --root `"$InstallDir`" --confirm-command --accept-messages --accept-licenses"
                Start-Process -FilePath $InstallerPath -ArgumentList $InstallArgs -WindowStyle Hidden -Wait
                Remove-Item $InstallerPath -Force -ErrorAction SilentlyContinue
            } else {
                $Sync.BtnState = "installing"
                $Sync.Log = $T.Step12SkipLog
                $Sync.Progress = 45
            }

            # ورود به مرحله ۳: در صورت تلاش مجدد قبلی، وضعیت دکمه به Installing برمی‌گردد
            if (-not $IsManualRetry) {
                $Sync.BtnState = "installing"
            }
            $Sync.Status = $T.Step3Status
            $Sync.Log = $T.Step3Log
            $Sync.IsMarquee = $true

            $BashExe = "$InstallDir\usr\bin\bash.exe"
            $PacmanCmd = "pacman -Sy --needed --noconfirm base-devel mingw-w64-ucrt-x86_64-toolchain"

            $Success = $false
            for ($i = 1; $i -le 3; $i++) {
                $Proc = Start-Process -FilePath $BashExe -ArgumentList "-lc `"$PacmanCmd`"" -WindowStyle Hidden -Wait -PassThru
                if ($Proc.ExitCode -eq 0) {
                    $Success = $true
                    break
                }
                if ($i -lt 3) {
                    $Sync.BtnState = "retrying"
                    $Sync.Log = ($T.RetryLog -f $i)
                    Start-Sleep -Seconds 3
                }
            }

            $Sync.IsMarquee = $false
            if (-not $Success) {
                throw $T.Step3Error
            }

            # ادامه فرآیند با موفقیت: دکمه روی Installing قرار می‌گیرد
            $Sync.BtnState = "installing"
            $Sync.Status = $T.Step4Status
            $Sync.Log = $T.Step4Log
            $Sync.Progress = 90

            $CurrentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
            if ($CurrentUserPath -notlike "*$BinPath*") {
                $NewPath = if ([string]::IsNullOrWhiteSpace($CurrentUserPath)) { $BinPath } else { "$CurrentUserPath;$BinPath" }
                [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
            }

            $Sync.Progress = 100
            $Sync.Status = $T.DoneStatus
            $Sync.Log = $T.DoneLog
        }
        catch {
            $Sync.IsMarquee = $false
            $Sync.HasError = $true
            $Sync.BtnState = "retry"
            $Sync.Status = "$($T.ErrorPrefix)$($_.Exception.Message)"
            $Sync.Log = "$($T.ErrorLog)$($_.Exception.Message)"
        }
        finally {
            $Sync.IsDone = $true
        }
    })

    [void]$PS.BeginInvoke()
    $Timer.Start()
})

[void]$Form.ShowDialog()
